import 'dart:async';

/// Pull-to-refresh: blocga yuboriladi, so'rov tugagach [complete] chaqiriladi
/// va `RefreshIndicator` aylanishi to'xtaydi (javob kelmasa — 20 s dan keyin).
class RefreshSignal {
  final Completer<void> _completer = Completer<void>();

  void complete() {
    if (!_completer.isCompleted) _completer.complete();
  }

  Future<void> get future => _completer.future.timeout(const Duration(seconds: 20), onTimeout: () {});

  /// `onRefresh: () => RefreshSignal.run((done) => bloc.add(XStarted(silent: true, done: done)))`.
  static Future<void> run(void Function(RefreshSignal done) start) {
    final signal = RefreshSignal();
    start(signal);
    return signal.future;
  }

  /// Bir nechta blocni birga yangilash.
  static Future<void> all(List<void Function(RefreshSignal done)> starts) =>
      Future.wait([for (final start in starts) run(start)]);
}
