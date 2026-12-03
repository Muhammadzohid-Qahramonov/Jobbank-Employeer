import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Ilova ochiq paytda kelgan push — iOS banneri kabi ekran tepasidan
/// tushadigan shisha karta:
///
/// * chat xabari — yuborgan odamning avatari (rasm bo'lmasa bosh harflari),
///   sarlavhada uning ismi, pastda xabar matni;
/// * boshqa turlar (yangi / tezkor buyurtma, bekor qilish, sharh, ...) —
///   tur belgisi (ro'yxatdagidek rang bilan); push'da rasm (`image`,
///   masalan mijoz avatari) bo'lsa — rasm va burchakda belgi.
///
/// Bosilsa [onTap] (tegishli sahifa ochiladi), yuqoriga surilsa yopiladi,
/// 5 soniyadan keyin o'zi yopiladi; bosib turilganda vaqt to'xtaydi.
abstract final class PushBanner {
  static const Duration _duration = Duration(seconds: 5);

  /// [context] — ilova ichidagi (mavzu va til bor) kontekst: banner ilova
  /// ustidagi qatlamda chiziladi, ranglar va matnlar shu yerdan olinadi.
  static void show(
    BuildContext context, {
    required String title,
    required String body,
    required NotificationType type,
    bool isChat = false,
    String? imageUrl,
    String? initials,
    required VoidCallback onTap,
  }) {
    final (icon, accent) = NotificationVisual.of(context, type);
    final data = _BannerData(
      title: title,
      body: body,
      time: context.s.timeAgo(DateTime.now()),
      isChat: isChat,
      imageUrl: imageUrl,
      initials: initials ?? '',
      icon: isChat ? context.appSvgs.messageCircle : icon,
      accent: isChat ? context.color.primary : accent,
      dark: context.isDarkMode,
    );
    HapticFeedback.lightImpact();
    toastification.dismissAll(delayForAnimation: false);
    toastification.showCustom(
      alignment: Alignment.topCenter,
      autoCloseDuration: _duration,
      animationDuration: const Duration(milliseconds: 380),
      animationBuilder: (context, animation, alignment, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, -0.8), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
      builder: (_, item) => _PushBannerCard(
        data: data,
        item: item,
        onTap: () {
          toastification.dismiss(item);
          onTap();
        },
      ),
    );
  }
}

class _BannerData {
  final String title;
  final String body;
  final String time;
  final bool isChat;
  final String? imageUrl;
  final String initials;
  final String icon;
  final Color accent;
  final bool dark;

  const _BannerData({
    required this.title,
    required this.body,
    required this.time,
    required this.isChat,
    required this.imageUrl,
    required this.initials,
    required this.icon,
    required this.accent,
    required this.dark,
  });

  bool get hasImage => (imageUrl ?? '').isNotEmpty;
}

class _PushBannerCard extends StatelessWidget {
  final _BannerData data;
  final ToastificationItem item;
  final VoidCallback onTap;

  const _PushBannerCard({required this.data, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = data.dark;
    // Banner ilova ustidagi qatlamda (mavzusiz) — ranglar qo'lda.
    final glass = dark ? AppColors.c171F33.withValues(alpha: 0.82) : AppColors.cFFFFFF.withValues(alpha: 0.86);
    final titleColor = dark ? AppColors.cFFFFFF : AppColors.c171F33;
    final bodyColor = dark ? AppColors.cCCD6E5 : AppColors.c6B7280;
    final top = MediaQuery.of(context).viewPadding.top + 6;

    return Padding(
      padding: EdgeInsets.fromLTRB(8, top, 8, 0),
      child: Dismissible(
        key: ValueKey(item),
        direction: DismissDirection.up,
        onDismissed: (_) => toastification.dismiss(item, showRemoveAnimation: false),
        child: Listener(
          // Bosib turilganda vaqt to'xtaydi (o'qib olish uchun).
          onPointerDown: (_) => item.pause(),
          onPointerUp: (_) => item.start(),
          onPointerCancel: (_) => item.start(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 520),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.c0A0F1C.withValues(alpha: dark ? 0.40 : 0.16),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: glass,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: (dark ? AppColors.cFFFFFF : AppColors.c000000).withValues(alpha: dark ? 0.10 : 0.06),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                      child: Row(
                        children: [
                          _Leading(data: data),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        data.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: AppTextStyles.fontFamily,
                                          fontSize: 15,
                                          height: 19 / 15,
                                          fontWeight: FontWeight.w700,
                                          color: titleColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      data.time,
                                      style: TextStyle(
                                        fontFamily: AppTextStyles.fontFamily,
                                        fontSize: 12,
                                        color: bodyColor,
                                      ),
                                    ),
                                  ],
                                ),
                                if (data.body.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    data.body,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: AppTextStyles.fontFamily,
                                      fontSize: 13.5,
                                      height: 18 / 13.5,
                                      color: bodyColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chap tomondagi 44 px belgi: avatar (chat yoki rasmli push) yoki tur
/// belgisi. Rasmli push'da (chat emas) avatar burchagida tur belgisi.
class _Leading extends StatelessWidget {
  final _BannerData data;

  const _Leading({required this.data});

  static const double _size = 44;

  @override
  Widget build(BuildContext context) {
    final accent = data.accent;
    Widget initials() => Container(
          width: _size,
          height: _size,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: accent.withValues(alpha: 0.16), shape: BoxShape.circle),
          child: data.initials.isEmpty
              ? AppSvgIcon(data.icon, size: 22, color: accent)
              : Text(
                  data.initials,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
        );

    if (!data.isChat && !data.hasImage) {
      // Rasmsiz bildirishnoma — ro'yxatdagidek rangli kvadrat belgi.
      return Container(
        width: _size,
        height: _size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: AppSvgIcon(data.icon, size: 22, color: accent),
      );
    }

    final avatar = data.hasImage
        ? ClipOval(
            child: CachedNetworkImage(
              imageUrl: data.imageUrl!,
              width: _size,
              height: _size,
              fit: BoxFit.cover,
              memCacheWidth: 132,
              placeholder: (_, _) => initials(),
              errorWidget: (_, _, _) => initials(),
            ),
          )
        : initials();

    return SizedBox(
      width: _size + 4,
      height: _size + 4,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, top: 0, child: avatar),
          // Kimdan / nima haqida: kichik tur belgisi.
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: data.dark ? AppColors.c171F33 : AppColors.cFFFFFF,
                  width: 2,
                ),
              ),
              child: AppSvgIcon(data.icon, size: 10, color: AppColors.cFFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}
