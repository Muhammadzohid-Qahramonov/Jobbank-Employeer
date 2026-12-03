import '../../src.dart';

/// Dialog ikonkasining rangi (dizayn E9: 64×64 doira, rang 12% fonda).
enum DialogTone { primary, success, warning, danger }

/// Markazdagi dialog oynasi (dizayn E09 · "Dialog oynalar").
///
/// Tuzilishi: rangli doira ichida ikonka, sarlavha (19/700), izoh (14/400),
/// ixtiyoriy qo'shimcha blok ([content]) va pastda tugmalar ([actions]).
/// Ikki tugma — yonma-yon, bitta yoki ustma-ust — [actionsVertical].
class AppDialog extends StatelessWidget {
  final String icon;
  final DialogTone tone;
  final String title;
  final String? message;
  final Widget? content;
  final List<Widget> actions;
  final bool actionsVertical;

  const AppDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.actions,
    this.tone = DialogTone.primary,
    this.message,
    this.content,
    this.actionsVertical = false,
  });

  /// Dialogni ochadi (orqa fon — 0A0F1C 55%).
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool dismissible = true,
  }) {
    return showGeneralDialog<T>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: dismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: AppColors.c0A0F1C.withValues(alpha: 0.55),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (dialogContext, _, __) => builder(dialogContext),
      transitionBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(scale: Tween(begin: 0.94, end: 1.0).animate(curved), child: child),
        );
      },
    );
  }

  /// Tasdiqlash dialogi: "Bekor qilish" + asosiy tugma. `true` — tasdiqlandi.
  ///
  /// [acknowledge] berilsa — ostida belgilash qutisi chiqadi va u
  /// belgilanmaguncha asosiy tugma o'chiq turadi (dizayn E9.8).
  static Future<bool> confirm(
    BuildContext context, {
    required String icon,
    required String title,
    required String confirmLabel,
    DialogTone tone = DialogTone.primary,
    String? message,
    Widget? content,
    String? cancelLabel,
    String? confirmIcon,
    AppButtonVariant confirmVariant = AppButtonVariant.primary,
    String? acknowledge,
  }) async {
    final result = await show<bool>(
      context,
      builder: (dialogContext) => _ConfirmDialog(
        icon: icon,
        tone: tone,
        title: title,
        message: message,
        content: content,
        cancelLabel: cancelLabel ?? dialogContext.s.cancel,
        confirmLabel: confirmLabel,
        confirmIcon: confirmIcon,
        confirmVariant: confirmVariant,
        acknowledge: acknowledge,
      ),
    );
    return result ?? false;
  }

  static Color toneColor(BuildContext context, DialogTone tone) {
    final c = context.color;
    return switch (tone) {
      DialogTone.primary => c.primary,
      DialogTone.success => c.success,
      DialogTone.warning => c.warning,
      DialogTone.danger => c.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final color = toneColor(context, tone);
    final dark = context.isDarkMode;
    final media = MediaQuery.of(context);
    // Klaviatura ochilsa dialog uning ustiga ko'tariladi (matn maydoni
    // klaviatura ostida qolmaydi); balandligi yetmasa — ichi aylantiriladi.
    final bottom = media.viewInsets.bottom > media.padding.bottom ? media.viewInsets.bottom : media.padding.bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      padding: EdgeInsets.fromLTRB(24, media.padding.top + 24, 24, bottom + 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (dark ? AppColors.c000000 : AppColors.c0F1729).withValues(alpha: dark ? 0.45 : 0.25),
                    offset: const Offset(0, 16),
                    blurRadius: 40,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: AppSvgIcon(icon, size: 30, color: color),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 19,
                        height: 23 / 19,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 14,
                          height: 20 / 14,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                    if (content != null) ...[
                      const SizedBox(height: 12),
                      content!,
                    ],
                    const SizedBox(height: 28),
                    if (actionsVertical || actions.length == 1)
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        actions[i],
                      ]
                    else
                      Row(
                        children: [
                          for (var i = 0; i < actions.length; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(child: actions[i]),
                          ],
                        ],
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

class _ConfirmDialog extends StatefulWidget {
  final String icon;
  final DialogTone tone;
  final String title;
  final String? message;
  final Widget? content;
  final String cancelLabel;
  final String confirmLabel;
  final String? confirmIcon;
  final AppButtonVariant confirmVariant;
  final String? acknowledge;

  const _ConfirmDialog({
    required this.icon,
    required this.tone,
    required this.title,
    required this.message,
    required this.content,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.confirmIcon,
    required this.confirmVariant,
    required this.acknowledge,
  });

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _acknowledged = false;

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final needsAck = widget.acknowledge != null;
    Widget? content = widget.content;
    if (needsAck) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _acknowledged = !_acknowledged),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: c.danger.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCheckbox(
                value: _acknowledged,
                size: 22,
                onChanged: (v) => setState(() => _acknowledged = v),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.acknowledge!,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return AppDialog(
      icon: widget.icon,
      tone: widget.tone,
      title: widget.title,
      message: widget.message,
      content: content,
      actions: [
        AppButton.tonal(
          label: widget.cancelLabel,
          horizontalPadding: 10,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: widget.confirmLabel,
          icon: widget.confirmIcon,
          variant: widget.confirmVariant,
          horizontalPadding: 10,
          onPressed: needsAck && !_acknowledged ? null : () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
