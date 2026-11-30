import '../../src.dart';

/// Ism bosh harflari yozilgan doira ("AK", "DR").
class InitialsAvatar extends StatelessWidget {
  final String name;
  final double size;

  /// `true` — 2px ko'k hoshiya (profil, bosh sahifa).
  final bool bordered;

  /// Pastki o'ng burchakdagi yashil "onlayn" nuqtasi.
  final bool online;

  /// Profil rasmi — bo'lmasa yoki yuklanmasa bosh harflar ko'rsatiladi.
  final String? imageUrl;

  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.bordered = false,
    this.online = false,
    this.imageUrl,
  });

  /// "Dilnoza Rahimova" → "DR", "Sardor N." → "SN".
  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.primaryLight,
        shape: BoxShape.circle,
        border: bordered ? Border.all(color: c.primary, width: 2) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: AvatarImage(
        url: imageUrl,
        fallback: Text(
          initialsOf(name),
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: size * 0.38,
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: c.primary,
          ),
        ),
      ),
    );
    if (!online) return avatar;
    final dot = size * 0.17;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: size * 0.03,
            bottom: size * 0.03,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: c.success,
                shape: BoxShape.circle,
                border: Border.all(color: c.surface, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ko'k gradientli doira ichida oq bosh harflar (dizayn: `Avatar`, 60A5FA → 1D4ED8).
class GradientAvatar extends StatelessWidget {
  final String name;
  final double size;

  /// Profil rasmi — bo'lmasa yoki yuklanmasa bosh harflar ko'rsatiladi.
  final String? imageUrl;

  const GradientAvatar({super.key, required this.name, this.size = 40, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.c60A5FA, AppColors.c1D4ED8],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: AvatarImage(
        url: imageUrl,
        fallback: Text(
          InitialsAvatar.initialsOf(name),
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: size * 0.35,
            fontWeight: FontWeight.w700,
            color: AppColors.cFFFFFF,
          ),
        ),
      ),
    );
  }
}

/// Doira ichidagi rasm: tarmoq (`https://…`) yoki lokal fayl (`file://…`);
/// bo'lmasa yoki xato bo'lsa — [fallback].
class AvatarImage extends StatelessWidget {
  final String? url;
  final Widget fallback;

  const AvatarImage({super.key, required this.url, required this.fallback});

  @override
  Widget build(BuildContext context) {
    final value = url;
    if (value == null || value.isEmpty) return fallback;
    if (value.startsWith('file:')) {
      return Image.file(
        File(Uri.parse(value).toFilePath()),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    return CachedNetworkImage(
      imageUrl: value,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}
