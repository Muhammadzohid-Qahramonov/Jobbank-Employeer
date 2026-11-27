import '../../../../src.dart';

/// "Yangi versiya mavjud" — majburiy yangilanish oynasi (dizayn E0.4).
/// Yopib bo'lmaydi: faqat "Yangilash" tugmasi do'konni ochadi.
abstract class ForceUpdateSheet {
  static Future<void> show(BuildContext context, {required String version, required String storeUrl}) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: context.color.surface,
      barrierColor: AppColors.c0A0F1C.withValues(alpha: 0.45),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        final s = sheetContext.s;
        final c = sheetContext.color;
        final bottom = MediaQuery.paddingOf(sheetContext).bottom;
        return PopScope(
          canPop: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, bottom > 0 ? bottom + 8 : 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 30),
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AppSvgIcon(sheetContext.appSvgs.refresh, size: 30, color: c.primary),
                ),
                const SizedBox(height: 12),
                Text(
                  s.newVersionTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s.newVersionText(version),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    height: 19 / 13,
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: s.update,
                  onPressed: () => sl<UrlLauncherService>().launchInBrowser(storeUrl),
                ),
                const SizedBox(height: 12),
                Text(
                  s.updateRequired,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: c.hint,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
