import '../../../../src.dart';

/// Huquqiy matn turi.
enum LegalKind { terms, privacy }

/// "Foydalanish shartlari" (dizayn E8.5) va "Maxfiylik siyosati" (E8.6).
///
/// Matn `GET /public/pages/{provider-terms|privacy}` dan olinadi; server
/// matni bo'lmasa (404) — ilovadagi statik matn.
class LegalPage extends StatefulWidget {
  final LegalKind kind;

  const LegalPage({super.key, required this.kind});

  @override
  State<LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends State<LegalPage> {
  late final Future<AppPage?> _remote =
      sl<AppConfigService>().page(widget.kind == LegalKind.terms ? 'provider-terms' : 'privacy');

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppPage?>(
      future: _remote,
      builder: (context, snapshot) => _build(context, snapshot.data),
    );
  }

  Widget _build(BuildContext context, AppPage? remote) {
    final s = context.s;
    final c = context.color;
    final terms = widget.kind == LegalKind.terms;
    final title = terms ? s.termsOfUse : s.privacyPolicy;
    final sections = remote?.sections ?? (terms ? s.termsSections : s.privacySections);
    final updatedAt = remote?.updatedAt;
    final updated = updatedAt == null ? s.legalUpdatedDate : s.dateNumeric(updatedAt);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(title)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.primaryLight, borderRadius: BorderRadius.circular(16)),
                child: AppSvgIcon(
                  terms ? context.appSvgs.fileText : context.appSvgs.shieldCheck,
                  size: 24,
                  color: c.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 18,
                        height: 22 / 18,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.lastUpdated(updated),
                      style: context.appTextTheme.bodySmall.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, section) in sections.indexed) ...[
                  if (i > 0) Divider(height: 1, thickness: 1, color: c.border),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.$1,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 15,
                            height: 18 / 15,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          section.$2,
                          style: TextStyle(
                            fontFamily: AppTextStyles.fontFamily,
                            fontSize: 13,
                            height: 18.9 / 13,
                            fontWeight: FontWeight.w500,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
