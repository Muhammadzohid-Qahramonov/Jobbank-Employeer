import '../../src.dart';

/// Kategoriya rasmi (dizayn: `CategoryIcon/*` — 256×256 rasm, och ko'k fon
/// bilan). Radius o'lchamga qarab (≈ 23%) yoki qo'lda beriladi.
class CategoryImage extends StatelessWidget {
  final ServiceKind kind;
  final double size;
  final double? radius;

  const CategoryImage({super.key, required this.kind, this.size = 52, this.radius});

  static String of(BuildContext context, ServiceKind kind) {
    final p = context.appPngs;
    return switch (kind) {
      ServiceKind.plumbing => p.catPlumbing,
      ServiceKind.electrical => p.catElectrical,
      ServiceKind.appliances => p.catAppliances,
      ServiceKind.cleaning => p.catCleaning,
      ServiceKind.repair => p.catRepair,
      ServiceKind.disinfection => p.catDisinfection,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? size * 0.23),
      child: Image.asset(of(context, kind), width: size, height: size, fit: BoxFit.cover),
    );
  }
}

/// Kategoriya rasmi rangli qutida (dizayn: `ServiceIcon` — 52×52, r16,
/// yo'nalish rangida 10% fon, ichida 40×40 rasm).
class CategoryIconBox extends StatelessWidget {
  final ServiceKind kind;
  final double size;

  const CategoryIconBox({super.key, required this.kind, this.size = 52});

  static Color tintOf(BuildContext context, ServiceKind kind) => switch (kind) {
        ServiceKind.plumbing => context.color.primary,
        ServiceKind.electrical => AppColors.cF59E0B,
        ServiceKind.appliances => AppColors.c8B5CF6,
        ServiceKind.cleaning => AppColors.c16A34A,
        ServiceKind.repair => AppColors.cFB923C,
        ServiceKind.disinfection => AppColors.c0EA5E9,
      };

  @override
  Widget build(BuildContext context) {
    final tint = tintOf(context, kind);
    final inner = size * 40 / 52;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: context.isDarkMode ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(size * 16 / 52),
      ),
      child: CategoryImage(kind: kind, size: inner, radius: inner * 0.23),
    );
  }
}
