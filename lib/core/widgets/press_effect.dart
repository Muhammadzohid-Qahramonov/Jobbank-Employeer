import 'package:flutter/services.dart';

import '../../src.dart';

/// Bosilganda yengil kichrayish va xiralashish (press effekti).
///
/// Bosishni o'zi qabul qilmaydi — faqat ko'rinish: ichidagi `InkWell` /
/// `GestureDetector` avvalgidek ishlaydi. Ro'yxat surilganda (barmoq
/// [_slop] dan ko'p siljisa) effekt bekor bo'ladi.
class PressEffect extends StatefulWidget {
  final Widget? child;

  /// Bosilgan holatga qarab chiziladigan vidjet (masalan fon rangini
  /// o'zgartirish uchun) — [child] o'rniga.
  final Widget Function(BuildContext context, bool pressed)? builder;

  /// `false` — effekt yo'q (masalan tugma o'chiq yoki yuklanmoqda).
  final bool enabled;

  /// Bosilgandagi o'lcham (1 — o'zgarmaydi).
  final double scale;

  /// Bosilgandagi shaffoflik (1 — o'zgarmaydi).
  final double opacity;

  const PressEffect({
    super.key,
    required Widget this.child,
    this.enabled = true,
    this.scale = 0.97,
    this.opacity = 0.9,
  }) : builder = null;

  /// Bosilganda rang o'zgaradigan variant: `builder(context, pressed)`.
  const PressEffect.builder({
    super.key,
    required Widget Function(BuildContext context, bool pressed) this.builder,
    this.enabled = true,
    this.scale = 0.97,
    this.opacity = 1,
  }) : child = null;

  /// Bosilgandagi standart fon rangi (asosiy rangning och tusi).
  static Color pressedColor(BuildContext context) =>
      context.color.primary.withValues(alpha: context.isDarkMode ? 0.16 : 0.10);

  /// Tab / menyu almashganda yengil tebranish.
  static void selection() => HapticFeedback.selectionClick();

  /// Asosiy amal tugmasi (FAB) uchun.
  static void light() => HapticFeedback.lightImpact();

  @override
  State<PressEffect> createState() => _PressEffectState();
}

class _PressEffectState extends State<PressEffect> {
  static const double _slop = 12;

  bool _pressed = false;
  Offset? _start;

  void _set(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.builder?.call(context, _pressed && widget.enabled) ?? widget.child!;
    if (!widget.enabled) return content;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) {
        _start = e.position;
        _set(true);
      },
      onPointerMove: (e) {
        final start = _start;
        if (start != null && (e.position - start).distance > _slop) _set(false);
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: Duration(milliseconds: _pressed ? 90 : 160),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: _pressed ? widget.opacity : 1,
          duration: const Duration(milliseconds: 120),
          child: content,
        ),
      ),
    );
  }
}
