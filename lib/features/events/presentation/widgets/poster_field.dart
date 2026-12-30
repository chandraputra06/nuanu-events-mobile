import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:onboard_mobile/core/constants/api_constants.dart';
import 'package:onboard_mobile/core/network/api_exception.dart';
import 'package:onboard_mobile/core/widgets/message_banner.dart';
import 'package:onboard_mobile/features/events/presentation/providers/event_list_provider.dart';

/// Pilih poster dari galeri, langsung upload, lalu kembalikan path-nya.
class PosterField extends ConsumerStatefulWidget {
  const PosterField({
    super.key,
    required this.imageUrl,
    required this.onChanged,
    required this.onUploadingChanged,
  });

  final String? imageUrl;
  final ValueChanged<String?> onChanged;
  final ValueChanged<bool> onUploadingChanged;

  @override
  ConsumerState<PosterField> createState() => _PosterFieldState();
}

class _PosterFieldState extends ConsumerState<PosterField> {
  /// 0.0-1.0 saat upload berjalan, null saat tidak ada upload.
  double? _progress;
  String? _error;

  Future<void> _pickAndUpload() async {
    setState(() => _error = null);
    try {
      // Diperkecil karena foto kamera biasanya melebihi batas 2 MB backend.
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;

      setState(() => _progress = 0);
      widget.onUploadingChanged(true);
      final url = await ref.read(eventRepositoryProvider).uploadImage(
            bytes: bytes,
            filename: file.name,
            onProgress: (value) {
              if (mounted) setState(() => _progress = value);
            },
          );
      if (mounted) widget.onChanged(url);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Gambar tidak bisa dibuka.');
    } finally {
      if (mounted) {
        setState(() => _progress = null);
        widget.onUploadingChanged(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.imageUrl;
    final progress = _progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imageUrl != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              resolveImageUrl(imageUrl),
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox(
                height: 180,
                child: Center(child: Text('Poster gagal dimuat')),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (_error != null) ...[
          MessageBanner(_error!),
          const SizedBox(height: 8),
        ],
        if (progress != null) ...[
          LinearProgressIndicator(value: progress),
          const SizedBox(height: 4),
          Text('Mengunggah ${(progress * 100).round()}%'),
        ] else
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _pickAndUpload,
                icon: const Icon(Icons.image_outlined),
                label: Text(imageUrl == null ? 'Pilih poster' : 'Ganti poster'),
              ),
              if (imageUrl != null)
                TextButton(
                  onPressed: () => widget.onChanged(null),
                  child: const Text('Hapus poster'),
                ),
            ],
          ),
      ],
    );
  }
}