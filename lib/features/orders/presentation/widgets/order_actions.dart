import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Buyurtma bo'yicha umumiy amallar (kartalar, bosh sahifa va tafsilot
/// sahifasidan chaqiriladi).
abstract class OrderActions {
  /// Vaqti tugagan tezkor so'rovlar (dialog bir marta chiqishi uchun).
  static final Set<String> _expired = {};

  /// Yangi so'rovni qabul qilish → "Buyurtma qabul qilindi!" dialogi (E9.2).
  ///
  /// "Buyurtmani ochish" — tafsilotga o'tadi; "Yopish" — joyida qoladi
  /// ([replace] = true bo'lsa, so'rov sahifasi yopiladi).
  ///
  /// Qabul qilingach karta ro'yxatdan yo'qoladi (uning `context`i yopiladi),
  /// shuning uchun dialog va navigatsiya root navigator orqali bajariladi.
  static Future<void> accept(BuildContext context, OrderEntity order, {bool replace = false}) async {
    final bloc = context.read<OrdersBloc>()..add(OrderAccepted(order.number));
    final state = await bloc.stream.firstWhere((state) => !state.isBusy(order.number));
    final ctx = context.mounted ? context : rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    if (state.byNumber(order.number)?.status != OrderStatus.assigned) {
      // `410` — taklif muddati o'tgan yoki boshqa ustaga ketgan: tushunarli
      // xabar; so'rov sahifasidan ochilgan bo'lsa — sahifa yopiladi.
      if (state.failure?.isOfferGone ?? false) {
        _expired.add(order.number);
        await _showOfferGone(ctx);
        final nav = context.mounted ? context : rootNavigatorKey.currentContext;
        if (replace && nav != null && nav.mounted && GoRouter.of(nav).canPop()) GoRouter.of(nav).pop();
        return;
      }
      // `409 provider_busy` — usta bir vaqtda faqat bitta faol buyurtma oladi.
      if (state.failure is ServerFailure && (state.failure! as ServerFailure).code == 'provider_busy') {
        await _showBusy(ctx, state.error, state.busyActiveOrder);
        return;
      }
      AppToast.error(ctx, state.error ?? ctx.s.errorGeneric);
      return;
    }
    final open = await OrderAcceptedDialog.show(ctx, order);
    final nav = context.mounted ? context : rootNavigatorKey.currentContext;
    if (nav == null || !nav.mounted) return;
    final router = GoRouter.of(nav);
    final path = AppRoutes.orderDetailPath(order.number);
    if (open) {
      replace ? router.pushReplacement(path) : router.push(path);
    } else if (replace && router.canPop()) {
      router.pop();
    }
  }

  static Future<void> _showOfferGone(BuildContext context) {
    final s = context.s;
    return AppDialog.show<void>(
      context,
      builder: (dialogContext) => AppDialog(
        icon: dialogContext.appSvgs.timeCircle,
        tone: DialogTone.warning,
        title: s.offerGoneTitle,
        message: s.offerGoneText,
        actions: [
          AppButton(
            label: s.understood,
            expand: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  /// "Avval joriy buyurtmani yakunlang" — faol buyurtmani ochish taklifi bilan.
  static Future<void> _showBusy(BuildContext context, String? message, String? activeNumber) async {
    final s = context.s;
    final active = context.read<OrdersBloc>().state.active;
    final number = activeNumber ?? (active.isEmpty ? null : active.first.number);
    final open = await AppDialog.confirm(
      context,
      icon: context.appSvgs.timeCircle,
      tone: DialogTone.warning,
      title: s.finishCurrentOrderTitle,
      message: message ?? s.finishCurrentOrderText,
      confirmLabel: number == null ? s.understood : s.openOrder,
      cancelLabel: number == null ? null : s.close,
    );
    if (open && number != null && context.mounted) {
      GoRouter.of(context).push(AppRoutes.orderDetailPath(number));
    }
  }

  /// Rad etish sababini so'rab, so'rovni rad etadi. `true` — rad etildi.
  static Future<bool> reject(BuildContext context, OrderEntity order) async {
    final bloc = context.read<OrdersBloc>();
    final reason = await RejectReasonSheet.show(context);
    if (reason == null) return false;
    bloc.add(OrderRejected(order.number, reason));
    return true;
  }

  /// Tezkor so'rovga javob berish vaqti tugadi (E9.3): so'rov boshqa ustaga
  /// o'tadi. Dialog faqat ekrandagi (eng ustki) sahifadan ko'rsatiladi —
  /// bosh sahifa va so'rov sahifasidagi taymerlar bir vaqtda tugashi mumkin.
  /// `true` — dialog ko'rsatildi.
  static Future<bool> expire(BuildContext context, OrderEntity order) async {
    final bloc = context.read<OrdersBloc>();
    final current = bloc.state.byNumber(order.number);
    if (current == null || current.status != OrderStatus.newRequest) return false;
    if (_expired.contains(order.number)) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    _expired.add(order.number);
    bloc.add(OrderExpired(order.number));
    final s = context.s;
    await AppDialog.show<void>(
      context,
      dismissible: false,
      builder: (dialogContext) => AppDialog(
        icon: dialogContext.appSvgs.timeCircle,
        tone: DialogTone.danger,
        title: s.timeUpTitle,
        message: s.timeUpText,
        actions: [
          AppButton(
            label: s.understood,
            expand: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
    return true;
  }

  /// "Ishni boshlaysizmi?" (E9.4) → ishni boshlaydi.
  static Future<void> startWork(BuildContext context, OrderEntity order) async {
    final s = context.s;
    final bloc = context.read<OrdersBloc>();
    final confirmed = await AppDialog.confirm(
      context,
      icon: context.appSvgs.lightning,
      title: s.startWorkTitle,
      message: s.startWorkText,
      confirmLabel: s.startShort,
      confirmIcon: context.appSvgs.lightning,
    );
    if (confirmed) bloc.add(OrderWorkStarted(order.number));
  }

  /// Mijozga qo'ng'iroq (E10.5): mijoz ma'lumotlari va "Qo'ng'iroq qilish".
  static Future<void> callClient(BuildContext context, OrderEntity order) async {
    final call = await CallClientSheet.show(context, order);
    if (call != true || !context.mounted) return;
    // STATIK: raqam yashirin ("+998 90 *** ** 21") — haqiqiy raqam API'dan keladi.
    // API: await sl<UrlLauncherService>().makePhoneCall(order.clientPhone);
    if (order.clientPhone.contains('*')) {
      AppToast.info(context, context.s.callUnavailable);
      return;
    }
    await sl<UrlLauncherService>().makePhoneCall(order.clientPhone.replaceAll(' ', ''));
  }

  /// Yo'nalishni ochish: telefondagi xarita ilovalari ro'yxati (Telegram kabi).
  static Future<void> openRoute(BuildContext context, OrderEntity order) =>
      NavigatorSheet.show(context, order);

  /// Manzilni buferga nusxalash.
  static Future<void> copyAddress(BuildContext context, OrderEntity order) async {
    final text = order.fullAddress.isEmpty ? order.address : order.fullAddress;
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) AppToast.success(context, context.s.addressCopied);
  }

  /// "Bekor qilish sababi" (E10.4) → buyurtmani bekor qiladi. `true` — bekor qilindi.
  static Future<bool> cancel(BuildContext context, OrderEntity order) async {
    final bloc = context.read<OrdersBloc>();
    final reason = await CancelOrderSheet.show(context);
    if (reason == null) return false;
    bloc.add(OrderCancelled(order.number, reason));
    final state = await bloc.stream.firstWhere((state) => !state.isBusy(order.number));
    final ctx = context.mounted ? context : rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return false;
    final cancelled = state.byNumber(order.number)?.status == OrderStatus.cancelled;
    if (cancelled) {
      AppToast.success(ctx, ctx.s.orderCancelled);
    } else {
      AppToast.error(ctx, state.error ?? ctx.s.errorGeneric);
    }
    return cancelled;
  }

  /// Buyurtma amallari (E10.3): qo'ng'iroq, yozish, yo'nalish, manzilni
  /// nusxalash va bekor qilish.
  static Future<void> showMore(BuildContext context, OrderEntity order) async {
    final action = await OrderActionsSheet.show(context, order);
    if (action == null || !context.mounted) return;
    switch (action) {
      case OrderSheetAction.call:
        await callClient(context, order);
      case OrderSheetAction.message:
        context.push(AppRoutes.orderChatPath(order.number));
      case OrderSheetAction.route:
        await openRoute(context, order);
      case OrderSheetAction.copyAddress:
        await copyAddress(context, order);
      case OrderSheetAction.cancel:
        final cancelled = await cancel(context, order);
        if (cancelled && context.mounted && context.canPop()) context.pop();
    }
  }
}
