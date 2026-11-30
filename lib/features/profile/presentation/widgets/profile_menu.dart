import '../../../../src.dart';

/// Profil menyusi kartasi (dizayn E8.1 `MenuCard/*`): oq fon, r24, yumshoq
/// soya; qatorlar orasida chapdan 58px surilgan ajratgich.
class ProfileMenuGroup extends StatelessWidget {
  final List<Widget> children;

  const ProfileMenuGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final isDark = context.isDarkMode;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(24),
        border: isDark ? Border.all(color: c.border) : null,
        // Tungi rejimda soya yo'q — faqat chegara (dizayn E8.1 Dark).
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: const Color(0xFF0F1F4D).withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 58),
                  child: Divider(height: 1, thickness: 1, color: c.border),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Menyu qatori (dizayn `ProfileMenuTile`): 24px ko'k ikonka, sarlavha
/// (16/600), ixtiyoriy izoh, o'ngda qiymat yorlig'i va ›.
class ProfileMenuTile extends StatelessWidget {
  final String icon;
  final String title;
  final String? subtitle;

  /// O'ngdagi yorliq ("Yorug'", "Tasdiqlangan").
  final String? value;

  /// Yorliq rangi (berilsa — shu rang 12% fonda, aks holda kulrang).
  final Color? valueColor;
  final VoidCallback? onTap;

  const ProfileMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final tint = valueColor;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 16, 12),
          child: Row(
            children: [
              AppSvgIcon(icon, size: 24, color: c.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 16,
                        height: 19.5 / 16,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 12,
                          height: 15 / 12,
                          fontWeight: FontWeight.w500,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: tint == null ? c.surfaceSecondary : tint.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    value!,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      height: 16 / 13,
                      fontWeight: tint == null ? FontWeight.w500 : FontWeight.w600,
                      color: tint ?? c.textSecondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 14),
              AppSvgIcon(context.appSvgs.chevronRight, size: 20, color: c.hint),
            ],
          ),
        ),
      ),
    );
  }
}
