import 'dart:async';

import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Davomiylik birligi.
enum _DurationUnit { minute, hour }

/// "Yangi xizmat" / xizmatni tahrirlash (dizayn E4.2, E4.2b, E4.2c).
///
/// Yangi xizmat "Saqlash"dan keyin "Ko'rib chiqish" (E4.4) sahifasiga o'tadi,
/// tahrirlashda esa darhol saqlanadi.
class ServiceFormPage extends StatefulWidget {
  /// Berilsa — tahrirlash rejimi.
  final MasterServiceEntity? service;

  const ServiceFormPage({super.key, this.service});

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  late final _title = TextEditingController(text: widget.service?.title ?? '');
  late final _price = TextEditingController(
    text: widget.service == null ? '' : formatNumber(widget.service!.price),
  );
  late final _duration = TextEditingController(text: _initialDuration);
  late final _description = TextEditingController(text: widget.service?.description ?? '');
  late ServiceKind? _kind = widget.service?.kind;
  late PriceUnit? _unit = widget.service?.unit;
  late bool _active = widget.service?.active ?? true;
  _DurationUnit _durationUnit = _DurationUnit.minute;

  /// Biriktirilgan rasmlar (statik rejimda — namunaviy rasm raqamlari).
  late final List<int> _photos = [for (var i = 0; i < (widget.service?.photos ?? 0); i++) i];

  /// Yuklanayotgan rasm: (raqami, foizi) — statik rejim animatsiyasi.
  (int, double)? _uploading;

  /// API rejimi: server rasmlari, yangi tanlangan fayllar va o'chirilganlar
  /// (jami 6 tagacha).
  late final List<ServiceImageEntity> _remoteImages = [...?widget.service?.images];
  final List<String> _localImages = [];
  final List<int> _removedImages = [];
  Timer? _uploadTimer;

  String get _initialDuration {
    final minutes = widget.service?.durationMinutes;
    return minutes == null ? '' : '$minutes';
  }

  bool get _isNew => widget.service == null;

  @override
  void initState() {
    super.initState();
    for (final controller in [_title, _price]) {
      controller.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _uploadTimer?.cancel();
    _title.dispose();
    _price.dispose();
    _duration.dispose();
    _description.dispose();
    super.dispose();
  }

  bool get _valid =>
      _kind != null &&
      _title.text.trim().length >= 3 &&
      ThousandsInputFormatter.parse(_price.text) > 0 &&
      _unit != null;

  void _setDuration(int minutes) {
    setState(() {
      if (minutes % 60 == 0 && minutes >= 60) {
        _durationUnit = _DurationUnit.hour;
        _duration.text = '${minutes ~/ 60}';
      } else {
        _durationUnit = _DurationUnit.minute;
        _duration.text = '$minutes';
      }
    });
  }

  int? get _durationMinutes {
    final value = int.tryParse(_duration.text.trim());
    if (value == null || value <= 0) return null;
    return _durationUnit == _DurationUnit.hour ? value * 60 : value;
  }

  Future<void> _pickCategory() async {
    final kind = await CategoryPickerSheet.show(context, initial: _kind);
    if (kind != null && mounted) setState(() => _kind = kind);
  }

  /// Rasm qo'shish — statik rejimda yuklanish jarayoni ko'rsatiladi (E4.2b).
  Future<void> _addPhoto() async {
    if (_uploading != null) return;
    final source = await ImageSourceSheet.show(context, title: context.s.addPhotoTitle);
    if (source == null || source == ImageSourceChoice.delete || !mounted) return;
    if (!StaticMode.enabled) {
      // Rasm saqlashda `image` (multipart) bo'lib yuboriladi.
      final file = await sl<ImagePickerService>().pickImage(camera: source == ImageSourceChoice.camera);
      if (file != null && mounted) setState(() => _localImages.add(file.path));
      return;
    }
    final next = _photos.isEmpty ? 0 : _photos.last + 1;
    setState(() => _uploading = (next, 0));
    _uploadTimer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      final current = _uploading;
      if (current == null || !mounted) return timer.cancel();
      final progress = current.$2 + 0.04;
      setState(() {
        if (progress >= 1) {
          timer.cancel();
          _uploading = null;
          _photos.add(current.$1);
        } else {
          _uploading = (current.$1, progress);
        }
      });
    });
  }

  MasterServiceEntity _build() => MasterServiceEntity(
        id: widget.service?.id ?? 'local-${DateTime.now().millisecondsSinceEpoch}',
        title: _title.text.trim(),
        kind: _kind!,
        price: ThousandsInputFormatter.parse(_price.text),
        unit: _unit!,
        durationMinutes: _durationMinutes,
        description: _description.text.trim(),
        active: _active,
        photos: StaticMode.enabled ? _photos.length : 0,
        images: List.unmodifiable(_remoteImages),
        localImages: List.unmodifiable(_localImages),
        removedImageIds: List.unmodifiable(_removedImages),
        // API: kafolat muddati serverdan (ustaning sozlamalari) keladi.
        warrantyMonths: widget.service?.warrantyMonths ?? 3,
        createdAt: widget.service?.createdAt ?? DateTime.now(),
        views: widget.service?.views ?? 0,
        ordersCount: widget.service?.ordersCount ?? 0,
        rating: widget.service?.rating ?? 0,
      );

  Future<void> _save() async {
    if (!_valid) return;
    FocusScope.of(context).unfocus();
    final service = _build();
    if (_isNew) {
      // Yangi xizmat — avval mijoz ko'rinishini tekshiradi (E4.4). "E'lon qilish"
      // bosilsa, saqlangan xizmat qaytadi va "Xizmat qo'shildi!" (E4.5) ochiladi.
      final published = await context.push<MasterServiceEntity>(AppRoutes.servicePreview, extra: service);
      if (published != null && mounted) {
        context.pushReplacement(AppRoutes.serviceAdded, extra: published);
      }
      return;
    }
    final bloc = context.read<MyServicesBloc>()..add(MyServiceSaved(service));
    final state = await bloc.stream.firstWhere((st) => st.saveStatus != RequestStatus.loading);
    if (!mounted) return;
    final s = context.s;
    if (state.saveStatus == RequestStatus.success) {
      AppToast.success(context, s.serviceSaved);
      context.pop();
    } else {
      AppToast.error(context, state.error ?? s.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final saving = context.select<MyServicesBloc, bool>(
      (b) => b.state.saveStatus == RequestStatus.loading,
    );
    const presets = [30, 60, 120, 180];
    final api = !StaticMode.enabled;
    final photoCount =
        api ? _remoteImages.length + _localImages.length : _photos.length + (_uploading == null ? 0 : 1);
    const max = AppConstants.maxServicePhotos;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: UstaAppBar(title: Text(_isNew ? s.newService : s.editService)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12 + UstaAppBar.topInset(context), 16, 24),
        children: [
          CategoryPickerField(value: _kind, onTap: _pickCategory),
          const SizedBox(height: 16),
          AppTextField(
            controller: _title,
            label: s.serviceName,
            requiredMark: true,
            hint: s.serviceNameHint,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _price,
            label: s.price,
            requiredMark: true,
            hint: '0',
            keyboardType: TextInputType.number,
            inputFormatters: const [ThousandsInputFormatter()],
            suffix: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  s.sum,
                  style: context.appTextTheme.labelLarge.copyWith(fontSize: 14, color: c.textSecondary),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(s.priceUnitLabel, style: context.appTextTheme.caption.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          AppTabBar.manual(
            labels: [for (final unit in PriceUnit.values) s.priceUnitTitle(unit)],
            selected: _unit?.index ?? -1,
            onChanged: (i) => setState(() => _unit = PriceUnit.values[i]),
          ),
          const SizedBox(height: 16),
          FieldLabel(label: s.estimatedDuration),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final minutes in presets)
                AppChip(
                  label: s.durationPreset(minutes),
                  selected: _durationMinutes == minutes,
                  onTap: () => _setDuration(minutes),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _duration,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                  onChanged: (_) => setState(() {}),
                  style: AppTextField.inputStyle(context),
                  decoration: InputDecoration(
                    hintText: '—',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 14, right: 10),
                      child: AppSvgIcon(context.appSvgs.timeCircle, size: 20, color: c.primary),
                    ),
                    prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 20),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 102,
                child: PopupMenuButton<_DurationUnit>(
                  initialValue: _durationUnit,
                  onSelected: (unit) => setState(() => _durationUnit = unit),
                  position: PopupMenuPosition.under,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: _DurationUnit.minute, child: Text(s.minuteUnit)),
                    PopupMenuItem(value: _DurationUnit.hour, child: Text(s.hourUnit)),
                  ],
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _durationUnit == _DurationUnit.minute ? s.minuteUnit : s.hourUnit,
                            style: context.appTextTheme.labelLarge.copyWith(fontSize: 14),
                          ),
                        ),
                        AppSvgIcon(context.appSvgs.chevronDownLine, size: 16, color: c.textPrimary),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(s.durationHint, style: context.appTextTheme.caption.copyWith(color: c.hint, fontWeight: FontWeight.w400)),
          const SizedBox(height: 16),
          AppTextField(
            controller: _description,
            label: s.descriptionLabel,
            hint: s.serviceDescriptionHint,
            minLines: 1,
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          FieldLabel(label: photoCount == 0 ? s.samplePhotos : s.photosCount(photoCount, max)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (api) ...[
                  for (final image in [..._remoteImages]) ...[
                    ServicePhotoTile(
                      image: CachedNetworkImageProvider(image.url),
                      onRemove: () => setState(() {
                        _remoteImages.remove(image);
                        _removedImages.add(image.id);
                      }),
                    ),
                    const SizedBox(width: 4),
                  ],
                  for (final path in [..._localImages]) ...[
                    ServicePhotoTile(
                      image: FileImage(File(path)),
                      onRemove: () => setState(() => _localImages.remove(path)),
                    ),
                    const SizedBox(width: 4),
                  ],
                ],
                if (!api)
                  for (final photo in _photos) ...[
                    ServicePhotoTile(
                      image: AssetImage(ServicePhotos.of(context, photo)),
                      onRemove: () => setState(() => _photos.remove(photo)),
                    ),
                    const SizedBox(width: 4),
                  ],
                if (_uploading != null) ...[
                  ServicePhotoTile(
                    image: AssetImage(ServicePhotos.of(context, _uploading!.$1)),
                    progress: _uploading!.$2,
                  ),
                  const SizedBox(width: 4),
                ],
                if (photoCount < max)
                  PhotoAddTile(size: ServicePhotoTile.size, onTap: _addPhoto),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.showToClients, style: context.appTextTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(s.showToClientsHint, style: context.appTextTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AppSwitch(value: _active, onChanged: (v) => setState(() => _active = v)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: AppButton(
          label: s.save,
          icon: context.appSvgs.check,
          expand: true,
          height: 52,
          loading: saving,
          onPressed: _valid ? _save : null,
        ),
      ),
    );
  }
}
