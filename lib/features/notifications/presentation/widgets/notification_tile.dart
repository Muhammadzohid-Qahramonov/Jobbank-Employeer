import '../../../../src.dart';

/// Bildirishnoma kartasi (dizayn E8.3 `NotificationTile/*`).
///
/// O'qilmagani — och ko'k fon, ko'k hoshiya va chapda 4px ko'k chiziq.
/// Turiga qarab amal tugmasi ("So'rovni ko'rish", "Hisobotni ko'rish") yoki
/// baho yulduzlari ko'rsatiladi.
class NotificationTile extends StatelessWidget {
  final NotificationEntity item;
  final VoidCallback? onTap;

  /// Amal tugmasi bosilganda.
  final VoidCallback? onAction;

  const NotificationTile({super.key, required this.item, this.onTap, this.onAction});

  /// Amal tugmasi: (ikonka, matn) — faqat yangi so'rov va haftalik hisobotda.
  (String, String)? _action(BuildContext context) {
    final s = context.s;
    final kind = item.kind;
    final isRequest = kind.isEmpty
        ? item.type == NotificationType.quickOrder || item.type == NotificationType.newOrder
        : const {'new_order', 'quick_order', 'tezkor_order'}.contains(kind);
    if (isRequest) return (context.appSvgs.tezkor, s.viewRequest); // Dizayn (E8.3, 30-noyabr): to'la chaqmoq.
    if (item.type == NotificationType.report) return (context.appSvgs.graph, s.viewReport);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final (icon, color) = NotificationVisual.of(context, item.type);
    final action = _action(context);
    final unread = !item.read;
    final rating = item.rating;
    return Container(
      decoration: BoxDecoration(
        color: unread ? c.primary.withValues(alpha: context.isDarkMode ? 0.10 : 0.05) : c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: unread ? c.primary.withValues(alpha: 0.25) : c.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              if (unread)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 4, color: c.primary),
                ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
                      child: AppSvgIcon(icon, size: 20, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 14,
                              height: 17 / 14,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.body,
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 12.5,
                              height: 17.5 / 12.5,
                              color: c.textSecondary,
                            ),
                          ),
                          if (rating != null) ...[
                            const SizedBox(height: 6),
                            RatingStars(value: rating, size: 22, spacing: 4),
                          ],
                          if (action != null) ...[
                            const SizedBox(height: 6),
                            Material(
                              color: c.primary.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: onAction ?? onTap,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppSvgIcon(action.$1, size: 14, color: c.primary),
                                      const SizedBox(width: 6),
                                      Text(
                                        action.$2,
                                        style: TextStyle(
                                          fontFamily: AppTextStyles.fontFamily,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: c.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            s.timeAgo(item.date),
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: c.hint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
