import '../../../../src.dart';

/// Bo'lim sarlavhasi (dizayn E2.1 `SectionHeader`):
/// "Yangi so'rovlar [2 ta] ........ Barchasi ›".
class HomeSectionHeader extends StatelessWidget {
  final String title;

  /// Sarlavha yonidagi qizil son ("2 ta").
  final int? count;

  /// "Barchasi ›" bosilganda.
  final VoidCallback? onSeeAll;

  const HomeSectionHeader({super.key, required this.title, this.count, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 18,
              height: 22 / 18,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.cDC2626.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              context.s.countPieces(count!),
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: context.isDarkMode ? c.danger : AppColors.cDC2626,
              ),
            ),
          ),
        ],
        const Spacer(),
        if (onSeeAll != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSeeAll,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.s.all,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.primary,
                  ),
                ),
                const SizedBox(width: 2),
                AppSvgIcon(context.appSvgs.chevronRight, size: 16, color: c.primary),
              ],
            ),
          ),
      ],
    );
  }
}
