import 'dart:async';

import '../../../../src.dart';

/// Splash (dizayn E0.1–E0.4): brend, "Ma'lumotlar yuklanmoqda…",
/// internet yo'q holati va majburiy yangilanish oynasi.
///
/// Tekshiruvlardan so'ng birinchi marta — tanishtiruvga, keyin — kirishga o'tadi.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

enum _SplashStage { brand, loading, offline }

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  _SplashStage _stage = _SplashStage.brand;
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _stage = _SplashStage.loading);
    _progress
      ..reset()
      ..forward();
    final online = await _hasInternet();
    await _progress.forward().orCancel.catchError((_) {});
    if (!mounted) return;
    if (!online) {
      setState(() => _stage = _SplashStage.offline);
      return;
    }
    // `GET /public/app-config` → `provider_app.{android|ios}.min_version`.
    final config = await sl<AppConfigService>().load();
    if (!mounted) return;
    if (AppConstants.forceUpdate || config.forceUpdate) {
      await ForceUpdateSheet.show(
        context,
        version: config.forceUpdate ? config.latestVersion : AppConstants.latestVersion,
        storeUrl: config.storeUrl ?? AppConstants.storeUrl,
      );
      return;
    }
    final seen = sl<SharedPreferencesService>().getBool(key: AppConstants.onboardingSeenKey) ?? false;
    // Saqlangan token bo'lsa — to'g'ridan-to'g'ri bosh sahifa.
    final signedIn = await sl<AuthRepository>().hasSession();
    if (!mounted) return;
    context.go(signedIn ? AppRoutes.home : (seen ? AppRoutes.login : AppRoutes.onboarding));
  }

  static Future<bool> _hasInternet() async {
    try {
      final result = await InternetAddress.lookup('jobbank.uz').timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final dark = context.isDarkMode;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? const [AppColors.c15305F, Color(0xFF0C1530), AppColors.c0A0F1C]
                : const [AppColors.cC9DCFA, AppColors.cE8F0FD, AppColors.cF5F8FE],
            stops: const [0, 0.45, 1],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: -120,
              top: -90,
              child: _Deco(size: 320, color: c.primary.withValues(alpha: dark ? 0.10 : 0.06)),
            ),
            Positioned(
              right: -140,
              bottom: -16,
              child: _Deco(size: 300, color: c.primary.withValues(alpha: dark ? 0.10 : 0.05)),
            ),
            const Align(alignment: Alignment(0, -0.12), child: BrandWordmark()),
            Positioned(
              left: 16,
              right: 16,
              bottom: bottomInset + 34,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: switch (_stage) {
                      _SplashStage.brand => const _LoaderDots(key: ValueKey('dots')),
                      _SplashStage.loading => _ProgressLoader(
                          key: const ValueKey('progress'),
                          animation: _progress,
                          label: s.loadingData,
                        ),
                      _SplashStage.offline => _OfflineCard(
                          key: const ValueKey('offline'),
                          onRetry: () {
                            setState(() => _stage = _SplashStage.loading);
                            _run();
                          },
                        ),
                    },
                  ),
                  if (_stage != _SplashStage.offline) ...[
                    const SizedBox(height: 72),
                    Text(
                      s.versionLabel(AppConstants.appVersion),
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.hint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Deco extends StatelessWidget {
  final double size;
  final Color color;

  const _Deco({required this.size, required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// Uchta nuqta (100% / 55% / 25%) — navbatma-navbat yonib turadi.
class _LoaderDots extends StatefulWidget {
  const _LoaderDots({super.key});

  @override
  State<_LoaderDots> createState() => _LoaderDotsState();
}

class _LoaderDotsState extends State<_LoaderDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.color.primary;
    const levels = [1.0, 0.55, 0.25];
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final shift = (_c.value * 3).floor();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: levels[(i - shift) % 3]),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// 160px chiziqli yuklanish va ostida yozuv (dizayn E0.2).
class _ProgressLoader extends StatelessWidget {
  final Animation<double> animation;
  final String label;

  const _ProgressLoader({super.key, required this.animation, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 160,
          height: 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: AnimatedBuilder(
              animation: animation,
              builder: (_, __) => LinearProgressIndicator(
                value: 0.15 + animation.value * 0.85,
                backgroundColor: c.primary.withValues(alpha: 0.15),
                color: c.primary,
                minHeight: 4,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// "Internet aloqasi yo'q" kartasi (dizayn E0.3).
class _OfflineCard extends StatelessWidget {
  final VoidCallback onRetry;

  const _OfflineCard({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F1733).withValues(alpha: 0.12),
            offset: const Offset(0, 8),
            blurRadius: 28,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.danger.withValues(alpha: 0.10), shape: BoxShape.circle),
            child: AppSvgIcon(context.appSvgs.wifiOff, size: 26, color: c.danger),
          ),
          const SizedBox(height: 12),
          Text(
            s.noInternetTitle,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            s.checkConnectionRetry,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: AppTextStyles.fontFamily, fontSize: 13, color: c.textSecondary),
          ),
          const SizedBox(height: 12),
          AppButton(label: s.retry, icon: context.appSvgs.refresh, onPressed: onRetry),
        ],
      ),
    );
  }
}
