import '../../../../src.dart';

/// "Davrni tanlang" oynasi (dizayn E10.7): tayyor davrlar va kalendarda
/// oraliq tanlash. Tanlangan oraliqni qaytaradi.
class EarningsPeriodSheet extends StatefulWidget {
  final DateTimeRange? initial;

  const EarningsPeriodSheet({super.key, this.initial});

  static Future<DateTimeRange?> show(BuildContext context, {DateTimeRange? initial}) =>
      showAppSheet<DateTimeRange>(context, builder: (_) => EarningsPeriodSheet(initial: initial));

  @override
  State<EarningsPeriodSheet> createState() => _EarningsPeriodSheetState();
}

enum _Preset { thisWeek, lastWeek, thisMonth, lastMonth }

class _EarningsPeriodSheetState extends State<EarningsPeriodSheet> {
  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  final DateTime _today = _day(DateTime.now());
  late DateTime _start = _day(widget.initial?.start ?? _presetRange(_Preset.thisWeek).start);
  late DateTime? _end = _day(widget.initial?.end ?? _presetRange(_Preset.thisWeek).end);
  late DateTime _month = DateTime(_start.year, _start.month);

  DateTimeRange _presetRange(_Preset preset) {
    final now = _day(DateTime.now());
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return switch (preset) {
      _Preset.thisWeek => DateTimeRange(start: monday, end: monday.add(const Duration(days: 6))),
      _Preset.lastWeek => DateTimeRange(
          start: monday.subtract(const Duration(days: 7)),
          end: monday.subtract(const Duration(days: 1)),
        ),
      _Preset.thisMonth =>
        DateTimeRange(start: DateTime(now.year, now.month), end: DateTime(now.year, now.month + 1, 0)),
      _Preset.lastMonth =>
        DateTimeRange(start: DateTime(now.year, now.month - 1), end: DateTime(now.year, now.month, 0)),
    };
  }

  _Preset? get _currentPreset {
    final end = _end;
    if (end == null) return null;
    for (final preset in _Preset.values) {
      final r = _presetRange(preset);
      if (r.start == _start && r.end == end) return preset;
    }
    return null;
  }

  void _applyPreset(_Preset preset) {
    final r = _presetRange(preset);
    setState(() {
      _start = r.start;
      _end = r.end;
      _month = DateTime(r.start.year, r.start.month);
    });
  }

  void _onDayTap(DateTime day) {
    setState(() {
      final end = _end;
      if (end != null || day.isBefore(_start)) {
        _start = day;
        _end = null;
      } else {
        _end = day;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final end = _end;
    final labels = {
      _Preset.thisWeek: s.thisWeekShort,
      _Preset.lastWeek: s.lastWeek,
      _Preset.thisMonth: s.thisMonthShort,
      _Preset.lastMonth: s.lastMonth,
    };
    final rangeText = end == null || end == _start ? s.dayMonth(_start) : s.dateRange(_start, end);
    final days = (end ?? _start).difference(_start).inDays + 1;

    return AppSheetBody(
      title: s.choosePeriod,
      gap: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in labels.entries)
              AppChip(
                label: entry.value,
                selected: entry.key == _currentPreset,
                onTap: () => _applyPreset(entry.key),
              ),
          ],
        ),
        _MonthCalendar(
          month: _month,
          today: _today,
          start: _start,
          end: end,
          onDayTap: _onDayTap,
          onMonthChanged: (m) => setState(() => _month = m),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                rangeText,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ),
            Text(
              s.daysCount(days),
              style: TextStyle(
                fontFamily: AppTextStyles.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
        AppButton(
          label: s.apply,
          icon: context.appSvgs.check,
          height: 52,
          expand: true,
          onPressed: () => Navigator.of(context).pop(DateTimeRange(start: _start, end: end ?? _start)),
        ),
      ],
    );
  }
}

/// Oy kalendari: dushanbadan boshlanadi; oraliq chetlari — ko'k doira,
/// orasidagi kunlar — och ko'k fon.
class _MonthCalendar extends StatelessWidget {
  final DateTime month;
  final DateTime today;
  final DateTime start;
  final DateTime? end;
  final ValueChanged<DateTime> onDayTap;
  final ValueChanged<DateTime> onMonthChanged;

  const _MonthCalendar({
    required this.month,
    required this.today,
    required this.start,
    required this.end,
    required this.onDayTap,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final c = context.color;
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++) DateTime(month.year, month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final rangeEnd = end;

    Widget arrow(String icon, int delta) => InkResponse(
          radius: 18,
          onTap: () => onMonthChanged(DateTime(month.year, month.month + delta)),
          child: AppSvgIcon(icon, size: 18, color: c.textSecondary),
        );

    return LayoutBuilder(builder: (context, constraints) {
      final cell = constraints.maxWidth / 7 < 44 ? constraints.maxWidth / 7 : 44.0;
      return Column(
      children: [
        Row(
          children: [
            arrow(context.appSvgs.arrowLeft, -1),
            Expanded(
              child: Text(
                s.monthYear(month.month, month.year),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
            ),
            arrow(context.appSvgs.arrowRight, 1),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var w = 1; w <= 7; w++)
              SizedBox(
                width: cell,
                child: Text(
                  s.weekdayShort(w),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: c.hint,
                  ),
                ),
              ),
          ],
        ),
        for (var row = 0; row < cells.length ~/ 7; row++)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var col = 0; col < 7; col++)
                  SizedBox(
                    width: cell,
                    child: Builder(builder: (context) {
                      final day = cells[row * 7 + col];
                      if (day == null) return const SizedBox(height: 36);
                      final isEdge = day == start || day == rangeEnd;
                      final inRange = rangeEnd != null && day.isAfter(start) && day.isBefore(rangeEnd);
                      final isToday = day == today;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onDayTap(day),
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isEdge ? c.primary : (inRange ? c.primaryLight : null),
                            borderRadius: isEdge ? BorderRadius.circular(18) : null,
                          ),
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontFamily: AppTextStyles.fontFamily,
                              fontSize: 13,
                              fontWeight: isEdge || isToday ? FontWeight.w700 : FontWeight.w500,
                              color: isEdge
                                  ? c.onPrimary
                                  : (inRange || isToday ? c.primary : c.textPrimary),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
              ],
            ),
          ),
      ],
    );
    });
  }
}
