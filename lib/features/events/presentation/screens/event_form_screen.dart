import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onboard_mobile/core/network/api_exception.dart';
import 'package:onboard_mobile/core/utils/formatters.dart';
import 'package:onboard_mobile/core/widgets/message_banner.dart';
import 'package:onboard_mobile/core/widgets/primary_button.dart';
import 'package:onboard_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:onboard_mobile/features/events/data/models/event_model.dart';
import 'package:onboard_mobile/features/events/presentation/providers/event_list_provider.dart';
import 'package:onboard_mobile/features/events/presentation/widgets/poster_field.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, this.event});

  final EventModel? event;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _category;
  late final TextEditingController _zone;
  late final TextEditingController _price;
  late final TextEditingController _capacity;
  late EventStatus _status;
  late DateTime? _eventDate;
  late String? _imageUrl;

  bool _saving = false;
  bool _uploading = false;
  String? _error;

  bool get _busy => _saving || _uploading;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    _title = TextEditingController(text: event?.title);
    _category = TextEditingController(text: event?.category);
    _zone = TextEditingController(text: event?.zone);
    _price = TextEditingController(text: '${event?.price ?? 0}');
    _capacity = TextEditingController(text: '${event?.capacity ?? 10}');
    _status = event?.status ?? EventStatus.draft;
    _eventDate = event?.eventDate;
    _imageUrl = event?.imageUrl;
  }

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _zone.dispose();
    _price.dispose();
    _capacity.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initial = _eventDate ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _eventDate =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final request = EventRequest(
      title: _title.text,
      category: _category.text,
      zone: _zone.text,
      price: int.parse(_price.text),
      capacity: int.parse(_capacity.text),
      status: _status,
      imageUrl: _imageUrl,
      eventDate: _eventDate,
    );

    String? error;
    try {
      final repository = ref.read(eventRepositoryProvider);
      final event = widget.event;
      if (event == null) {
        await repository.createEvent(request);
      } else {
        await repository.updateEvent(event.id, request);
      }
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Gagal menyimpan event.';
    }

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    // Daftar event dimuat ulang dari server.
    ref.invalidate(eventListProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Event tersimpan')));
    Navigator.of(context).pop();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Wajib diisi' : null;

  FormFieldValidator<String> _minimum(int min) => (value) {
        final number = int.tryParse(value ?? '');
        return number == null || number < min ? 'Minimal $min' : null;
      };

  Widget _field(
    String label,
    TextEditingController controller, {
    required int maxLength,
    FormFieldValidator<String>? validator,
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        validator: validator ?? _required,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          if (isNumber) FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(maxLength),
        ],
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Sesi berakhir saat form terbuka: tutup form agar layar login terlihat.
    ref.listen(authProvider, (_, next) {
      if (!next.isLoading && next.value?.user == null) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });

    final isEdit = widget.event != null;

    return PopScope(
      // Cegah kembali saat menyimpan atau upload masih berjalan.
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(isEdit ? 'Edit event' : 'Tambah event')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _field('Judul', _title, maxLength: 150),
                  _field('Kategori', _category, maxLength: 150),
                  _field('Zona', _zone, maxLength: 100),
                  _field(
                    'Harga (Rp)',
                    _price,
                    maxLength: 12,
                    isNumber: true,
                    validator: _minimum(0),
                  ),
                  _field(
                    'Kapasitas',
                    _capacity,
                    maxLength: 7,
                    isNumber: true,
                    validator: _minimum(1),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final status in EventStatus.values)
                        ChoiceChip(
                          label: Text(status.label),
                          selected: _status == status,
                          onSelected: (_) => setState(() => _status = status),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event),
                    title: Text(formatEventDate(_eventDate)),
                    onTap: _pickDate,
                    trailing: _eventDate == null
                        ? null
                        : IconButton(
                            tooltip: 'Kosongkan jadwal',
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _eventDate = null),
                          ),
                  ),
                  const SizedBox(height: 8),
                  PosterField(
                    imageUrl: _imageUrl,
                    onChanged: (url) => setState(() => _imageUrl = url),
                    onUploadingChanged: (value) =>
                        setState(() => _uploading = value),
                  ),
                  const SizedBox(height: 24),
                  if (_error != null) ...[
                    MessageBanner(_error!),
                    const SizedBox(height: 16),
                  ],
                  PrimaryButton(
                    label: _saving ? 'Menyimpan...' : 'Simpan',
                    onPressed: _busy ? null : _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}