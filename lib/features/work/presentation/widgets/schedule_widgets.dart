import 'package:flutter/services.dart';

import '../../../../src.dart';

/// Tayyor jadval variantlari: Du–Ju, Du–Sh, Har kuni (dizayn E1.6).
enum SchedulePreset {
  weekdays(5),
  sixDays(6),
  everyDay(7);

  /// Nechta kun (Dushanbadan boshlab) ish kuni.
  final int workDays;

  const SchedulePreset(this.workDays);

  /// Jadval qaysi variantga mos (aks holda `null`).
  static SchedulePreset? of(List<DaySchedule> days) {
    for (final preset in values) {
      final match = days.every((d) => d.enabled == (d.weekday <= preset.workDays));
      if (match) return preset;
    }
    return null;
  }

  List<DaySchedule> apply(List<DaySchedule> days) => [
        for (final d in days) d.copyWith(enabled: d.weekday <= workDays),
      ];
}

/// "Du–Ju · Du–Sh · Har kuni" chiplari.
class SchedulePresetChips extends StatelessWidget {
  final List<DaySchedule> days;
  final ValueChanged<List<DaySchedule>> onChanged;

  const SchedulePresetChips({super.key, required this.days, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final current = SchedulePreset.of(days);
    final labels = {
      SchedulePreset.weekdays: '${s.weekdayShort(1)}–${s.weekdayShort(5)}',
      SchedulePreset.sixDays: '${s.weekdayShort(1)}–${s.weekdayShort(6)}',
      SchedulePreset.everyDay: s.everyDay,
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final entry in labels.entries)
          AppChip(
            label: entry.value,
            selected: entry.key == current,
            onTap: () => onChanged(entry.key.apply(days)),
          ),
      ],
    );
  }
}

/// Haftaning 7 kuni: yoqish/o'chirish va soatlar (dizayn E1.6 / E5.1).
class ScheduleDaysCard extends StatelessWidget {
  final List<DaySchedule> days;
  final ValueChanged<List<DaySchedule>> onChanged;

  /// Soat tugmalarida ⌄ belgisi (ro'yxatdan o'tishda).
  final bool chevrons;

  /// Vaqt oynasidagi "qo'llash" yozuvi (standart — "Barcha ish kunlariga…").
  final String? applyAllLabel;

  const ScheduleDaysCard({
    super.key,
    required this.days,
    required this.onChanged,
    this.chevrons = false,
    this.applyAllLabel,
  });

  void _update(DaySchedule day) =>
      onChanged([for (final d in days) d.weekday == day.weekday ? day : d]);

  /// Kun soatlarini tanlash oynasi (E10.1); "Barcha ish kunlariga qo'llash"
  /// belgilansa — barcha yoqilgan kunlarga.
  Future<void> _editDay(BuildContext context, DaySchedule day) async {
    final result = await WorkTimeSheet.show(context, day: day, days: days, applyAllLabel: applyAllLabel);
    if (result == null) return;
    if (result.applyAll) {
      onChanged([
        for (final d in days) d.enabled ? d.copyWith(from: result.from, to: result.to) : d,
      ]);
    } else {
      _update(day.copyWith(from: result.from, to: result.to));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          for (final day in days)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  AppSwitch(
                    value: day.enabled,
                    onChanged: (v) => _update(day.copyWith(enabled: v)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.weekdayName(day.weekday),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.appTextTheme.titleSmall.copyWith(
                        color: day.enabled ? c.textPrimary : c.textSecondary,
                      ),
                    ),
                  ),
                  if (day.enabled) ...[
                    TimePill(
                      value: day.from,
                      chevron: chevrons,
                      onTap: () => _editDay(context, day),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text('—', style: context.appTextTheme.caption.copyWith(fontSize: 13)),
                    ),
                    TimePill(
                      value: day.to,
                      chevron: chevrons,
                      onTap: () => _editDay(context, day),
                    ),
                  ] else
                    Text(
                      s.dayOff,
                      style: context.appTextTheme.caption.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: c.hint,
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

/// Soat tugmasi ("09:00 ⌄").
class TimePill extends StatelessWidget {
  final String value;
  final VoidCallback? onTap;
  final bool chevron;

  const TimePill({super.key, required this.value, this.onTap, this.chevron = false});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Material(
      color: c.surfaceSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: chevron ? BorderSide(color: c.border) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: chevron ? 10 : 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (chevron) ...[
                const SizedBox(width: 4),
                AppSvgIcon(context.appSvgs.chevronDown, size: 14, color: c.textSecondary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ish vaqti oynasining natijasi.
class WorkTimeResult {
  final String from;
  final String to;

  /// Barcha yoqilgan kunlarga qo'llash.
  final bool applyAll;

  const WorkTimeResult({required this.from, required this.to, required this.applyAll});
}

/// "Dushanba — ish vaqti" oynasi (dizayn E10.1): boshlanish va tugash
/// soatlari g'ildirakda (5 daqiqa qadam bilan).
class WorkTimeSheet extends StatefulWidget {
  final DaySchedule day;
  final List<DaySchedule> days;
  final String? applyAllLabel;

  const WorkTimeSheet({super.key, required this.day, required this.days, this.applyAllLabel});

  static Future<WorkTimeResult?> show(
    BuildContext context, {
    required DaySchedule day,
    required List<DaySchedule> days,
    String? applyAllLabel,
  }) {
    return showAppSheet<WorkTimeResult>(
      context,
      builder: (_) => WorkTimeSheet(day: day, days: days, applyAllLabel: applyAllLabel),
    );
  }

  @override
  State<WorkTimeSheet> createState() => _WorkTimeSheetState();
}

class _WorkTimeSheetState extends State<WorkTimeSheet> {
  late int _from = _parse(widget.day.from);
  late int _to = _parse(widget.day.to);
  bool _applyAll = true;

  /// "09:00" → daqiqalar (5 ga yaxlitlangan).
  static int _parse(String value) {
    final parts = value.split(':');
    final h = int.tryParse(parts.first) ?? 9;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return (h * 60 + (m ~/ 5) * 5) % (24 * 60);
  }

  static String _format(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

  /// "Du–Sh" — yoqilgan kunlar oralig'i.
  String _workDaysRange(AppStrings s) {
    final enabled = widget.days.where((d) => d.enabled).map((d) => d.weekday).toList()..sort();
    if (enabled.isEmpty) return s.weekdayShort(widget.day.weekday);
    if (enabled.length == 1) return s.weekdayShort(enabled.first);
    return '${s.weekdayShort(enabled.first)}–${s.weekdayShort(enabled.last)}';
  }

  void _save() {
    if (_to <= _from) {
      AppToast.error(context, context.s.endAfterStart);
      return;
    }
    Navigator.of(context).pop(WorkTimeResult(from: _format(_from), to: _format(_to), applyAll: _applyAll));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    return AppSheetBody(
      title: s.dayWorkTime(s.weekdayName(widget.day.weekday)),
      subtitle: s.workTimeHint,
      gap: 14,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: _TimeWheelPicker(
                label: s.startShortLabel,
                minutes: _from,
                onChanged: (v) => _from = v,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 50),
              child: Text(
                '—',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: c.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: _TimeWheelPicker(
                label: s.endShortLabel,
                minutes: _to,
                onChanged: (v) => _to = v,
              ),
            ),
          ],
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _applyAll = !_applyAll),
          child: Row(
            children: [
              AppCheckbox(value: _applyAll, size: 22, onChanged: (v) => setState(() => _applyAll = v)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.applyAllLabel ?? s.applyToAllWorkDays(_workDaysRange(s)),
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        SheetButtonsRow(
          left: AppButton.tonal(
            label: s.cancel,
            height: 52,
            onPressed: () => Navigator.of(context).pop(),
          ),
          right: AppButton(
            label: s.save,
            icon: context.appSvgs.check,
            height: 52,
            onPressed: _save,
          ),
        ),
      ],
    );
  }
}

/// Soat va daqiqa g'ildiraklari (kulrang quti, radius 16).
class _TimeWheelPicker extends StatelessWidget {
  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;

  const _TimeWheelPicker({required this.label, required this.minutes, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return _WheelPair(
      label: label,
      hour: minutes ~/ 60,
      minuteIndex: (minutes % 60) ~/ 5,
      onChanged: (h, mi) => onChanged(h * 60 + mi * 5),
      background: c.surfaceSecondary,
    );
  }
}

class _WheelPair extends StatefulWidget {
  final String label;
  final int hour;
  final int minuteIndex;
  final void Function(int hour, int minuteIndex) onChanged;
  final Color background;

  const _WheelPair({
    required this.label,
    required this.hour,
    required this.minuteIndex,
    required this.onChanged,
    required this.background,
  });

  @override
  State<_WheelPair> createState() => _WheelPairState();
}

class _WheelPairState extends State<_WheelPair> {
  late int _hour = widget.hour;
  late int _minute = widget.minuteIndex;

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return Column(
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 131,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: widget.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: _Wheel(
                  count: 24,
                  initial: _hour,
                  onChanged: (v) {
                    _hour = v;
                    widget.onChanged(_hour, _minute);
                  },
                ),
              ),
              Text(
                ':',
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              Expanded(
                child: _Wheel(
                  count: 12,
                  step: 5,
                  initial: _minute,
                  onChanged: (v) {
                    _minute = v;
                    widget.onChanged(_hour, _minute);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Aylanuvchi raqamlar g'ildiragi: tanlangani 22/700, qo'shnilari xira.
class _Wheel extends StatefulWidget {
  final int count;
  final int step;
  final int initial;
  final ValueChanged<int> onChanged;

  const _Wheel({required this.count, required this.initial, required this.onChanged, this.step = 1});

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  static const double _itemExtent = 23;
  late final _controller = FixedExtentScrollController(initialItem: widget.initial);
  late int _selected = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.color;
    return ListWheelScrollView.useDelegate(
      controller: _controller,
      itemExtent: _itemExtent,
      diameterRatio: 3,
      perspective: 0.001,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (index) {
        final value = index % widget.count;
        setState(() => _selected = value);
        HapticFeedback.selectionClick();
        widget.onChanged(value);
      },
      childDelegate: ListWheelChildLoopingListDelegate(
        children: [
          for (var i = 0; i < widget.count; i++)
            Builder(builder: (context) {
              var distance = (i - _selected).abs();
              if (distance > widget.count / 2) distance = widget.count - distance;
              final selected = distance == 0;
              return Center(
                child: Text(
                  (i * widget.step).toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: selected ? 22 : 16,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? c.textPrimary
                        : c.hint.withValues(alpha: distance == 1 ? 0.9 : 0.5),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
