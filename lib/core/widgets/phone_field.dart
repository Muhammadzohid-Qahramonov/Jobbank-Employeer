import '../../src.dart';

/// "+998" prefiksli telefon maydoni. Qiymat "90 123 45 67" ko'rinishida.
/// Backendga yuborishdan oldin [PhoneUtils] bilan normallashtiring.
class PhoneField extends StatefulWidget {
  final TextEditingController controller;
  final String? label;
  final TextInputAction textInputAction;

  /// "+998" dan keyin vertikal ajratgich (auth sahifalari dizayni).
  final bool divider;
  final bool requiredMark;
  final ValueChanged<String>? onSubmitted;

  const PhoneField({
    super.key,
    required this.controller,
    this.label,
    this.textInputAction = TextInputAction.next,
    this.divider = true,
    this.requiredMark = false,
    this.onSubmitted,
  });

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  final _mask = MaskTextInputFormatter(
    mask: '## ### ## ##',
    filter: {'#': RegExp(r'[0-9]')},
  );

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      label: widget.label ?? context.s.yourPhone,
      requiredMark: widget.requiredMark,
      hint: '90 123 45 67',
      keyboardType: TextInputType.phone,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      inputFormatters: [_mask],
      prefix: Padding(
        padding: const EdgeInsets.only(left: 14, right: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🇺🇿', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Text(
              '+998',
              style: AppTextField.inputStyle(context).copyWith(fontWeight: FontWeight.w600),
            ),
            if (widget.divider) ...[
              const SizedBox(width: 10),
              Container(width: 1, height: 22, color: context.color.border),
            ],
          ],
        ),
      ),
      validator: (value) =>
          PhoneUtils.isValid(value ?? '') ? null : context.s.invalidPhone,
    );
  }
}
