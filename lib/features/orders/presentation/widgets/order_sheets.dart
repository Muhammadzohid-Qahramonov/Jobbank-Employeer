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
                order.clientPhone,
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
enum NavigatorApp {
  yandexNavigator,
  yandexMaps,
  googleMaps;

  static const _prefsKey = 'route_navigator_app';

  /// "Tanlovni eslab qolish" bilan saqlangan ilova (bo'lmasa — `null`).
  static NavigatorApp? get saved {
    final name = sl<SharedPreferencesService>().getString(key: _prefsKey);
    for (final app in values) {
      if (app.name == name) return app;
    }
    return null;
  }

  static Future<void> save(NavigatorApp? app) {
    final prefs = sl<SharedPreferencesService>();
    return app == null ? prefs.remove(key: _prefsKey) : prefs.setString(key: _prefsKey, value: app.name);
  }

  String label(AppStrings s) => switch (this) {
        NavigatorApp.yandexNavigator => s.yandexNavigator,
        NavigatorApp.yandexMaps => s.yandexMaps,
        NavigatorApp.googleMaps => s.googleMaps,
      };

  /// Ilova belgisidagi qisqa yozuv va rangi.
  (String, Color) badge(AppThemeColors c) => switch (this) {
        NavigatorApp.yandexNavigator => ('YN', c.danger),
        NavigatorApp.yandexMaps => ('YX', c.warning),
        NavigatorApp.googleMaps => ('G', c.success),
      };

  /// Ustaning joylashuvidan buyurtma manziligacha avtomobil marshrutini
  /// ochadi. Ilova o'rnatilmagan bo'lsa — brauzerda.
  Future<void> open(OrderEntity order) async {
    final launcher = sl<UrlLauncherService>();
    final point = order.location;
    if (point == null) {
      final query = Uri.encodeComponent(order.fullAddress.isEmpty ? order.address : order.fullAddress);
      await launcher.launchInBrowser(
        this == NavigatorApp.googleMaps
            ? 'https://www.google.com/maps/search/?api=1&query=$query'
            : 'https://yandex.uz/maps/?text=$query',
      );
      return;
    }
    final lat = point.latitude;
    final lng = point.longitude;
    final yandexWeb = 'https://yandex.uz/maps/?rtext=~$lat,$lng&rtt=auto';
    Future<bool> app(String uri) =>
        launcher.launchCustomUri(Uri.parse(uri), mode: LaunchMode.externalApplication);

    switch (this) {
      case NavigatorApp.yandexNavigator:
        if (await app('yandexnavi://build_route_on_map?lat_to=$lat&lon_to=$lng')) return;
        if (await app('yandexmaps://maps.yandex.ru/?rtext=~$lat,$lng&rtt=auto')) return;
        await launcher.launchInBrowser(yandexWeb);
      case NavigatorApp.yandexMaps:
        if (await app('yandexmaps://maps.yandex.ru/?rtext=~$lat,$lng&rtt=auto')) return;
        await launcher.launchInBrowser(yandexWeb);
      case NavigatorApp.googleMaps:
        if (Platform.isIOS && await app('comgooglemaps://?daddr=$lat,$lng&directionsmode=driving')) return;
        final web = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving';
        if (await app(web)) return;
        await launcher.launchInBrowser(web);
    }
  }
}

/// "Yo'nalishni qayerda ochamiz?" oynasi (dizayn E10.6).
class NavigatorSheet extends StatefulWidget {
  final OrderEntity order;

  const NavigatorSheet({super.key, required this.order});

  static Future<NavigatorApp?> show(BuildContext context, OrderEntity order) =>
      showAppSheet<NavigatorApp>(context, builder: (_) => NavigatorSheet(order: order));

  @override
  State<NavigatorSheet> createState() => _NavigatorSheetState();
}

class _NavigatorSheetState extends State<NavigatorSheet> {
  NavigatorApp _app = NavigatorApp.yandexNavigator;
  bool _remember = true;

  Future<void> _open() async {
    await NavigatorApp.save(_remember ? _app : null);
    if (mounted) Navigator.of(context).pop(_app);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return AppSheetBody(
      title: s.whereOpenRoute,
      subtitle: widget.order.address,
      children: [
        for (final app in NavigatorApp.values)
          SheetActionTile(
            leading: _AppBadge(app: app),
            title: app.label(s),
            trailing: SheetTileTrailing.radio,
            selected: app == _app,
            onTap: () => setState(() => _app = app),
          ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _remember = !_remember),
          child: Row(
            children: [
              AppCheckbox(value: _remember, size: 22, onChanged: (v) => setState(() => _remember = v)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.rememberChoice,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        AppButton(
          label: s.open,
          icon: context.appSvgs.map,
          height: 52,
          expand: true,
          onPressed: _open,
        ),
      ],
    );
  }
}

class _AppBadge extends StatelessWidget {
  final NavigatorApp app;

  const _AppBadge({required this.app});

  @override
  Widget build(BuildContext context) {
    final (text, color) = app.badge(context.color);
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.cFFFFFF,
        ),
      ),
    );
  }
}
