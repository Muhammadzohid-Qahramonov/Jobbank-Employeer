import '../../../../src.dart';

/// Bildirishnoma turining belgisi va rangi — ro'yxatda ([NotificationTile])
/// va ilova ochiq paytdagi push bannerida ([PushBanner]) bir xil.
abstract final class NotificationVisual {
  static (String icon, Color color) of(BuildContext context, NotificationType type) {
    final c = context.color;
    final svgs = context.appSvgs;
    return switch (type) {
      NotificationType.quickOrder => (svgs.lightning, c.danger),
      NotificationType.newOrder => (svgs.clipboardCheck, c.primary),
      NotificationType.rating => (svgs.starBold, AppColors.cF59E0B),
      NotificationType.cancelled => (svgs.closeSmall, c.danger),
      NotificationType.report => (svgs.graph, AppColors.c16A34A),
      NotificationType.schedule => (svgs.calendar, c.primary),
      NotificationType.verified => (svgs.shieldDoneBold, AppColors.c16A34A),
      NotificationType.chat => (svgs.messageCircle, c.primary),
      NotificationType.system => (svgs.infoCircle, c.primary),
    };
  }
}
