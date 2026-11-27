import '../../src.dart';

/// Toast turlari.
enum AppToastType { success, error, warning, info }

/// Ilovaning maxsus toast xabarlari (dizayn E11.1): ekran tepasidan (status
/// bar ostidan) tushib keladi, 4 soniyadan keyin o'zi yopiladi. Bosib
/// turilsa to'xtaydi, yuqoriga surilsa yopiladi. Bir vaqtda bittasi ko'rinadi.
///
/// ```dart
/// AppToast.success(context, 'Saqlandi');
/// AppToast.error(context, failure.message);
/// AppToast.warning(context, 'Internet sekin');
/// AppToast.info(context, 'Yangi versiya mavjud');
/// ```
abstract class AppToast {
  static const Duration _duration = Duration(seconds: 4);

  static void success(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppToastType.success, title: title);

  static void error(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppToastType.error, title: title);

  static void warning(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppToastType.warning, title: title);

  static void info(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppToastType.info, title: title);

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    String? title,
    Duration duration = _duration,
  }) {
    final s = context.s;
    final colors = context.color;
    final heading = title ?? _defaultTitle(s, type);

    // Bir vaqtda bitta toast.
    toastification.dismissAll(delayForAnimation: false);
    // context berilmaydi — ToastificationWrapper (root navigator overlay) orqali
    // chiqadi, shuning uchun sahifa yopilgandan keyin ham ko'rinadi.
    toastification.showCustom(
      alignment: Alignment.topCenter,
      autoCloseDuration: duration,
      animationDuration: const Duration(milliseconds: 350),
      animationBuilder: (context, animation, alignment, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, -0.6), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
      builder: (_, item) => AppToastCard(
        type: type,
        title: heading,
        message: message,
        colors: colors,
        duration: duration,
        item: item,
        onClose: () => toastification.dismiss(item),
      ),
    );
  }

  static String _defaultTitle(AppStrings s, AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return s.toastSuccess;
      case AppToastType.error:
        return s.toastError;
      case AppToastType.warning:
        return s.toastWarning;
      case AppToastType.info:
        return s.toastInfo;
    }
  }
}

/// Toast kartasi: to'q fon, rangli ikonka belgisi, vaqt chizig'i.
class AppToastCard extends StatefulWidget {
  final AppToastType type;
  final String title;
  final String message;
  final AppThemeColors colors;
  final Duration duration;
  final ToastificationItem? item;
  final VoidCallback onClose;

  const AppToastCard({
    super.key,
    required this.type,
    required this.title,
    required this.message,
    required this.colors,
    required this.onClose,
    this.duration = const Duration(seconds: 4),
    this.item,
  });

  @override
  State<AppToastCard> createState() => _AppToastCardState();
}

class _AppToastCardState extends State<AppToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: widget.duration)..forward();

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  Color get _accent => switch (widget.type) {
        AppToastType.success => widget.colors.success,
        AppToastType.error => widget.colors.danger,
        AppToastType.warning => widget.colors.warning,
        AppToastType.info => widget.colors.info,
      };

  /// Belgi ichidagi oq glif: ✓, ✕, !, i (dizayn `Icon/toast_*`).
  Widget _glyph(BuildContext context) {
    Widget text(String value) => Text(
          value,
          style: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 17,
            height: 1,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        );
    return switch (widget.type) {
      AppToastType.success => AppSvgIcon(context.appSvgs.checkLine, size: 16, color: Colors.white),
      AppToastType.error => AppSvgIcon(context.appSvgs.xMark, size: 15, color: Colors.white),
      AppToastType.warning => text('!'),
      AppToastType.info => text('i'),
    };
  }

  /// Bosib turilganda vaqt to'xtaydi (o'qib olish uchun).
  void _pause() {
    _progress.stop();
    widget.item?.pause();
  }

  void _resume() {
    _progress.forward();
    widget.item?.start();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Ikkala rejimda ham bir xil to'q karta (dizayn 9.1).
    const background = AppColors.c171F33;
    const titleColor = Colors.white;
    const textColor = AppColors.cCCD6E5;

    final media = MediaQuery.of(context);
    // Status bar ostida, 6px bo'shliq bilan.
    final top = media.viewPadding.top + 6;

    return Padding(
      padding: EdgeInsets.fromLTRB(8, top, 8, 6),
      child: Dismissible(
        key: ValueKey(widget.item ?? widget.message),
        direction: DismissDirection.up,
        onDismissed: (_) {
          final item = widget.item;
          if (item != null) {
            toastification.dismiss(item, showRemoveAnimation: false);
          } else {
            widget.onClose();
          }
        },
        child: Listener(
          onPointerDown: (_) => _pause(),
          onPointerUp: (_) => _resume(),
          onPointerCancel: (_) => _resume(),
          child: Material(
            color: AppColors.transparent,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 520),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0A0F1F).withValues(alpha: isDark ? 0.5 : 0.28),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.25),
                              shape: BoxShape.circle,
                            ),
                            child: Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                              child: _glyph(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  style: const TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 14,
                                    height: 17 / 14,
                                    fontWeight: FontWeight.w600,
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.message,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: AppTextStyles.fontFamily,
                                    fontSize: 12.5,
                                    height: 17 / 12.5,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkResponse(
                            onTap: widget.onClose,
                            radius: 18,
                            child: AppSvgIcon(
                              context.appSvgs.closeSmall,
                              size: 20,
                              color: AppColors.c9CA3AF,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Vaqt chizig'i (toast qachon yopilishini ko'rsatadi).
                    AnimatedBuilder(
                      animation: _progress,
                      builder: (context, _) => Container(
                        height: 3,
                        color: Colors.white.withValues(alpha: 0.08),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: 1 - _progress.value,
                          child: Container(height: 3, color: accent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
