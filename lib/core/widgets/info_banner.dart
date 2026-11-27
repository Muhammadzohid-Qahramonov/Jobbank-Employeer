import '../../src.dart';

/// Izoh bloki (dizayn: och ko'k fon, chapda ikonka, kichik matn) — masalan
/// "Jadvaldan tashqari vaqtda sizga yangi buyurtmalar kelmaydi."
class InfoBanner extends StatelessWidget {
  final String text;

  /// Standart — `infoBold`.
  final String? icon;

  /// Ikonka rangi (standart — `primary`).
  final Color? iconColor;

  /// Fon (standart — `primaryLight` 60%).
  final Color? background;

  /// Matn uslubi (standart — 12/400 ikkinchi darajali).
  final TextStyle? style;

  const InfoBanner({
    super.key,
    required this.text,
    this.icon,
    this.iconColor,
    this.background,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background ?? c.primaryLight.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: AppSvgIcon(icon ?? context.appSvgs.infoBold, size: 16, color: iconColor ?? c.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: style ??
                  TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    height: 17 / 12,
                    color: c.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
