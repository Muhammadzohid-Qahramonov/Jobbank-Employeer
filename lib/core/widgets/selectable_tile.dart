import '../../src.dart';

/// Tanlanadigan qator (dizayn: `OptionTile` / `AddressTile`): tema, til,
/// saralash va manzil tanlash oynalarida.
///
/// Tanlangani — 6% ko'k fon va 1.5px ko'k hoshiya; o'ngda ✓ doira
/// ([radio] = true bo'lsa — radio tugma).
class SelectableTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;

  /// Chap tomondagi 42–44px quti (ikonka yoki bayroq).
  final Widget? leading;

  /// Sarlavha yonidagi qo'shimcha (masalan "Asosiy" belgisi).
  final Widget? badge;

  /// `true` — ✓ o'rniga radio tugma.
  final bool radio;

  const SelectableTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    this.onTap,
    this.leading,
    this.badge,
    this.radio = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final Widget trailing;
    if (radio) {
      trailing = Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? c.primary : c.border,
            width: selected ? 6 : 1.5,
          ),
        ),
      );
    } else if (selected) {
      trailing = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
        child: AppSvgIcon(context.appSvgs.check, size: 12, color: c.onPrimary),
      );
    } else {
      trailing = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.border, width: 1.5),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? c.primary.withValues(alpha: 0.06) : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: context.radius.card,
          side: BorderSide(
            color: selected ? c.primary : c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(title, style: context.textTheme.titleSmall),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 8),
                            badge!,
                          ],
                        ],
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: context.textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [SelectableTile] uchun 42×42 ikonka qutisi.
class TileIconBox extends StatelessWidget {
  final String? icon;
  final String? emoji;
  final bool active;
  final double size;

  const TileIconBox({
    super.key,
    this.icon,
    this.emoji,
    this.active = false,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: active ? c.primary.withValues(alpha: 0.1) : c.surfaceSecondary,
        borderRadius: context.radius.iconButton,
      ),
      child: Center(
        child: icon != null
            ? AppSvgIcon(icon!, size: 22, color: active ? c.primary : c.icon)
            : Text(emoji ?? '', style: const TextStyle(fontSize: 22)),
      ),
    );
  }
}
