import '../../src.dart';

/// "Qo'llab-quvvatlash" oynasi (dizayn E10.12): Telegram bot, qo'ng'iroq va
/// ish vaqti.
abstract class SupportSheet {
  static Future<void> show(BuildContext context) {
    return showAppSheet<void>(
      context,
      builder: (sheetContext) {
        final s = sheetContext.s;
        final c = sheetContext.color;
        final launcher = sl<UrlLauncherService>();
        // `GET /public/app-config` → `support` (yuklanmagan bo'lsa — standart).
        final config = sl<AppConfigService>().current;
        return AppSheetBody(
          title: s.support,
          subtitle: s.supportHint,
          children: [
            SheetActionTile(
              icon: sheetContext.appSvgs.sendBold,
              title: s.writeInTelegram,
              subtitle: '@${config.supportTelegram}',
              onTap: () {
                Navigator.of(sheetContext).pop();
                launcher.launchInBrowser('https://t.me/${config.supportTelegram}');
              },
            ),
            SheetActionTile(
              icon: sheetContext.appSvgs.calling,
              color: c.success,
              title: s.makeCall,
              subtitle: PhoneUtils.pretty(config.supportPhone),
              onTap: () {
                Navigator.of(sheetContext).pop();
                launcher.makePhoneCall(config.supportPhone);
              },
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.surfaceSecondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  AppSvgIcon(sheetContext.appSvgs.timeCircle, size: 16, color: c.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.supportHours,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
