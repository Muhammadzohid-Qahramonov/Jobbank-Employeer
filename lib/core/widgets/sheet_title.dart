import '../../src.dart';

/// Bottom sheet sarlavhasi va izohi (dizayn: "Rad etish sababi" 20/700 +
/// 13/400 izoh).
class SheetTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const SheetTitle({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.appTextTheme.headlineMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 13,
              height: 18 / 13,
              color: c.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
