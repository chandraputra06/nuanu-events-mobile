import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onboard_mobile/core/network/api_exception.dart';
import 'package:onboard_mobile/core/widgets/message_banner.dart';
import 'package:onboard_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:onboard_mobile/features/events/data/models/event_model.dart';
import 'package:onboard_mobile/features/events/presentation/providers/event_list_provider.dart';
import 'package:onboard_mobile/features/events/presentation/screens/event_form_screen.dart';
import 'package:onboard_mobile/features/events/presentation/widgets/event_card.dart';

class EventListScreen extends ConsumerWidget {
  const EventListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Nuanu'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: const Column(
        children: [
          _FilterBar(),
          Expanded(child: _EventList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah event',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const EventFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FilterBar extends ConsumerStatefulWidget {
  const _FilterBar();

  @override
  ConsumerState<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<_FilterBar> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// Mencari setelah user berhenti mengetik 400 ms, bukan di setiap huruf.
  void _onCategoryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => ref.read(eventFilterProvider.notifier).setCategory(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(eventFilterProvider).status;
    final notifier = ref.read(eventFilterProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            textInputAction: TextInputAction.search,
            onChanged: _onCategoryChanged,
            decoration: const InputDecoration(
              hintText: 'Cari kategori, mis. wellness',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final status in [null, ...EventStatus.values])
                ChoiceChip(
                  label: Text(status?.label ?? 'Semua'),
                  selected: selected == status,
                  onSelected: (_) => notifier.setStatus(status),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EventList extends ConsumerWidget {
  const _EventList();

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(eventListProvider);
    try {
      await ref.read(eventListProvider.future);
    } catch (_) {
      // Error-nya sudah tampil lewat state di build().
    }
  }

  void _openEdit(BuildContext context, EventModel event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => EventFormScreen(event: event)),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    EventModel event,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus event?'),
        content: Text('Event "${event.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    String? error;
    try {
      await ref.read(eventRepositoryProvider).deleteEvent(event.id);
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Gagal menghapus event.';
    }

    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    ref.invalidate(eventListProvider);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Event dihapus')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(eventListProvider);
    final events = state.value ?? const <EventModel>[];
    final error = state.error;

    if (state.isLoading && events.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        // Tetap bisa ditarik walau isinya sedikit atau kosong.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MessageBanner(
                error is ApiException
                    ? error.message
                    : 'Data event tidak bisa dibaca.',
              ),
            )
          else if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Text(
                'Tidak ada event yang cocok.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final event in events)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EventCard(
                event,
                key: ValueKey(event.id),
                onEdit: () => _openEdit(context, event),
                onDelete: () => _confirmDelete(context, ref, event),
              ),
            ),
        ],
      ),
    );
  }
}