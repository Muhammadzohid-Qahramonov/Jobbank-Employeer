import '../../../../src.dart';

/// Tanishtiruv (dizayn E0.5–E0.7): 3 sahifa, "O'tkazib yuborish",
/// "Keyingi" / "Boshlash" va "Hisobingiz bormi? Kirish".
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  static const int _count = 3;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await sl<SharedPreferencesService>().setBool(key: AppConstants.onboardingSeenKey, value: true);
    if (mounted) context.go(AppRoutes.login);
  }

  void _next() {
    if (_page == _count - 1) {
      _finish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final dark = context.isDarkMode;
    final last = _page == _count - 1;
    final titles = [s.onboarding1Title, s.onboarding2Title, s.onboarding3Title];
    final texts = [s.onboarding1Text, s.onboarding2Text, s.onboarding3Text];
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 60,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 8, 0),
                child: Row(
                  children: [
                    const BrandSmall(),
                    const Spacer(),
                    TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(foregroundColor: c.textPrimary),
                      child: Text(
                        s.skip,
                        style: const TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _count,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => Column(
                  children: [
                    // Hero: gradient, illyustratsiya va to'lqin (390×410).
                    AspectRatio(
                      aspectRatio: 390 / 410,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: dark
                                ? [const Color(0xFF1E3A8A).withValues(alpha: 0.75), const Color(0xFF16244F)]
                                : const [Color(0xFFDBE8FF), Color(0xFFF3F7FF)],
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            OnboardingIllustration(index: i),
                            const OnboardingWaves(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        titles[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 28,
                          height: 34 / 28,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        texts[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 15,
                          height: 22 / 15,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _Dots(count: _count, index: _page),
            SizedBox(height: last ? 25 : 29),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _BigButton(label: last ? s.start : s.next, onPressed: _next),
            ),
            if (last)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: GestureDetector(
                  onTap: _finish,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${s.haveAccount} ', style: TextStyle(color: c.textSecondary)),
                        TextSpan(
                          text: s.signIn,
                          style: TextStyle(color: c.primary, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
            else
              const SizedBox(height: 28),
            SizedBox(height: bottomInset > 0 ? bottomInset : 16),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final int index;

  const _Dots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: i == index ? 24 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == index ? c.primary : c.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ],
    );
  }
}

/// 56px katta tugma (radius 16, ko'k soya) — "Keyingi →".
class _BigButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _BigButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.c2563EB.withValues(alpha: 0.30),
            offset: const Offset(0, 8),
            blurRadius: 20,
            spreadRadius: -6,
          ),
        ],
      ),
      child: Material(
        color: c.primary,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cFFFFFF,
                  ),
                ),
                const SizedBox(width: 10),
                AppSvgIcon(context.appSvgs.arrowRight, size: 22, color: AppColors.cFFFFFF),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
