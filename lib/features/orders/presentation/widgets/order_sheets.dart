import '../../../../src.dart';

/// "Buyurtma qabul qilindi!" dialogi (dizayn E9.2). `true` — "Buyurtmani ochish".
abstract class OrderAcceptedDialog {
  static Future<bool> show(BuildContext context, OrderEntity order) async {
    final result = await AppDialog.show<bool>(
      context,
      builder: (dialogContext) {
        final s = dialogContext.s;
        final c = dialogContext.color;
        return AppDialog(
          icon: dialogContext.appSvgs.tickSquareBold,
          tone: DialogTone.success,
          title: s.orderAcceptedTitle,
          message: s.orderAcceptedText,
          actionsVertical: true,
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: c.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                ServiceIconBox(kind: order.kind, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.serviceTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 14,
                          height: 17 / 14,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        order.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 12,
                          height: 15 / 12,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            AppButton(
              label: s.openOrder,
              icon: dialogContext.appSvgs.arrowRight,
              expand: true,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
            AppButton.tonal(
              label: s.close,
              expand: true,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }
}

/// Buyurtma amallari oynasidagi tanlovlar (dizayn E10.3).
enum OrderSheetAction { call, message, route, copyAddress, cancel }

/// "JB-2481" — buyurtma amallari oynasi (dizayn E10.3).
abstract class OrderActionsSheet {
  static Future<OrderSheetAction?> show(BuildContext context, OrderEntity order) {
    return showAppSheet<OrderSheetAction>(
      context,
      builder: (sheetContext) {
        final s = sheetContext.s;
        final c = sheetContext.color;
        final svgs = sheetContext.appSvgs;
        void pop(OrderSheetAction action) => Navigator.of(sheetContext).pop(action);
        return AppSheetBody(
          title: order.number,
          subtitle: '${order.serviceTitle} · ${order.clientName}',
          children: [
            SheetActionTile(
              icon: svgs.calling,
              color: c.success,
              title: s.callClient,
              onTap: () => pop(OrderSheetAction.call),
            ),
            SheetActionTile(
              icon: svgs.chat,
              title: s.writeToClient,
              onTap: () => pop(OrderSheetAction.message),
            ),
            SheetActionTile(
              icon: svgs.map,
              title: s.openRoute,
              onTap: () => pop(OrderSheetAction.route),
            ),
            SheetActionTile(
              icon: svgs.document,
              color: c.textSecondary,
              title: s.copyAddress,
              onTap: () => pop(OrderSheetAction.copyAddress),
            ),
            if (order.status.isActive)
              SheetActionTile(
                icon: svgs.closeSmall,
                color: c.danger,
                title: s.cancelOrder,
                titleColor: c.danger,
                trailing: SheetTileTrailing.none,
                onTap: () => pop(OrderSheetAction.cancel),
              ),
          ],
        );
      },
    );
  }
}

/// "Bekor qilish sababi" oynasi (dizayn E10.4): sabab va mijozga majburiy
/// izoh (300 belgigacha). "Sabab — izoh" matnini qaytaradi.
class CancelOrderSheet extends StatefulWidget {
  const CancelOrderSheet({super.key});

  static Future<String?> show(BuildContext context) =>
      showAppSheet<String>(context, builder: (_) => const CancelOrderSheet());

  @override
  State<CancelOrderSheet> createState() => _CancelOrderSheetState();
}

class _CancelOrderSheetState extends State<CancelOrderSheet> {
  static const _maxComment = 300;

  int _selected = 0;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final reasons = [
      s.cancelClientNoAnswer,
      s.cancelClientAsked,
      s.cancelWrongAddress,
      s.cancelNoParts,
      s.reasonOther,
    ];
    final comment = _comment.text.trim();
    return AppSheetBody(
      title: s.cancelReasonTitle,
      subtitle: s.cancelReasonHint,
      children: [
        for (var i = 0; i < reasons.length; i++)
          SheetActionTile.choice(
            title: reasons[i],
            selected: i == _selected,
            onTap: () => setState(() => _selected = i),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: FieldLabel(label: s.commentToClient, requiredMark: true)),
                Text(
                  '${_comment.text.length} / $_maxComment',
                  style: context.appTextTheme.labelSmall.copyWith(color: c.hint),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _comment,
              minLines: 3,
              maxLines: 5,
              maxLength: _maxComment,
              onChanged: (_) => setState(() {}),
              style: AppTextField.inputStyle(context).copyWith(fontSize: 13.5, height: 19 / 13.5),
              decoration: InputDecoration(
                hintText: s.commentToClientHint,
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s.commentVisibleToClient,
              style: context.appTextTheme.labelSmall.copyWith(color: c.hint),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSvgIcon(context.appSvgs.dangerBold, size: 18, color: c.warning),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.cancelWarning,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    height: 17 / 12,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        SheetButtonsRow(
          left: AppButton.tonal(
            label: s.back,
            height: 52,
            onPressed: () => Navigator.of(context).pop(),
          ),
          right: AppButton(
            label: s.cancel,
            height: 52,
            variant: AppButtonVariant.dangerSolid,
            // API: sabab va izoh alohida maydonlarda yuboriladi.
            onPressed: comment.isEmpty ? null : () => Navigator.of(context).pop('${reasons[_selected]} — $comment'),
          ),
        ),
      ],
    );
  }
}

/// Mijozga qo'ng'iroq oynasi (dizayn E10.5). `true` — "Qo'ng'iroq qilish".
abstract class CallClientSheet {
  static Future<bool?> show(BuildContext context, OrderEntity order) {
    return showAppSheet<bool>(
      context,
      builder: (sheetContext) {
        final s = sheetContext.s;
        final c = sheetContext.color;
        return AppSheetBody(
          gap: 12,
          header: Column(
            children: [
              InitialsAvatar(name: order.clientName, size: 64),
              const SizedBox(height: 6),
              Text(
                order.clientName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 18,
                  height: 22 / 18,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                PhoneUtils.display(order.clientPhone),
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 16,
                  height: 20 / 16,
                  fontWeight: FontWeight.w500,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.clientOrderLine(order.number),
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 12,
                  height: 15 / 12,
                  color: c.hint,
                ),
              ),
            ],
          ),
          children: [
            AppButton.success(
              label: s.makeCall,
              icon: sheetContext.appSvgs.calling,
              height: 52,
              expand: true,
              onPressed: () => Navigator.of(sheetContext).pop(true),
            ),
            AppButton.tonal(
              label: s.cancel,
              height: 52,
              expand: true,
              onPressed: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        );
      },
    );
  }
}

/// Yo'nalishni ochish uchun navigator ilovalari (dizayn E10.6).
/// Telefonda o'rnatilgan xarita / navigator ilovalari (Telegram'dagi
/// "Yo'nalish" kabi). Faqat o'rnatilganlari ro'yxatda chiqadi.
enum NavigatorApp {
  appleMaps,
  googleMaps,
  yandexNavigator,
  yandexMaps,
  twoGis,
  waze;

  String label(AppStrings s) => switch (this) {
        NavigatorApp.appleMaps => s.appleMaps,
        NavigatorApp.googleMaps => s.googleMaps,
        NavigatorApp.yandexNavigator => s.yandexNavigator,
        NavigatorApp.yandexMaps => s.yandexMaps,
        NavigatorApp.twoGis => '2GIS',
        NavigatorApp.waze => 'Waze',
      };

  /// Ilova belgisidagi qisqa yozuv va rangi.
  (String, Color) get badge => switch (this) {
        NavigatorApp.appleMaps => ('', const Color(0xFF34C759)),
        NavigatorApp.googleMaps => ('G', const Color(0xFF34A853)),
        NavigatorApp.yandexNavigator => ('YN', const Color(0xFFFC3F1D)),
        NavigatorApp.yandexMaps => ('Y', const Color(0xFFFFCC00)),
        NavigatorApp.twoGis => ('2G', const Color(0xFF19AA1E)),
        NavigatorApp.waze => ('W', const Color(0xFF33CCFF)),
      };

  /// Manzilgacha avtomobil marshruti (ilova sxemasi).
  String routeUri(double lat, double lng) => switch (this) {
        NavigatorApp.appleMaps => 'maps://?daddr=$lat,$lng&dirflg=d',
        NavigatorApp.googleMaps => Platform.isIOS
            ? 'comgooglemaps://?daddr=$lat,$lng&directionsmode=driving'
            : 'google.navigation:q=$lat,$lng&mode=d',
        NavigatorApp.yandexNavigator => 'yandexnavi://build_route_on_map?lat_to=$lat&lon_to=$lng',
        NavigatorApp.yandexMaps => 'yandexmaps://maps.yandex.ru/?rtext=~$lat,$lng&rtt=auto',
        NavigatorApp.twoGis => 'dgis://2gis.ru/routeSearch/rsType/car/to/$lng,$lat',
        NavigatorApp.waze => 'waze://?ll=$lat,$lng&navigate=yes',
      };

  /// O'rnatilganligini tekshirish uchun sxema (iOS: Info.plist →
  /// `LSApplicationQueriesSchemes`, Android: manifest → `<queries>`).
  String get probeUri => switch (this) {
        NavigatorApp.appleMaps => 'maps://',
        NavigatorApp.googleMaps => Platform.isIOS ? 'comgooglemaps://' : 'google.navigation:q=0,0',
        NavigatorApp.yandexNavigator => 'yandexnavi://',
        NavigatorApp.yandexMaps => 'yandexmaps://',
        NavigatorApp.twoGis => 'dgis://',
        NavigatorApp.waze => 'waze://',
      };

  /// Telefonda o'rnatilgan ilovalar (Apple Maps iOS'da doim bor).
  static Future<List<NavigatorApp>> installed() async {
    final launcher = sl<UrlLauncherService>();
    final result = <NavigatorApp>[];
    for (final app in values) {
      if (app == NavigatorApp.appleMaps) {
        if (Platform.isIOS) result.add(app);
        continue;
      }
      try {
        if (await launcher.canLaunchCustomUrl(app.probeUri)) result.add(app);
      } catch (_) {}
    }
    return result;
  }

  Future<bool> open(double lat, double lng) =>
      sl<UrlLauncherService>().launchCustomUri(Uri.parse(routeUri(lat, lng)), mode: LaunchMode.externalApplication);
}

/// "Yo'nalishni ochish" (Telegram'dagi kabi): telefondagi xarita ilovalari
/// ro'yxati; bittasi bosilsa — darhol marshrut ochiladi. Android'da yana
/// "Boshqa ilova" (tizim tanlovi), ilova topilmasa — brauzer.
class NavigatorSheet extends StatelessWidget {
  final OrderEntity order;
  final List<NavigatorApp> apps;

  const NavigatorSheet({super.key, required this.order, required this.apps});

  static Future<void> show(BuildContext context, OrderEntity order) async {
    final apps = await NavigatorApp.installed();
    if (!context.mounted) return;
    await showAppSheet<void>(context, builder: (_) => NavigatorSheet(order: order, apps: apps));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final point = order.location;
    final launcher = sl<UrlLauncherService>();
    void close() => Navigator.of(context).pop();
    final address = order.fullAddress.isEmpty ? order.address : order.fullAddress;
    final query = Uri.encodeComponent(address);

    return AppSheetBody(
      title: s.openRoute,
      subtitle: address,
      children: [
        if (point != null)
          for (final app in apps)
            SheetActionTile(
              leading: _AppBadge(app: app),
              title: app.label(s),
              onTap: () async {
                close();
                if (!await app.open(point.latitude, point.longitude)) {
                  await launcher.launchInBrowser(
                    'https://www.google.com/maps/dir/?api=1&destination=${point.latitude},${point.longitude}&travelmode=driving',
                  );
                }
              },
            ),
        // Android: tizimning "Qaysi ilovada ochish" oynasi (geo:).
        if (point != null && Platform.isAndroid)
          SheetActionTile(
            icon: context.appSvgs.map,
            title: s.otherApp,
            onTap: () {
              close();
              launcher.launchCustomUri(
                Uri.parse('geo:${point.latitude},${point.longitude}?q=${point.latitude},${point.longitude}($query)'),
                mode: LaunchMode.externalApplication,
              );
            },
          ),
        // Ilova topilmasa yoki koordinata yo'q bo'lsa — brauzerda.
        if (point == null || apps.isEmpty)
          SheetActionTile(
            icon: context.appSvgs.globe,
            color: c.primary,
            title: s.openInBrowser,
            onTap: () {
              close();
              launcher.launchInBrowser(
                point == null
                    ? 'https://yandex.uz/maps/?text=$query'
                    : 'https://www.google.com/maps/dir/?api=1&destination=${point.latitude},${point.longitude}&travelmode=driving',
              );
            },
          ),
        AppButton.tonal(label: s.cancel, height: 52, expand: true, onPressed: close),
      ],
    );
  }
}

class _AppBadge extends StatelessWidget {
  final NavigatorApp app;

  const _AppBadge({required this.app});

  @override
  Widget build(BuildContext context) {
    final (text, color) = app.badge;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: app == NavigatorApp.appleMaps
          ? AppSvgIcon(context.appSvgs.map, size: 20, color: AppColors.cFFFFFF)
          : Text(
              text,
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: app == NavigatorApp.yandexMaps ? const Color(0xFF1F2937) : AppColors.cFFFFFF,
              ),
            ),
    );
  }
}
