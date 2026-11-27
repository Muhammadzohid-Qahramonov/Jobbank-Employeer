import '../../src.dart';

/// Dizayndagi `Switch` (46×26): yoqilgan — ko'k trek, oq tugmacha;
/// o'chiq — kulrang trek.
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Yoqilgan trek rangi (standart — `primary`).
  final Color? activeColor;

  /// Tugmacha rangi (standart — oq).
  final Color? thumbColor;

  const AppSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.activeColor,
    this.thumbColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 46,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? (activeColor ?? c.primary) : c.border,
          borderRadius: BorderRadius.circular(13),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: thumbColor ?? AppColors.cFFFFFF,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.c000000.withValues(alpha: 0.15),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
