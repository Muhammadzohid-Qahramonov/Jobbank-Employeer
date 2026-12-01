part of 'chats_bloc.dart';

/// O'chirish natijasi (har safar yangi obyekt — sahifa bir marta toast ko'rsatadi).
class ChatDeletion {
  final String? error;

  const ChatDeletion({this.error});
}

class ChatsState extends Equatable {
  final RequestStatus status;
  final List<ChatThreadEntity> threads;
  final String query;
  final String? error;
  final ChatDeletion? deletion;

  const ChatsState({
    this.status = RequestStatus.initial,
    this.threads = const [],
    this.query = '',
    this.error,
    this.deletion,
  });

  /// Qidiruv bo'yicha ko'rinadigan suhbatlar.
  List<ChatThreadEntity> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return threads;
    return [for (final t in threads) if (t.clientName.toLowerCase().contains(q)) t];
  }

  static const Object _keep = Object();

  ChatsState copyWith({
    RequestStatus? status,
    List<ChatThreadEntity>? threads,
    String? query,
    Object? error = _keep,
    ChatDeletion? deletion,
  }) {
    return ChatsState(
      status: status ?? this.status,
      threads: threads ?? this.threads,
      query: query ?? this.query,
      error: identical(error, _keep) ? this.error : error as String?,
      deletion: deletion ?? this.deletion,
    );
  }

  @override
  List<Object?> get props => [status, threads, query, error, deletion];
}
