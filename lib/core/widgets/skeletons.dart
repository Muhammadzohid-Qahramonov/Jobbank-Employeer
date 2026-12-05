import '../../src.dart';

/// Yuklanish skeletlari (dizayn E12.1–E12.6): kulrang "suyaklar" ustidan
/// yurib turuvchi yaltiroq (shimmer) nur.
class AppShimmer extends StatefulWidget {
  final Widget child;

  const AppShimmer({super.key, required this.child});

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final highlight = dark ? Colors.white.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.65);
    return AnimatedBuilder(
      animation: _controller,
      // Skelet bir marta chiziladi va keshlanadi; har kadrda faqat nur
      // (ShaderMask) qayta hisoblanadi.
      child: RepaintBoundary(child: widget.child),
      builder: (context, child) {
        final t = _controller.value * 3 - 1;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment(t - 1, -0.3),
            end: Alignment(t + 1, 0.3),
            colors: [Colors.transparent, highlight, Colors.transparent],
            stops: const [0.35, 0.5, 0.65],
          ).createShader(rect),
          child: child,
        );
      },
    );
  }
}

/// Bitta "suyak" — yumaloq burchakli kulrang to'rtburchak.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  /// `true` — och (ikkinchi darajali) rang.
  final bool light;

  /// `true` — och ko'k (ikonka qutilari, ikkilamchi tugmalar).
  final bool tinted;

  const SkeletonBox({
    super.key,
    this.width,
    this.height = 10,
    this.radius = 6,
    this.light = false,
    this.tinted = false,
  });

  const SkeletonBox.circle(double size, {super.key, this.light = false, this.tinted = false})
      : width = size,
        height = size,
        radius = 999;

  static Color colorOf(BuildContext context, {bool light = false, bool tinted = false}) {
    final dark = context.isDarkMode;
    if (tinted) return dark ? const Color(0xFF1E3563) : const Color(0xFFE8EFFE);
    if (light) return dark ? const Color(0xFF1F2A3F) : const Color(0xFFF1F4F8);
    // Dizayn (E12, 30-noyabr): yorug'da #E5E7EB.
    return dark ? const Color(0xFF253149) : AppColors.cE5E7EB;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colorOf(context, light: light, tinted: tinted),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Skelet kartasi — oq fon, 1px hoshiya.
class SkeletonCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;

  const SkeletonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 18,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.border),
      ),
      child: child,
    );
  }
}

/// Matn qatorlari: kengliklar ulushi bilan (masalan [0.7, 0.4]).
class SkeletonLines extends StatelessWidget {
  final List<double> widths;
  final double height;
  final double gap;

  const SkeletonLines(this.widths, {super.key, this.height = 9, this.gap = 8});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widths.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            SkeletonBox(width: constraints.maxWidth * widths[i], height: height),
          ],
        ],
      ),
    );
  }
}

/// Ikonka + ikki qator + o'ngda qiymat (ro'yxat qatori).
class _SkeletonRow extends StatelessWidget {
  final double icon;
  final bool circle;
  final bool trailing;

  const _SkeletonRow({this.icon = 42, this.circle = false, this.trailing = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        circle
            ? SkeletonBox.circle(icon, tinted: true)
            : SkeletonBox(width: icon, height: icon, radius: 12, tinted: true),
        const SizedBox(width: 12),
        const Expanded(child: SkeletonLines([0.85, 0.6])),
        if (trailing) ...[
          const SizedBox(width: 16),
          const SkeletonBox(width: 64, height: 10),
        ],
      ],
    );
  }
}

/// Buyurtma kartasi skeleti (E12.1 / E12.2).
class _OrderCardSkeleton extends StatelessWidget {
  final bool buttons;

  const _OrderCardSkeleton({this.buttons = false});

  @override
  Widget build(BuildContext context) {
    return SkeletonCard(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              SkeletonBox(width: 92, height: 20, radius: 10, light: true),
              Spacer(),
              SkeletonBox(width: 50, height: 8),
            ],
          ),
          const SizedBox(height: 16),
          const _SkeletonRow(),
          const SizedBox(height: 14),
          Divider(height: 1, color: context.color.border),
          const SizedBox(height: 14),
          if (buttons)
            const Row(
              children: [
                Expanded(child: SkeletonBox(height: 44, radius: 14, light: true)),
                SizedBox(width: 10),
                Expanded(child: SkeletonBox(height: 44, radius: 14)),
              ],
            )
          else ...[
            const Row(
              children: [
                SkeletonBox.circle(28, tinted: true),
                SizedBox(width: 10),
                Expanded(child: SkeletonLines([0.9, 0.7], height: 7, gap: 6)),
                SizedBox(width: 24),
                SkeletonBox.circle(36, light: true),
                SizedBox(width: 10),
                SkeletonBox.circle(36, light: true),
              ],
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                SkeletonBox.circle(14),
                SizedBox(width: 8),
                SkeletonBox(width: 170, height: 8),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Bosh sahifa skeleti (dizayn E12.1).
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottom),
        children: [
          const Row(
            children: [
              SkeletonBox.circle(48, light: true),
              SizedBox(width: 12),
              Expanded(child: SkeletonLines([0.35, 0.6], height: 9)),
              SizedBox(width: 12),
              SkeletonBox.circle(46, light: true),
            ],
          ),
          const SizedBox(height: 18),
          const SkeletonBox(height: 238, radius: 28),
          const SizedBox(height: 18),
          const Row(
            children: [
              SkeletonBox(width: 120, height: 12),
              SizedBox(width: 22),
              SkeletonBox(width: 36, height: 16, radius: 8),
              Spacer(),
              SkeletonBox(width: 52, height: 9),
            ],
          ),
          const SizedBox(height: 18),
          const _OrderCardSkeleton(buttons: true),
          const SizedBox(height: 18),
          const _OrderCardSkeleton(buttons: true),
          const SizedBox(height: 18),
          const SkeletonBox(width: 120, height: 12),
          const SizedBox(height: 18),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                const Expanded(
                  child: SkeletonCard(
                    radius: 20,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      children: [
                        SkeletonBox.circle(44, light: true),
                        SizedBox(height: 12),
                        SkeletonBox(width: 50, height: 7),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Buyurtmalar ro'yxati skeleti (dizayn E12.2).
class OrdersSkeleton extends StatelessWidget {
  const OrdersSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: const [
          SkeletonBox(height: 44, radius: 12),
          SizedBox(height: 12),
          _OrderCardSkeleton(),
          SizedBox(height: 12),
          _OrderCardSkeleton(),
          SizedBox(height: 12),
          _OrderCardSkeleton(),
        ],
      ),
    );
  }
}

/// Buyurtma tafsiloti skeleti (dizayn E12.3).
class OrderDetailSkeleton extends StatelessWidget {
  const OrderDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SkeletonCard(
            child: Column(
              children: [
                const Row(
                  children: [
                    SkeletonBox(width: 110, height: 10),
                    Spacer(),
                    SkeletonBox(width: 92, height: 22, radius: 11, light: true),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const SizedBox(width: 40),
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const Expanded(child: SkeletonBox(height: 3, light: true)),
                      SkeletonBox.circle(28, light: i > 0),
                    ],
                    const SizedBox(width: 40),
                  ],
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Expanded(child: SkeletonBox(height: 7)),
                    SizedBox(width: 10),
                    Expanded(child: SkeletonBox(height: 7)),
                    SizedBox(width: 10),
                    Expanded(child: SkeletonBox(height: 7)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SkeletonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 30, height: 7),
                SizedBox(height: 14),
                Row(
                  children: [
                    SkeletonBox.circle(44, tinted: true),
                    SizedBox(width: 10),
                    Expanded(child: SkeletonLines([0.95, 0.95], gap: 10)),
                    SizedBox(width: 26),
                    SkeletonBox.circle(42, light: true),
                    SizedBox(width: 10),
                    SkeletonBox.circle(42, light: true),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SkeletonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SkeletonBox(width: 36, height: 7),
                const SizedBox(height: 14),
                SkeletonBox(height: 130, radius: 8, light: true),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    SkeletonBox.circle(18),
                    SizedBox(width: 10),
                    Expanded(child: SkeletonLines([0.95, 0.55])),
                  ],
                ),
                const SizedBox(height: 16),
                const SkeletonBox(height: 44, radius: 12),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SkeletonCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SkeletonBox(width: 40, height: 7),
                const SizedBox(height: 14),
                const _SkeletonRow(trailing: true),
                const SizedBox(height: 14),
                SkeletonCard(
                  color: SkeletonBox.colorOf(context, light: true),
                  radius: 12,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SkeletonBox.circle(14),
                          SizedBox(width: 8),
                          SkeletonBox(width: 60, height: 7),
                        ],
                      ),
                      SizedBox(height: 14),
                      SkeletonLines([0.95, 0.6], height: 7),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Daromad sahifasi skeleti (dizayn E12.4).
class EarningsSkeleton extends StatelessWidget {
  /// `false` — davr tablari sahifaning o'zida chiziladi.
  final bool showTabs;

  const EarningsSkeleton({super.key, this.showTabs = true});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    const bars = [0.35, 0.62, 0.45, 0.82, 0.58, 0.52, 0.32];
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: showTabs ? EdgeInsets.fromLTRB(16, 12, 16, 24 + bottom) : EdgeInsets.zero,
        children: [
          if (showTabs) ...[
            const SkeletonBox(height: 44, radius: 12, light: true),
            const SizedBox(height: 14),
          ],
          const SkeletonBox(height: 128, radius: 20, light: true),
          const SizedBox(height: 14),
          SkeletonCard(
            child: Column(
              children: [
                const Row(
                  children: [
                    SkeletonBox(width: 110, height: 8),
                    Spacer(),
                    SkeletonBox(width: 52, height: 7),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 140,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < bars.length; i++) ...[
                        if (i > 0) const SizedBox(width: 22),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SkeletonBox(height: 120 * bars[i], radius: 8, light: i != 3),
                              const SizedBox(height: 10),
                              const SkeletonBox(width: 14, height: 6),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: SkeletonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 32, height: 32, radius: 10, light: true),
                      SizedBox(height: 14),
                      SkeletonLines([0.85, 0.85]),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: SkeletonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 32, height: 32, radius: 10, light: true),
                      SizedBox(height: 14),
                      SkeletonLines([0.85, 0.85]),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SkeletonCard(
            color: SkeletonBox.colorOf(context, tinted: true).withValues(alpha: 0.6),
            child: const Row(
              children: [
                SkeletonBox.circle(40, light: true),
                SizedBox(width: 12),
                Expanded(child: SkeletonLines([0.95, 0.85], height: 8)),
                SizedBox(width: 20),
                SkeletonBox.circle(16),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              SkeletonBox(width: 148, height: 10),
              Spacer(),
              SkeletonBox(width: 52, height: 8),
            ],
          ),
          const SizedBox(height: 14),
          const SkeletonCard(
            child: Column(
              children: [
                _SkeletonRow(icon: 40),
                SizedBox(height: 22),
                _SkeletonRow(icon: 40),
                SizedBox(height: 22),
                _SkeletonRow(icon: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reyting va sharhlar skeleti (dizayn E12.5).
class ReviewsSkeleton extends StatelessWidget {
  const ReviewsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget review(bool reply) => SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const SkeletonBox.circle(40, tinted: true),
                  const SizedBox(width: 10),
                  const Expanded(child: SkeletonLines([0.85, 0.65])),
                  const SizedBox(width: 24),
                  for (var i = 0; i < 5; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    const SkeletonBox.circle(13),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              const SkeletonLines([0.9, 0.55]),
              const SizedBox(height: 14),
              if (reply)
                SkeletonCard(
                  radius: 12,
                  color: SkeletonBox.colorOf(context, light: true),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SkeletonBox.circle(14),
                          SizedBox(width: 8),
                          SkeletonBox(width: 80, height: 7),
                        ],
                      ),
                      SizedBox(height: 12),
                      SkeletonLines([0.95, 0.65], height: 7),
                    ],
                  ),
                )
              else
                const Row(
                  children: [
                    SkeletonBox.circle(16),
                    SizedBox(width: 8),
                    SkeletonBox(width: 76, height: 7),
                  ],
                ),
            ],
          ),
        );
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SkeletonCard(
            child: Row(
              children: [
                const SizedBox(width: 12),
                Column(
                  children: [
                    const SkeletonBox(width: 60, height: 22, radius: 4),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (var i = 0; i < 5; i++) ...[
                          if (i > 0) const SizedBox(width: 3),
                          const SkeletonBox.circle(15),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    const SkeletonBox(width: 60, height: 6),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    children: [
                      for (var i = 0; i < 5; i++) ...[
                        if (i > 0) const SizedBox(height: 9),
                        const Row(
                          children: [
                            SkeletonBox(width: 20, height: 6),
                            SizedBox(width: 6),
                            Expanded(child: SkeletonBox(height: 5, light: true)),
                            SizedBox(width: 6),
                            SkeletonBox(width: 14, height: 6),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SkeletonBox(width: 160, height: 10),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SkeletonBox(width: 120, height: 32, radius: 16, tinted: true),
              SkeletonBox(width: 120, height: 32, radius: 16, tinted: true),
              SkeletonBox(width: 156, height: 32, radius: 16, tinted: true),
              SkeletonBox(width: 142, height: 32, radius: 16, tinted: true),
              SkeletonBox(width: 146, height: 32, radius: 16, tinted: true),
            ],
          ),
          const SizedBox(height: 14),
          review(false),
          const SizedBox(height: 14),
          review(true),
        ],
      ),
    );
  }
}

/// Bildirishnomalar skeleti (dizayn E12.6).
class NotificationsSkeleton extends StatelessWidget {
  const NotificationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final unreadColor = context.color.primary.withValues(alpha: context.isDarkMode ? 0.10 : 0.05);
    Widget tile({bool unread = false, int lines = 2}) => SkeletonCard(
          radius: 16,
          color: unread ? unreadColor : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox.circle(42, light: true),
              const SizedBox(width: 12),
              Expanded(
                child: SkeletonLines([0.85, 0.85, if (lines > 2) 0.55, 0.85], gap: 10),
              ),
              const SizedBox(width: 16),
              if (unread) const SkeletonBox.circle(8) else const SizedBox(width: 8),
            ],
          ),
        );
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          const SkeletonBox(width: 42, height: 8),
          const SizedBox(height: 14),
          tile(unread: true),
          const SizedBox(height: 10),
          tile(unread: true, lines: 3),
          const SizedBox(height: 10),
          tile(),
          const SizedBox(height: 18),
          const SkeletonBox(width: 38, height: 8),
          const SizedBox(height: 14),
          tile(lines: 3),
          const SizedBox(height: 10),
          tile(),
          const SizedBox(height: 10),
          tile(lines: 3),
        ],
      ),
    );
  }
}
