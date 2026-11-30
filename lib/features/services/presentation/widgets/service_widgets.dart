import '../../../../src.dart';

/// Xizmat rasmlari: serverdagi rasm (`image`), yangi tanlangan fayl yoki
/// (statik rejimda) namunaviy ish rasmlari.
abstract class ServicePhotos {
  static String of(BuildContext context, int index) {
    final p = context.appPngs;
    final samples = [p.workSample1, p.workSample2, p.workSample3];
    return samples[index % samples.length];
  }

  /// [index]-rasm: avval server rasmlari, so'ng yangi tanlangan fayllar;
  /// rasm bo'lmasa (statik rejim) — namunaviy rasm.
  static ImageProvider provider(BuildContext context, MasterServiceEntity? service, int index) {
    final images = service?.images ?? const <ServiceImageEntity>[];
    final local = service?.localImages ?? const <String>[];
    if (index < images.length) return CachedNetworkImageProvider(images[index].url);
    if (index - images.length < local.length) return FileImage(File(local[index - images.length]));
    return AssetImage(of(context, index));
  }

  /// Rasm vidjeti (yuklanmasa — namunaviy rasm).
  static Widget image(
    BuildContext context,
    MasterServiceEntity? service,
    int index, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    // Rasm ko'rsatiladigan o'lchamda dekodlanadi (to'liq o'lchamdagi rasm
    // xotira va skrol tezligiga ta'sir qiladi).
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final w = width != null && width.isFinite ? width : MediaQuery.sizeOf(context).width;
    return Image(
      image: ResizeImage.resizeIfNeeded((w * dpr).round(), null, provider(context, service, index)),
      gaplessPlayback: true,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, _, _) => Image.asset(of(context, index), width: width, height: height, fit: fit),
    );
  }
}

/// "Kategoriya" maydoni (dizayn E4.2): tanlanmagan — kulrang fonda
/// "⊞ Kategoriyani tanlang ⌄", tanlangan — 3D ikonka va nomi.
class CategoryPickerField extends StatelessWidget {
  final ServiceKind? value;
  final bool focused;
  final VoidCallback onTap;

  const CategoryPickerField({super.key, required this.value, required this.onTap, this.focused = false});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final kind = value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: s.category),
        const SizedBox(height: 8),
        Material(
          color: c.surfaceSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: focused ? c.primary : c.border, width: focused ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    if (kind == null)
                      AppSvgIcon(context.appSvgs.layoutGrid, size: 20, color: c.hint)
                    else
                      ServiceIconBox(kind: kind, size: 30, radius: 12),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        kind == null ? s.chooseCategory : kind.categoryOf(context.lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextField.inputStyle(context).copyWith(
                          fontWeight: kind == null ? FontWeight.w500 : FontWeight.w600,
                          color: kind == null ? c.hint : c.textPrimary,
                        ),
                      ),
                    ),
                    AppSvgIcon(context.appSvgs.chevronDownLine, size: 20, color: c.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Kategoriyani tanlang" oynasi (dizayn E4.3): 3 ustunli to'r va "Tanlash".
class CategoryPickerSheet extends StatefulWidget {
  final ServiceKind? initial;

  const CategoryPickerSheet({super.key, this.initial});

  static Future<ServiceKind?> show(BuildContext context, {ServiceKind? initial}) {
    return showAppSheet<ServiceKind>(
      context,
      builder: (_) => CategoryPickerSheet(initial: initial),
    );
  }

  @override
  State<CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<CategoryPickerSheet> {
  late ServiceKind? _selected = widget.initial ?? ServiceKind.plumbing;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return AppSheetBody(
      gap: 16,
      header: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.chooseCategory,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 18,
                    height: 22 / 18,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.chooseCategoryHint,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    height: 16 / 13,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: SheetCloseButton(onTap: () => Navigator.of(context).pop()),
          ),
        ],
      ),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - 20) / 3;
            return Wrap(
              spacing: 10,
              runSpacing: 16,
              children: [
                for (final kind in ServiceKind.values)
                  SizedBox(
                    width: width,
                    child: _CategoryTile(
                      kind: kind,
                      selected: _selected == kind,
                      onTap: () => setState(() => _selected = kind),
                    ),
                  ),
              ],
            );
          },
        ),
        AppButton(
          label: s.choose,
          icon: context.appSvgs.check,
          height: 48,
          radius: 16,
          expand: true,
          onPressed: _selected == null ? null : () => Navigator.of(context).pop(_selected),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final ServiceKind kind;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({required this.kind, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: 106),
        padding: const EdgeInsets.fromLTRB(6, 14, 6, 14),
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: 0.07) : c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? c.primary : c.border, width: selected ? 2 : 1.5),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(child: CategoryImage(kind: kind, size: 52, radius: 11.9)),
                const SizedBox(height: 8),
                Text(
                  kind.categoryOf(context.lang),
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12,
                    height: 15 / 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? c.primary : c.textPrimary,
                  ),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: -6,
                right: 2,
                child: Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                  child: AppSvgIcon(context.appSvgs.checkLine, size: 12, color: AppColors.cFFFFFF),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Oynadagi 32px yumaloq "✕" tugmasi.
class SheetCloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const SheetCloseButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Material(
      color: c.surfaceSecondary,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 32,
          child: Center(child: AppSvgIcon(context.appSvgs.xMark, size: 16, color: c.textSecondary)),
        ),
      ),
    );
  }
}

/// Formadagi rasm (78×78, r14) — o'ng yuqorida "✕" tugmasi.
class ServicePhotoTile extends StatelessWidget {
  final ImageProvider image;
  final VoidCallback? onRemove;

  /// Yuklanish foizi (0..1). Berilsa — qoraytirilgan va aylana progress.
  final double? progress;

  const ServicePhotoTile({super.key, required this.image, this.onRemove, this.progress});

  static const double size = 78;

  @override
  Widget build(BuildContext context) {
    final value = progress;
    return SizedBox(
      width: size + 6,
      height: size + 6,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  Image(image: image, width: size, height: size, fit: BoxFit.cover),
                  if (value != null)
                    Container(
                      width: size,
                      height: size,
                      color: AppColors.c0B1220.withValues(alpha: 0.55),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox.square(
                            dimension: 34,
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 3,
                              color: AppColors.cFFFFFF,
                              backgroundColor: AppColors.cFFFFFF.withValues(alpha: 0.25),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${(value * 100).round()}%',
                            style: const TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cFFFFFF,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (value == null && onRemove != null)
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.c0B1220.withValues(alpha: 0.7),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cFFFFFF, width: 1.5),
                  ),
                  child: AppSvgIcon(context.appSvgs.xMark, size: 12, color: AppColors.cFFFFFF),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Rasmlar galereyasi: sanagich ("🖼 1/3") va nuqtalar (dizayn E4.4 / E4.6 `Gallery`).
class ServiceGallery extends StatefulWidget {
  final int count;
  final double height;
  final int initialIndex;

  /// Rasm manbasi (server rasmi / tanlangan fayl).
  final MasterServiceEntity? service;

  const ServiceGallery({
    super.key,
    required this.count,
    required this.height,
    this.initialIndex = 0,
    this.service,
  });

  @override
  State<ServiceGallery> createState() => _ServiceGalleryState();
}

class _ServiceGalleryState extends State<ServiceGallery> {
  late int _index = widget.initialIndex;
  late final _controller = PageController(initialPage: widget.initialIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.count < 1 ? 1 : widget.count;
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: count,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => ServicePhotos.image(
              context,
              widget.service,
              i,
              width: double.infinity,
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.c0B1220.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppSvgIcon(context.appSvgs.imageLine, size: 12, color: AppColors.cFFFFFF),
                  const SizedBox(width: 4),
                  Text(
                    '${_index + 1}/$count',
                    style: const TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cFFFFFF,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (count > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < count; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: i == _index ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.cFFFFFF.withValues(alpha: i == _index ? 1 : 0.6),
                        borderRadius: BorderRadius.circular(3),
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

/// Kategoriya yorlig'i ("Santexnika", och ko'k).
class CategoryTag extends StatelessWidget {
  final ServiceKind kind;

  const CategoryTag({super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: c.primaryLight, borderRadius: BorderRadius.circular(999)),
        child: Text(
          kind.categoryOf(context.lang),
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 11,
            height: 13 / 11,
            fontWeight: FontWeight.w600,
            color: c.primary,
          ),
        ),
      ),
    );
  }
}

/// "150 000 so'm / dona" (22/700 ko'k + 13/500 kulrang).
class ServicePriceLine extends StatelessWidget {
  final MasterServiceEntity service;

  const ServicePriceLine({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          s.money(service.price),
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 22,
            height: 27 / 22,
            fontWeight: FontWeight.w700,
            color: c.primary,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '/ ${s.priceUnit(service.unit)}',
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Sahifa pastidagi ikki tugmali panel (dizayn `BottomBar`, tugmalar 48px r16).
class TwoButtonsBar extends StatelessWidget {
  final Widget left;
  final Widget right;

  const TwoButtonsBar({super.key, required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return BottomActionBar(
      child: Row(
        children: [
          Expanded(child: left),
          const SizedBox(width: 10),
          Expanded(child: right),
        ],
      ),
    );
  }
}
