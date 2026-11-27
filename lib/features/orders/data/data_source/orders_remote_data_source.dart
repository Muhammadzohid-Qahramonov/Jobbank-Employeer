import '../../../../src.dart';

abstract interface class OrdersRemoteDataSource {
  Future<List<OrderEntity>> getOrders();

  Future<OrderEntity> accept(String number);

  Future<OrderEntity> reject(String number, String reason);

  Future<OrderEntity> start(String number);

  Future<OrderEntity> finish(
    String number, {
    required int amount,
    String? priceNote,
    String? comment,
  });

  Future<List<ChatMessageEntity>> getChat(String number);

  Future<ChatMessageEntity> sendMessage(String number, String text);
}

/// Buyurtmalar (E2.1, E2.3, E3.1–E3.8) — mobil API:
///
/// * ro'yxat — `GET /provider/orders?status=all` + tezkor arizalar
///   `GET /tezkor/orders/available`;
/// * qabul qilish — `POST /provider/orders/{id}/status {status: accepted}`
///   (tezkor: `POST /tezkor/orders/{id}/accept`);
/// * rad etish / bekor qilish — `status: rejected | canceled` +
///   `cancel_reason`, `cancel_comment` (tezkor: `POST /tezkor/orders/{id}/reject`);
/// * ishni boshlash — `status: on_the_way`; yakunlash — `status: done` +
///   `final_price`, `call_fee`;
/// * chat — `GET|POST /user/orders/{id}/messages`.
///
/// Holatlar: `pending` → yangi so'rov, `accepted` / `in_conversation` →
/// qabul qilindi, `on_the_way` → ish boshlandi, `done` → tugallandi,
/// `rejected` / `canceled` → bekor qilingan.
@LazySingleton(as: OrdersRemoteDataSource)
class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  final Dio _dio;

  OrdersRemoteDataSourceImpl(this._dio);

  /// Statik rejimda o'zgarishlar sessiya davomida saqlanadi; API rejimida —
  /// oxirgi yuklangan ro'yxat (tezkor/oddiy buyurtmani ajratish uchun).
  List<OrderEntity>? _cache;
  final Map<String, List<ChatMessageEntity>> _chats = {};

  List<OrderEntity> get _orders => _cache ??= StaticMode.enabled ? OrdersStaticData.orders() : <OrderEntity>[];

  OrderEntity _update(String number, OrderEntity Function(OrderEntity) change) {
    final index = _orders.indexWhere((o) => o.number == number);
    if (index < 0) throw const ServerException('Buyurtma topilmadi', statusCode: 404);
    final updated = change(_orders[index]);
    _orders[index] = updated;
    return updated;
  }

  OrderEntity? _find(String number) {
    for (final o in _orders) {
      if (o.number == number) return o;
    }
    return null;
  }

  // ==================== API MAPPER ====================

  /// "JB-2481" → 2481.
  static int idOf(String number) {
    final id = int.tryParse(number.replaceAll(RegExp(r'\D'), ''));
    if (id == null) throw const ServerException('Buyurtma topilmadi', statusCode: 404);
    return id;
  }

  static OrderStatus _status(String? value) => switch (value) {
        'pending' => OrderStatus.newRequest,
        'accepted' || 'in_conversation' => OrderStatus.assigned,
        'on_the_way' => OrderStatus.started,
        'done' => OrderStatus.completed,
        _ => OrderStatus.cancelled,
      };

  static String _name(dynamic place) {
    final map = jsonMap(place);
    return jsonString(map['name_uz'] ?? map['name']);
  }

  /// "100000-200000" / "150 000 so'm" → 100000.
  static int _priceOf(Map<String, dynamic> json) {
    final servicePrice = jsonDoubleOrNull(jsonMap(json['service'])['price']);
    if (servicePrice != null && servicePrice > 0) return servicePrice.round();
    final range = jsonString(json['price_range']).replaceAll(' ', '');
    final match = RegExp(r'\d+').firstMatch(range);
    return match == null ? 0 : int.parse(match.group(0)!);
  }

  static OrderEntity fromJson(Map<String, dynamic> json, {bool quick = false}) {
    final id = jsonInt(json['id']);
    final status = _status(jsonStringOrNull(json['status']));
    final type = jsonString(json['type']).toLowerCase();
    final isQuick = quick || type.contains('tezkor') || type.contains('quick') || type.contains('urgent');
    final category = jsonMap(json['category']);
    final service = jsonMap(json['service']);
    final user = jsonMap(json['user']);
    final createdAt = jsonDate(json['created_at'])?.toLocal() ?? DateTime.now();
    final updatedAt = jsonDate(json['updated_at'])?.toLocal();
    final district = _name(json['district']);
    final region = _name(json['region']);
    final address = jsonString(json['address']);
    final reviews = jsonList(json['reviews']);
    final review = reviews.isEmpty ? const <String, dynamic>{} : jsonMap(reviews.first);
    int? secondsLeft;
    if (isQuick && status == OrderStatus.newRequest) {
      final elapsed = DateTime.now().difference(createdAt).inSeconds;
      secondsLeft = (AppConstants.quickOrderSeconds - elapsed).clamp(15, AppConstants.quickOrderSeconds).toInt();
    }
    return OrderEntity(
      number: 'JB-$id',
      status: status,
      isQuick: isQuick,
      kind: CatalogResolver.kindOf(category),
      serviceTitle: jsonStringOrNull(service['title']) ??
          jsonStringOrNull(category['title_uz']) ??
          jsonString(category['title']),
      price: _priceOf(json),
      finalPrice: jsonDoubleOrNull(json['final_price'])?.round(),
      clientName: jsonStringOrNull(user['full_name']) ?? 'Mijoz',
      clientPhone: jsonString(user['phone'] ?? json['additional_phone']),
      address: address.isNotEmpty ? address : district,
      fullAddress: [address, district, region].where((p) => p.isNotEmpty).join(', '),
      comment: jsonString(json['notes']),
      clientPhotos: jsonList(json['media']).length,
      createdAt: createdAt,
      scheduledAt: jsonDate(json['order_date'])?.toLocal(),
      startedAt: status == OrderStatus.started ? updatedAt : null,
      finishedAt: status == OrderStatus.completed ? updatedAt : null,
      secondsLeft: secondsLeft,
      rating: jsonIntOrNull(review['rating']),
      review: jsonStringOrNull(review['comment']),
    );
  }

  static ChatMessageEntity _message(Map<String, dynamic> json) => ChatMessageEntity(
        id: jsonString(json['id']),
        text: jsonString(json['text']),
        time: jsonDate(json['created_at'])?.toLocal() ?? DateTime.now(),
        mine: jsonBool(json['is_mine']),
      );

  /// Holatni o'zgartirib, yangilangan buyurtmani qaytaradi.
  Future<OrderEntity> _setStatus(String number, String status, {Map<String, dynamic> extra = const {}}) {
    final id = idOf(number);
    return dioGuard(() async {
      final response = await _dio.post(ApiConst.orderStatus(id), data: {'status': status, ...extra});
      ApiEnvelope.ensure(response.data);
      return _reload(number, fallbackStatus: _status(status));
    });
  }

  /// `GET /provider/orders/{id}` — bo'lmasa keshdagi nusxa yangi holat bilan.
  Future<OrderEntity> _reload(String number, {required OrderStatus fallbackStatus}) async {
    final cached = _find(number);
    try {
      final response = await _dio.get(ApiConst.order(idOf(number)));
      final data = ApiEnvelope.data(response.data);
      final map = jsonMap(data is Map && data.containsKey('order') ? data['order'] : data);
      final order = fromJson(map, quick: cached?.isQuick ?? false);
      _store(order);
      return order;
    } catch (_) {
      if (cached == null) rethrow;
      final now = DateTime.now();
      final order = cached.copyWith(
        status: fallbackStatus,
        startedAt: fallbackStatus == OrderStatus.started ? now : null,
        finishedAt: fallbackStatus == OrderStatus.completed ? now : null,
      );
      _store(order);
      return order;
    }
  }

  void _store(OrderEntity order) {
    final index = _orders.indexWhere((o) => o.number == order.number);
    if (index < 0) {
      _orders.add(order);
    } else {
      _orders[index] = order;
    }
  }

  /// "Sabab — izoh" → `cancel_reason` (≤ 40 belgi) va `cancel_comment`.
  static Map<String, dynamic> _cancelFields(String reason) {
    final parts = reason.split(' — ');
    final title = parts.first.trim();
    final comment = parts.length > 1 ? parts.sublist(1).join(' — ').trim() : '';
    return {
      'cancel_reason': title.length > 40 ? title.substring(0, 40) : (title.isEmpty ? 'other' : title),
      if (comment.isNotEmpty) 'cancel_comment': comment,
    };
  }

  // ==================== METODLAR ====================

  @override
  Future<List<OrderEntity>> getOrders() async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      return List.unmodifiable(_orders);
    }
    return dioGuard(() async {
      final responses = await Future.wait([
        _dio.get(ApiConst.orders, queryParameters: {'status': 'all', 'per_page': 50, 'page': 1}),
        // Tezkor arizalar (usta liniyada bo'lmasa bo'sh yoki xato bo'lishi mumkin).
        _dio.get(ApiConst.quickAvailable).then<Response<dynamic>?>((r) => r).catchError((_) => null),
      ]);
      final mine = ApiEnvelope.list(responses[0]!.data, 'orders');
      final quick = responses[1] == null ? const <Map<String, dynamic>>[] : ApiEnvelope.list(responses[1]!.data, 'orders');
      final byNumber = <String, OrderEntity>{};
      for (final json in quick) {
        final order = fromJson(json, quick: true);
        byNumber[order.number] = order;
      }
      for (final json in mine) {
        final order = fromJson(json, quick: byNumber['JB-${jsonInt(json['id'])}']?.isQuick ?? false);
        byNumber[order.number] = order;
      }
      final list = byNumber.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _cache = list;
      return List.unmodifiable(list);
    });
  }

  @override
  Future<OrderEntity> accept(String number) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      return _update(number, (o) => o.copyWith(status: OrderStatus.assigned));
    }
    final order = _find(number);
    if (order?.isQuick ?? false) {
      return dioGuard(() async {
        final response = await _dio.post(ApiConst.quickAccept(idOf(number)));
        ApiEnvelope.ensure(response.data);
        return _reload(number, fallbackStatus: OrderStatus.assigned);
      });
    }
    return _setStatus(number, 'accepted');
  }

  @override
  Future<OrderEntity> reject(String number, String reason) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      return _update(number, (o) => o.copyWith(status: OrderStatus.cancelled));
    }
    final order = _find(number);
    // Tezkor so'rov vaqti tugadi — server uni o'zi boshqa ustalarga o'tkazadi.
    if (reason == 'timeout' && order != null) {
      final expired = order.copyWith(status: OrderStatus.cancelled);
      _store(expired);
      return expired;
    }
    if (order != null && order.isQuick && order.status == OrderStatus.newRequest) {
      return dioGuard(() async {
        final response = await _dio.post(ApiConst.quickReject(idOf(number)));
        ApiEnvelope.ensure(response.data);
        final rejected = order.copyWith(status: OrderStatus.cancelled);
        _store(rejected);
        return rejected;
      });
    }
    final pending = order == null || order.status == OrderStatus.newRequest;
    return _setStatus(number, pending ? 'rejected' : 'canceled', extra: _cancelFields(reason));
  }

  @override
  Future<OrderEntity> start(String number) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(400);
      return _update(number, (o) => o.copyWith(status: OrderStatus.started, startedAt: DateTime.now()));
    }
    final order = _find(number);
    if (order?.isQuick ?? false) {
      return dioGuard(() async {
        final response = await _dio.post(ApiConst.quickStatus(idOf(number)), data: {'status': 'on_the_way'});
        ApiEnvelope.ensure(response.data);
        return _reload(number, fallbackStatus: OrderStatus.started);
      });
    }
    return _setStatus(number, 'on_the_way');
  }

  @override
  Future<OrderEntity> finish(
    String number, {
    required int amount,
    String? priceNote,
    String? comment,
  }) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(500);
      return _update(
        number,
        (o) => o.copyWith(
          status: OrderStatus.completed,
          finalPrice: amount,
          priceNote: priceNote,
          workComment: comment,
          finishedAt: DateTime.now(),
        ),
      );
    }
    // API: ish izohi va narx izohi uchun maydon yo'q — faqat yakuniy summa.
    final order = await _setStatus(
      number,
      'done',
      extra: {'final_price': amount, 'call_fee': 0},
    );
    final done = order.copyWith(finalPrice: amount, priceNote: priceNote, workComment: comment);
    _store(done);
    return done;
  }

  @override
  Future<List<ChatMessageEntity>> getChat(String number) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      return List.unmodifiable(_chats[number] ??= OrdersStaticData.chat(number));
    }
    final id = idOf(number);
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.orderMessages(id), queryParameters: {'per_page': 100, 'page': 1});
      final messages = [
        for (final json in ApiEnvelope.list(response.data, 'messages')) _message(json),
      ]..sort((a, b) => a.time.compareTo(b.time));
      _dio.post(ApiConst.orderMessagesRead(id)).ignore();
      return messages;
    });
  }

  @override
  Future<ChatMessageEntity> sendMessage(String number, String text) async {
    if (StaticMode.enabled) {
      final message = ChatMessageEntity(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}',
        text: text,
        time: DateTime.now(),
        mine: true,
      );
      (_chats[number] ??= OrdersStaticData.chat(number)).add(message);
      return message;
    }
    return dioGuard(() async {
      final response = await _dio.post(ApiConst.orderMessages(idOf(number)), data: {'text': text});
      final data = ApiEnvelope.dataMap(response.data);
      final json = data.containsKey('message') ? jsonMap(data['message']) : data;
      return _message({...json, 'is_mine': true});
    });
  }
}
