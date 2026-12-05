import 'dart:io';

import '../../src.dart';

/// To'liq ekranli rasm ko'rish: chapga-o'ngga surish, ikki barmoq bilan
/// kattalashtirish, pastga surib yopish (Telegram kabi).
class ImageViewer extends StatefulWidget {
  final List<String> urls;
  final int initialIndex;

  const ImageViewer({super.key, required this.urls, this.initialIndex = 0});

  static Future<void> show(BuildContext context, List<String> urls, {int index = 0}) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (_, __, ___) => ImageViewer(urls: urls, initialIndex: index),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer> {
  late final PageController _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  double _drag = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = (1 - (_drag.abs() / 400)).clamp(0.3, 1.0).toDouble();
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: fade),
      body: Stack(
        children: [
          GestureDetector(
            onVerticalDragUpdate: (d) => setState(() => _drag += d.delta.dy),
            onVerticalDragEnd: (d) {
              if (_drag.abs() > 120 || d.velocity.pixelsPerSecond.dy.abs() > 800) {
                Navigator.of(context).pop();
              } else {
                setState(() => _drag = 0);
              }
            },
            child: Transform.translate(
              offset: Offset(0, _drag),
              child: PageView.builder(
                controller: _pages,
                itemCount: widget.urls.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    // URL yoki qurilmadagi fayl (chatda yuborilayotgan rasm).
                    child: widget.urls[i].startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: widget.urls[i],
                            fit: BoxFit.contain,
                            placeholder: (_, __) => const CircularProgressIndicator(color: AppColors.cFFFFFF),
                            errorWidget: (_, __, ___) =>
                                AppSvgIcon(context.appSvgs.image, size: 48, color: AppColors.cFFFFFF),
                          )
                        : Image.file(
                            File(widget.urls[i]),
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                AppSvgIcon(context.appSvgs.image, size: 48, color: AppColors.cFFFFFF),
                          ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: AppSvgIcon(context.appSvgs.close, color: AppColors.cFFFFFF),
                  ),
                  const Spacer(),
                  if (widget.urls.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        '${_index + 1} / ${widget.urls.length}',
                        style: const TextStyle(
                          fontFamily: AppTextStyles.fontFamily,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cFFFFFF,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
