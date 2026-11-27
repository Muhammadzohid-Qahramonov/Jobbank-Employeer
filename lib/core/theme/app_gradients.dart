import '../../src.dart';

/// Brend gradientlari (dizayn: "Onlayn" kartasi, ish taymeri, daromad kartasi).
abstract class AppGradients {
  /// Ko'k gradient: yorug'da 2563EB → 3B82F6, tungida 1D4ED8 → 3B82F6.
  static LinearGradient brand(BuildContext context) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: context.isDarkMode
            ? const [AppColors.c1D4ED8, AppColors.c3B82F6]
            : const [AppColors.c2563EB, AppColors.c3B82F6],
      );

  /// Gradientli kartaning ko'k soyasi.
  static List<BoxShadow> brandShadow() => [
        BoxShadow(
          color: AppColors.c2563EB.withValues(alpha: 0.28),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];
}
