import '../../src.dart';

/// Bo'sh holat (dizayn: 128px halo + 92px doira + ikonka, sarlavha, izoh
/// va ixtiyoriy tugma). Masalan: "Hozircha buyurtmalar yo'q".
class EmptyView extends StatelessWidget {
  final String icon;
  final String title;
  final String? subtitle;

  /// Asosiy rang (standart — `primary`; sevimlilar uchun `favorite`).
  final Color? color;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? context.color.primary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 12, 32, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 128,
              height: 128,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: AppSvgIcon(icon, size: 42, color: accent),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.appTextTheme.headlineLarge.copyWith(height: 29 / 22),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 16),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.color.textSecondary,
                  height: 20 / 14,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              AppButton.tonal(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
