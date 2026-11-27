import 'package:flutter/services.dart';

import '../../src.dart';

/// Ustida yorlig'i (label) bo'lgan matn maydoni.
class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;

  /// Matnga qarab o'sadigan maydon uchun (masalan 1..4 qator).
  final int? minLines;
  final bool obscureText;
  final bool readOnly;
  final bool requiredMark;
  final Widget? prefix;
  final Widget? suffix;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.obscureText = false,
    this.readOnly = false,
    this.requiredMark = false,
    this.prefix,
    this.suffix,
    this.inputFormatters,
    this.validator,
    this.onSubmitted,
    this.onChanged,
  });

  /// Maydon ichidagi matn (dizayn: 15/500).
  static TextStyle inputStyle(BuildContext context) => TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w500,
        color: context.color.textPrimary,
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: label, requiredMark: requiredMark),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          maxLines: maxLines,
          minLines: minLines,
          obscureText: obscureText,
          readOnly: readOnly,
          inputFormatters: inputFormatters,
          validator: validator,
          onFieldSubmitted: onSubmitted,
          onChanged: onChanged,
          style: AppTextField.inputStyle(context),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefix,
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}

/// Maydon ustidagi yorliq (dizayn: 13/600, ikkinchi darajali rang,
/// majburiy maydonda " *").
class FieldLabel extends StatelessWidget {
  final String label;
  final bool requiredMark;

  const FieldLabel({super.key, required this.label, this.requiredMark = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      requiredMark ? '$label *' : label,
      style: TextStyle(
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 13,
        height: 16 / 13,
        fontWeight: FontWeight.w600,
        color: context.color.textSecondary,
      ),
    );
  }
}
