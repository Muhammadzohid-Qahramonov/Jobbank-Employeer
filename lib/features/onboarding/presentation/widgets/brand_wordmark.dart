import '../../../../src.dart';

/// Splash'dagi brend bloki (dizayn E0.1): 112px logo, "Jobbank" (38/800,
/// "bank" ko'k) + "USTA" belgisi va "Ustalar uchun ilova".
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(context.appPngs.logoMark, width: 112, height: 112),
        const SizedBox(height: 26),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Job', style: TextStyle(color: c.textPrimary)),
                  TextSpan(text: 'bank', style: TextStyle(color: c.primary)),
                ],
              ),
              style: const TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 38,
                height: 46 / 38,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.76,
              ),
            ),
            const SizedBox(width: 10),
            const UstaBadge(),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          s.appTagline,
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Ko'k "USTA" belgisi (radius 10, 13/800 oq).
class UstaBadge extends StatelessWidget {
  final double fontSize;

  const UstaBadge({super.key, this.fontSize = 13});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.77, vertical: fontSize * 0.38),
      decoration: BoxDecoration(color: context.color.primary, borderRadius: BorderRadius.circular(10)),
      child: Text(
        'USTA',
        style: TextStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: fontSize,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: AppColors.cFFFFFF,
        ),
      ),
    );
  }
}

/// Tanishtiruv sahifalari sarlavhasidagi kichik logo: 30px belgi + "Jobbank" (22/700).
class BrandSmall extends StatelessWidget {
  const BrandSmall({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(context.appPngs.logoMark, width: 30, height: 30),
        const SizedBox(width: 6),
        Text(
          'Jobbank',
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 22,
            height: 27 / 22,
            fontWeight: FontWeight.w700,
            color: context.color.textPrimary,
          ),
        ),
      ],
    );
  }
}
