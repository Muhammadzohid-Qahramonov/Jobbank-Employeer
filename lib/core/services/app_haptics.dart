import 'dart:io';

import 'package:flutter/services.dart';

/// Yangi xabar / bildirishnoma kelganda telefonda bitta kichik vibratsiya.
///
/// Bir hodisa bir necha yo'l bilan kelishi mumkin (FCM push, Pusher, chat
/// ro'yxatining yangilanishi) — 1.5 soniya ichidagi takrorlar bitta
/// vibratsiya bo'ladi. iOS: qisqa "tap" (heavy impact); Android: tizimning
/// standart qisqa vibratsiyasi (tizim sozlamalarida tebranish yoqilgan bo'lsa).
abstract final class AppHaptics {
  static const Duration _gap = Duration(milliseconds: 1500);

  static DateTime? _last;
  static DateTime? _quietUntil;

  /// Shu vaqt ichida vibratsiya bo'lmaydi: ilova ochilishi / fondan qaytishi
  /// paytida ma'lumot qayta yuklanadi — eski xabarlar "yangi" deb sezilmasin.
  static void quietFor(Duration duration) {
    final until = DateTime.now().add(duration);
    final current = _quietUntil;
    if (current == null || until.isAfter(current)) _quietUntil = until;
  }

  /// Yangi xabar yoki bildirishnoma keldi.
  static void newMessage() {
    final now = DateTime.now();
    final quiet = _quietUntil;
    if (quiet != null && now.isBefore(quiet)) return;
    final last = _last;
    if (last != null && now.difference(last) < _gap) return;
    _last = now;
    if (Platform.isIOS) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.vibrate();
    }
  }
}
