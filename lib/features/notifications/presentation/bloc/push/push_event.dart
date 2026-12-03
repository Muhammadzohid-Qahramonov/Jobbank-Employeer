part of 'push_bloc.dart';

sealed class PushEvent extends Equatable {
  const PushEvent();

  @override
  List<Object?> get props => [];
}

/// Kirgandan keyin: tinglash, ruxsat va FCM tokenni backendga yuborish.
class PushStarted extends PushEvent {
  const PushStarted();
}

/// Ilova ochiq paytda push keldi (ichki).
class _PushForeground extends PushEvent {
  final PushMessage message;

  const _PushForeground(this.message);
}

/// Push (tizim bildirishnomasi yoki ilova ichidagi [PushBanner]) bosildi.
class PushTapped extends PushEvent {
  final Map<String, dynamic> data;

  const PushTapped(this.data);
}
