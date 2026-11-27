import '../../src.dart';

/// Kvadrat belgilash qutisi (dizayn: 20×20, radius 6).
class AppCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final double size;

  const AppCheckbox({super.key, required this.value, this.onChanged, this.size = 20});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: value ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: value ? c.primary : c.border, width: 1.5),
        ),
        child: value
            ? AppSvgIcon(context.appSvgs.check, size: size * 0.6, color: c.onPrimary)
            : null,
      ),
    );
  }
}

/// Radio doira (dizayn: tanlangani — ko'k hoshiya ichida ko'k nuqta).
class AppRadio extends StatelessWidget {
  final bool selected;
  final bool enabled;

  const AppRadio({super.key, required this.selected, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? c.primary : c.border,
          width: selected ? 2 : 1.5,
        ),
      ),
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
            )
          : null,
    );
  }
}
