import '../../src.dart';

/// O'zgartirib bo'lmaydigan maydon (dizayn: kulrang fon, o'ngda 🔒) —
/// masalan telefon raqam yoki avtomatik kategoriya.
class LockedField extends StatelessWidget {
  final String? label;
  final String value;

  /// Chapdagi ikonka (SVG yo'li) yoki widget.
  final String? icon;
  final Widget? leading;

  /// Maydon ostidagi izoh.
  final String? helper;

  /// Izoh oldidagi ikonka va rangi (masalan "✓ MyID orqali tasdiqlangan").
  final String? helperIcon;
  final Color? helperColor;

  const LockedField({
    super.key,
    this.label,
    required this.value,
    this.icon,
    this.leading,
    this.helper,
    this.helperIcon,
    this.helperColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          FieldLabel(label: label!),
          const SizedBox(height: 8),
        ],
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: c.surfaceSecondary,
            borderRadius: context.radius.textField,
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 10),
              ] else if (icon != null) ...[
                AppSvgIcon(icon!, size: 20, color: c.textSecondary),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextField.inputStyle(context),
                ),
              ),
              AppSvgIcon(context.appSvgs.lock, size: 20, color: c.textSecondary),
            ],
          ),
        ),
        if (helper != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              if (helperIcon != null) ...[
                AppSvgIcon(helperIcon!, size: 13, color: helperColor ?? c.hint),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Text(
                  helper!,
                  style: context.appTextTheme.caption.copyWith(
                    color: helperColor ?? c.hint,
                    fontWeight: helperColor == null ? null : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Bosilganda tanlov oynasini ochadigan maydon (chapda ikonka, o'ngda ⌄).
class PickerField extends StatelessWidget {
  final String? label;
  final bool requiredMark;
  final String value;
  final String? icon;
  final VoidCallback? onTap;

  const PickerField({
    super.key,
    this.label,
    this.requiredMark = false,
    required this.value,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          FieldLabel(label: label!, requiredMark: requiredMark),
          const SizedBox(height: 8),
        ],
        Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: context.radius.textField,
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      AppSvgIcon(icon!, size: 20, color: c.textSecondary),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextField.inputStyle(context),
                      ),
                    ),
                    AppSvgIcon(context.appSvgs.chevronDown, size: 20, color: c.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
