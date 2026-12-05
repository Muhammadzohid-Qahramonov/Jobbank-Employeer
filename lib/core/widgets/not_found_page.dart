import '../../src.dart';

/// 404 sahifasi (dizayn 9.3).
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Scaffold(
      // Ilovaning boshqa sahifalari kabi shisha panel va "orqaga" doirasi.
      appBar: UstaAppBar(title: Text(s.notFound)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 12, 32, 16),
          child: Column(
            children: [
              Text(
                '404',
                style: TextStyle(
                  fontSize: 96,
                  height: 115 / 96,
                  fontWeight: FontWeight.w700,
                  color: c.primary.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: AppSvgIcon(context.appSvgs.search, size: 42, color: c.primary),
              ),
              const SizedBox(height: 16),
              Text(
                s.pageNotFound,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  height: 29 / 22,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.pageNotFoundText,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 20 / 14, color: c.textSecondary),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: s.backToHome,
                expand: false,
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
