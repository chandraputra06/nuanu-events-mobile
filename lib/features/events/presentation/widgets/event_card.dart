import 'package:material_ui/material_ui.dart';
import 'package:onboard_mobile/core/constants/api_constants.dart';
import 'package:onboard_mobile/core/theme/app_theme.dart';
import 'package:onboard_mobile/core/utils/formatters.dart';
import 'package:onboard_mobile/features/events/data/models/event_model.dart';

class EventCard extends StatelessWidget {
  const EventCard(
    this.event, {
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final EventModel event;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    const secondary = TextStyle(fontSize: 14, color: AppColors.textSecondary);
    const primary = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    );

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: onEdit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(aspectRatio: 16 / 9, child: _poster()),
                Positioned(top: 8, right: 8, child: _menu()),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusBadge(event.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${event.category} | ${event.zone}', style: secondary),
                  const SizedBox(height: 4),
                  Text(formatEventDate(event.eventDate), style: secondary),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(formatRupiah(event.price), style: primary),
                      ),
                      Text('Kapasitas ${event.capacity}', style: secondary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _poster() {
    const placeholder = ColoredBox(
      color: Color(0xFFF1F5F9),
      child: Center(
        child: Icon(Icons.image_outlined, color: AppColors.textSecondary),
      ),
    );
    final imageUrl = event.imageUrl;
    if (imageUrl == null) return placeholder;

    return Image.network(
      resolveImageUrl(imageUrl),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }

  Widget _menu() {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<String>(
        tooltip: 'Menu',
        onSelected: (value) {
          if (value == 'edit') {
            onEdit();
          } else if (value == 'delete') {
            onDelete();
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Hapus')),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);

  final EventStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (status) {
      EventStatus.draft => (
        const Color(0xFFF1F5F9),
        const Color(0xFF475569),
      ),
      EventStatus.published => (
        const Color(0xFFECFDF5),
        const Color(0xFF047857),
      ),
      EventStatus.cancelled => (
        const Color(0xFFFFF1F2),
        const Color(0xFFBE123C),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
