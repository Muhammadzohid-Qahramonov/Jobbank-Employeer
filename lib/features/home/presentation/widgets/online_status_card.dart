import '../../../../src.dart';

/// Holat kartasi (dizayn E2.1 `StatusCard/Online`, E2.2 `StatusCard/Offline`).
///
/// Onlayn — ko'k gradient, "● Onlayn", kalit, sarlavha va ichida 3 ta
/// ko'rsatkich (daromad · buyurtmalar · reyting).
/// Oflayn — kulrang gradient, "● Oflayn", kalit va oq "Onlayn bo'lish" tugmasi.
class HomeStatusCard extends StatelessWidget {
  final bool online;
  final DashboardEntity dashboard;
  final ValueChanged<bool> onChanged;

  const HomeStatusCard({
    super.key,
    required this.online,
    required this.dashboard,
    required this.onChanged,
  });

  static const _white = AppColors.cFFFFFF;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final colors = online
        ? const [AppColors.c3B82F6, AppColors.c1D4ED8]
        : const [AppColors.c64748B, AppColors.c334155];
    final shadow = online
        ? const Color(0xFF1C4DD9).withValues(alpha: 0.28)
        : const Color(0xFF1A1F2E).withValues(alpha: 0.25);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: const Alignment(-0.9, -0.8),
          end: const Alignment(0.7, 0.5),
          colors: colors,
        ),
        boxShadow: [BoxShadow(color: shadow, blurRadius: 24, offset: const Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -88,
              top: -80,
              child: _Deco(size: 200, alpha: 0.10),
            ),
            Positioned(
              left: -50,
              bottom: -80,
              child: _Deco(size: 140, alpha: 0.07),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _StatusPill(
                        label: online ? s.online : s.offline,
                        dot: online ? AppColors.c4ADE80 : AppColors.cCBD5E1,
                      ),
                      const Spacer(),
                      _CardSwitch(value: online, onChanged: onChanged),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    online ? s.openForOrders : s.offlineNow,
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 21,
                      height: 26 / 21,
                      fontWeight: FontWeight.w700,
                      color: _white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    online ? s.openForOrdersHint : s.offlineNowHint,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 13,
                      height: 18 / 13,
                      fontWeight: FontWeight.w500,
                      color: _white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (online)
                    _StatsBox(dashboard: dashboard)
                  else
                    _GoOnlineButton(onTap: () => onChanged(true)),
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
  final double alpha;

  const _Deco({required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.cFFFFFF.withValues(alpha: alpha),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color dot;

  const _StatusPill({required this.label, required this.dot});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 12,
              height: 15 / 12,
              fontWeight: FontWeight.w600,
              color: AppColors.cFFFFFF,
            ),
          ),
        ],
      ),
    );
  }
}

/// 54×32 kalit: onlayn — oq trek va yashil tugmacha, oflayn — 25% oq trek.
class _CardSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _CardSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 54,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? AppColors.cFFFFFF : AppColors.cFFFFFF.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: value ? AppColors.c22C55E : AppColors.cFFFFFF,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Karta ichidagi ko'rsatkichlar bloki (dizayn E2.1 `Stats`).
class _StatsBox extends StatelessWidget {
  final DashboardEntity dashboard;

  const _StatsBox({required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    Widget divider() => Container(
          width: 1,
          height: 40,
          color: AppColors.cFFFFFF.withValues(alpha: 0.25),
        );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _Stat(
            icon: context.appSvgs.wallet,
            value: formatNumber(dashboard.todayEarnings),
            label: s.earningsShort,
          ),
          divider(),
          _Stat(
            icon: context.appSvgs.clipboardCheck,
            value: s.countPieces(dashboard.todayJobs),
            label: s.orders,
          ),
          divider(),
          _Stat(
            icon: context.appSvgs.starLine,
            // Dashboard `rating` 0 kelsa — profil (sharhlar statistikasi) reytingi.
            value: (dashboard.rating > 0
                    ? dashboard.rating
                    : context.select<ProfileBloc, double>((b) => b.state.profile.rating))
                .toStringAsFixed(1),
            label: s.rating,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String icon;
  final String value;
  final String label;

  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          AppSvgIcon(icon, size: 18, color: AppColors.cFFFFFF),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 17,
                height: 21 / 17,
                fontWeight: FontWeight.w700,
                color: AppColors.cFFFFFF,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 11,
              height: 13 / 11,
              fontWeight: FontWeight.w500,
              color: AppColors.cFFFFFF.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoOnlineButton extends StatelessWidget {
  final VoidCallback onTap;

  const _GoOnlineButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cFFFFFF,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 46,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppSvgIcon(context.appSvgs.zap, size: 18, color: AppColors.c1D4ED8),
              const SizedBox(width: 8),
              Text(
                context.s.goOnline,
                style: const TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.c1D4ED8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
