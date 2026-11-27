import '../../../../src.dart';

/// Huquqiy matn turi.
enum LegalKind { terms, privacy }

/// "Foydalanish shartlari" (dizayn E8.5) va "Maxfiylik siyosati" (E8.6).
class LegalPage extends StatelessWidget {
  final LegalKind kind;

  const LegalPage({super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final terms = kind == LegalKind.terms;
    final title = terms ? s.termsOfUse : s.privacyPolicy;
    // API: matnlar serverdan (CMS) olinadi — hozircha statik.
    final sections = terms ? s.termsSections : s.privacySections;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                      s.lastUpdated(s.legalUpdatedDate),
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
