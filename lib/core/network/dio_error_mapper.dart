import '../../src.dart';

/// [DioException] ni ichki [AppException] ga aylantiradi.
/// Laravel xato javoblari: `{error}`, `{message, errors: {field: [..]}}`.
AppException mapDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    default:
      final body = jsonMap(e.response?.data);
      return ServerException(
        _extractMessage(e.response?.data) ??
            e.message ??
            "Server bilan bog'lanishda xatolik",
        statusCode: e.response?.statusCode,
        code: jsonStringOrNull(body['code']),
        data: jsonMap(body['data']),
      );
  }
}

/// Data source'larda Dio chaqiruvini o'rash uchun.
Future<T> dioGuard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    throw mapDioError(e);
  }
}

String? _extractMessage(dynamic data) {
  final map = jsonMap(data);
  if (map.isEmpty) return null;

  final error = map['error'];
  if (error != null && error.toString().isNotEmpty) return error.toString();

  final errors = map['errors'];
  if (errors is Map && errors.isNotEmpty) {
    final first = errors.values.first;
    if (first is List && first.isNotEmpty) return first.first.toString();
    if (first != null) return first.toString();
  }

  final message = map['message'];
  if (message != null && message.toString().isNotEmpty) {
    return message.toString();
  }
  return null;
}
