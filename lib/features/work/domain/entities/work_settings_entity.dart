import '../../../../src.dart';

/// Bitta kunning ish vaqti (dizayn E1.6 / E5.1).
class DaySchedule extends Equatable {
  /// 1 — Dushanba ... 7 — Yakshanba ([DateTime.weekday] bilan bir xil).
  final int weekday;
  final bool enabled;

  /// "09:00".
  final String from;

  /// "18:00".
  final String to;

  const DaySchedule({
    required this.weekday,
    this.enabled = true,
    this.from = '09:00',
    this.to = '18:00',
  });

  /// "09:00 — 18:00".
  String get range => '$from — $to';

  DaySchedule copyWith({bool? enabled, String? from, String? to}) => DaySchedule(
        weekday: weekday,
        enabled: enabled ?? this.enabled,
        from: from ?? this.from,
        to: to ?? this.to,
      );

  @override
  List<Object?> get props => [weekday, enabled, from, to];
}

/// Ish jadvali va hududi.
class WorkSettingsEntity extends Equatable {
  /// 7 kun (Dushanba → Yakshanba).
  final List<DaySchedule> days;

  /// "Jadval bo'yicha onlayn" — ish vaqtida avtomatik onlayn bo'lish.
  final bool autoOnline;

  /// Tushlik tanaffusi yoqilganmi.
  final bool lunchBreak;
  final String lunchFrom;
  final String lunchTo;

  /// Viloyat / shahar ([Regions]).
  final String regionSlug;

  /// Tanlangan tumanlar ([Districts] slug'lari).
  final List<String> districts;

  const WorkSettingsEntity({
    this.days = defaultDays,
    this.autoOnline = true,
    this.lunchBreak = true,
    this.lunchFrom = '13:00',
    this.lunchTo = '14:00',
    this.regionSlug = 'toshkent-shahri',
    this.districts = const [],
  });

  /// Haftaning barcha kunlari 09:00–18:00 (ro'yxatdan o'tish, dizayn E1.9).
  static const List<DaySchedule> allWeekDays = [
    DaySchedule(weekday: 1),
    DaySchedule(weekday: 2),
    DaySchedule(weekday: 3),
    DaySchedule(weekday: 4),
    DaySchedule(weekday: 5),
    DaySchedule(weekday: 6),
    DaySchedule(weekday: 7),
  ];

  /// Du–Sh 09:00–18:00, Yakshanba — dam olish.
  static const List<DaySchedule> defaultDays = [
    DaySchedule(weekday: 1),
    DaySchedule(weekday: 2),
    DaySchedule(weekday: 3),
    DaySchedule(weekday: 4),
    DaySchedule(weekday: 5),
    DaySchedule(weekday: 6, from: '10:00', to: '15:00'),
    DaySchedule(weekday: 7, enabled: false),
  ];

  DaySchedule dayOf(int weekday) => days.firstWhere((d) => d.weekday == weekday);

  /// Bugungi ish vaqti ("09:00 — 18:00"); dam olish kuni bo'lsa `null`.
  String? get todayRange {
    final today = dayOf(DateTime.now().weekday);
    return today.enabled ? today.range : null;
  }

  /// Profil menyusidagi qisqa ko'rinish: "Du–Sh, 09:00–18:00".
  String scheduleSummary(AppStrings s) {
    final enabled = days.where((d) => d.enabled).toList();
    if (enabled.isEmpty) return s.noWorkDays;
    final first = enabled.first;
    final weekdays = enabled.map((d) => d.weekday).toList();
    final String label;
    if (weekdays.length == 7) {
      label = s.everyDay;
    } else if (_isRange(weekdays)) {
      label = '${s.weekdayShort(weekdays.first)}–${s.weekdayShort(weekdays.last)}';
    } else {
      label = weekdays.map(s.weekdayShort).join(', ');
    }
    return '$label, ${first.from}–${first.to}';
  }

  static bool _isRange(List<int> weekdays) {
    for (var i = 1; i < weekdays.length; i++) {
      if (weekdays[i] != weekdays[i - 1] + 1) return false;
    }
    return true;
  }

  WorkSettingsEntity copyWith({
    List<DaySchedule>? days,
    bool? autoOnline,
    bool? lunchBreak,
    String? regionSlug,
    List<String>? districts,
  }) {
    return WorkSettingsEntity(
      days: days ?? this.days,
      autoOnline: autoOnline ?? this.autoOnline,
      lunchBreak: lunchBreak ?? this.lunchBreak,
      lunchFrom: lunchFrom,
      lunchTo: lunchTo,
      regionSlug: regionSlug ?? this.regionSlug,
      districts: districts ?? this.districts,
    );
  }

  @override
  List<Object?> get props =>
      [days, autoOnline, lunchBreak, lunchFrom, lunchTo, regionSlug, districts];
}
