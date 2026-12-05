import 'dart:async';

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

  /// [files] — qurilmadagi rasmlar: bo'lsa multipart `text` + `files[]` (≤ 5).
  Future<ChatMessageEntity> sendMessage(
    String number,
    String text, {
    String? clientId,
    List<String> files = const [],
  });

  Future<List<ChatThreadEntity>> getChats();

  /// `DELETE /user/chats/{order_id}` — yangi xabar kelguncha yashiriladi.
  Future<void> deleteChat(String number);

  /// Real vaqt: `private-order.{id}` → `message.sent`, `messages.read`
  /// (mijoz o'qigani). Hodisa nomi qaytadi — ekran ro'yxatni qayta oladi.
  Stream<String> watchChat(String number);

  /// Suhbatlar ro'yxati uchun: `private-user.{id}` → `chat.updated`,
  /// `message.sent` va [numbers] suhbatlarining `private-order.{id}` →
  /// `message.sent`, `messages.read`.
  Stream<String> watchChats(Iterable<String> numbers);

  /// Buyurtmalar: `private-provider.{user_id}` → `order.offered`,
  /// `order.taken`, `order.updated`.
  Stream<String> watchOrders();

  /// Pusher uzilib qayta ulandi — o'tkazib yuborilgan hodisalar o'rniga
  /// ma'lumot bir marta qayta olinadi.
  Stream<void> watchReconnected();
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
/// Rad etish / bekor qilish sabablari — `public/cancel-reasons` kodlari
/// (`too_far`, `wont_do`, `no_tools`, `client_no_answer`, `client_asked`,
/// `wrong_address`, `no_parts`, `other`).
///
/// Holatlar: `pending` → yangi so'rov, `accepted` / `in_conversation` →
/// qabul qilindi, `on_the_way` → ish boshlandi, `done` → tugallandi,
/// `rejected` / `canceled` → bekor qilingan.
@LazySingleton(as: OrdersRemoteDataSource)
class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  final Dio _dio;
  final RealtimeClient _realtime;

  OrdersRemoteDataSourceImpl(this._dio, this._realtime);

  /// Mijoz o'qigan oxirgi xabar ID si (buyurtma raqami bo'yicha): chat
  /// ochilganda (`is_read`) va `messages.read` hodisasidan. Ro'yxatdagi ✓✓
  /// shundan ham olinadi — `last_message.is_read` kechiksa ham to'g'ri.
  final Map<String, int> _readUpTo = {};

  /// Usta chatda ko'rgan oxirgi xabar ID si (buyurtma raqami bo'yicha).
  /// `GET /user/chats` dagi `unread_count` o'qishdan keyin ham bir muddat
  /// eski bo'lib kelsa — oxirgi xabar shu ID dan katta bo'lmaguncha 0.
  final Map<String, int> _seenUpTo = {};

  /// Ko'rilgan oxirgi xabar vaqti (server vaqti) — ID raqam bo'lmasa zaxira.
  final Map<String, DateTime> _seenAt = {};

  /// Suhbatdagi mijoz (`peer.id`) — `messages.read` ni kim o'qiganini bilish uchun.
  final Map<String, int> _peerOf = {};

  /// Ustaning `users.id` si (`private-user.{id}` kanali uchun).
  int? _myUserId;

  /// Statik rejimda o'zgarishlar sessiya davomida saqlanadi; API rejimida —
  /// oxirgi yuklangan ro'yxat (tezkor/oddiy buyurtmani ajratish uchun).
  List<OrderEntity>? _cache;

  /// Obunasi yo'q ustada tezkor ro'yxat vaqtincha so'ralmaydi.
  DateTime? _quickPausedUntil;

  /// Usta rad etgan / muddati o'tgan / boshqa usta olgan tezkor takliflar
  /// (raqam → qachon). Server ularni `available` da bir muddat qaytarib
  /// turishi mumkin — ro'yxatga qayta chiqmaydi (15 daqiqa).
  final Map<String, DateTime> _dismissedQuick = {};

  void _dismiss(String number) {
    final now = DateTime.now();
    _dismissedQuick.removeWhere((_, at) => now.difference(at) > const Duration(minutes: 15));
    _dismissedQuick[number] = now;
  }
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

  /// `price` → `service.price` → "100000-200000" dagi birinchi son.
  static int _priceOf(Map<String, dynamic> json) {
    final price = jsonDoubleOrNull(json['price']);
    if (price != null && price > 0) return price.round();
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
      // Server hisoblagan qolgan vaqt (`seconds_left` / `expires_at`).
      final expiresAt = jsonDate(json['expires_at'])?.toLocal();
      secondsLeft = jsonIntOrNull(json['seconds_left']) ??
          (expiresAt != null
              ? expiresAt.difference(DateTime.now()).inSeconds
              : AppConstants.quickOrderSeconds - DateTime.now().difference(createdAt).inSeconds);
      if (secondsLeft < 0) secondsLeft = 0;
    }
    // Muddat qurilma soati bo'yicha (server soati farq qilishi mumkin):
    // `seconds_left` kelgan paytdan sanaladi.
    final expiresAt = secondsLeft == null ? null : DateTime.now().add(Duration(seconds: secondsLeft));
    var lat = jsonDoubleOrNull(json['lat']);
    var lng = jsonDoubleOrNull(json['lng']);
    if (lat != null && lng != null) {
      // O'zbekiston: kenglik ~37–46, uzunlik ~55–74. Teskari yuborilgan
      // koordinatani almashtiramiz; (0, 0) va diapazondan tashqarisi — yo'q.
      if (lat > 50 && lng < 50) (lat, lng) = (lng, lat);
      if ((lat == 0 && lng == 0) || lat.abs() > 90 || lng.abs() > 180) lat = lng = null;
    }
    final flat = [
      if (jsonStringOrNull(json['apartment']) case final a?) '$a-xonadon',
      if (jsonStringOrNull(json['entrance']) case final e?) '$e-podyezd',
      if (jsonStringOrNull(json['floor']) case final f?) '$f-qavat',
    ].join(', ');
    return OrderEntity(
      number: jsonStringOrNull(json['number']) ?? 'JB-$id',
      status: status,
      isQuick: isQuick,
      kind: CatalogResolver.kindOf(category),
      serviceTitle: jsonStringOrNull(service['title']) ??
          jsonStringOrNull(json['title']) ??
          jsonStringOrNull(category['title_uz']) ??
          jsonString(category['title']),
      quantity: jsonInt(json['quantity'], 1) < 1 ? 1 : jsonInt(json['quantity'], 1),
      price: _priceOf(json),
      finalPrice: jsonDoubleOrNull(json['final_price'])?.round(),
      // Buyurtmada kiritilgan ism (`client_name`), bo'lmasa akkaunt ismi.
      clientName: jsonStringOrNull(json['client_name']) ?? jsonStringOrNull(user['full_name']) ?? 'Mijoz',
      clientAvatar: _avatar(user['avatar']),
      // Qabul qilinmaguncha `phone` = null, `phone_masked` = "+998 90 *** ** 21".
      clientPhone: jsonStringOrNull(user['phone']) ??
          jsonStringOrNull(user['phone_masked']) ??
          jsonString(json['additional_phone']),
      address: address.isNotEmpty ? address : district,
      fullAddress: [address, flat, district, region].where((p) => p.isNotEmpty).join(', '),
      location: lat != null && lng != null ? GeoPoint(lat, lng) : null,
      distanceKm: jsonDoubleOrNull(json['distance_km']),
      comment: jsonString(json['notes']),
      // `media[] {id, url, thumb_url, source: client|provider_result}`.
      clientPhotos: jsonList(json['media']).where((m) {
        final source = jsonStringOrNull(jsonMap(m)['source']);
        return source == null || source == 'client';
      }).length,
      createdAt: createdAt,
      scheduledAt: jsonDate(json['order_date'])?.toLocal(),
      startedAt: jsonDate(json['started_at'])?.toLocal() ?? (status == OrderStatus.started ? updatedAt : null),
      finishedAt: jsonDate(json['completed_at'])?.toLocal() ?? (status == OrderStatus.completed ? updatedAt : null),
      priceNote: jsonStringOrNull(json['price_note']),
      workComment: jsonStringOrNull(json['work_comment']),
      secondsLeft: secondsLeft,
      expiresAt: expiresAt,
      rating: jsonIntOrNull(review['rating']),
      review: jsonStringOrNull(review['comment']),
    );
  }

  static ChatMessageEntity _message(Map<String, dynamic> json) => ChatMessageEntity(
        id: jsonString(json['id']),
        text: jsonString(json['text']),
        time: jsonDate(json['created_at'])?.toLocal() ?? DateTime.now(),
        mine: jsonBool(json['is_mine']),
        // Qabul qiluvchi o'qigan: `is_read` yoki `read_at`.
        read: jsonBool(json['is_read']) || json['read_at'] != null,
        clientId: jsonStringOrNull(json['client_id']),
        attachments: _attachments(json['files'] ?? json['attachments']),
      );

  /// `files[]`: `{url | path, type: image|video, thumbnail_url}` yoki
  /// shunchaki URL qatori (mijoz ilovasi bilan bir xil format).
  static List<ChatAttachment> _attachments(dynamic raw) {
    String? url(dynamic value) {
      final path = jsonStringOrNull(value)?.trim();
      return path == null || path.isEmpty ? null : ApiConst.imageUrl(path);
    }

    final result = <ChatAttachment>[];
    for (final item in jsonList(raw)) {
      if (item is String) {
        final path = url(item);
        if (path != null) result.add(ChatAttachment(path: path));
        continue;
      }
      final file = jsonMap(item);
      final path = url(file['url'] ?? file['path'] ?? file['file_url']);
      if (path == null) continue;
      result.add(ChatAttachment(
        path: path,
        isVideo: jsonString(file['type']) == 'video' || jsonString(file['mime_type']).startsWith('video/'),
        thumbnail: url(file['thumbnail_url']),
      ));
    }
    return result;
  }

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

  /// "Sabab — izoh" → `cancel_reason` (`GET /public/cancel-reasons` kodi) va
  /// `cancel_comment`. Izoh majburiy kodlarda (`other`, `no_parts`) izoh
  /// bo'lmasa — sabab matni yuboriladi.
  static Map<String, dynamic> _cancelFields(String reason) {
    final parts = reason.split(' — ');
    final title = parts.first.trim();
    var comment = parts.length > 1 ? parts.sublist(1).join(' — ').trim() : '';
    final code = _reasonCode(title);
    // `other` va `no_parts` da izoh majburiy (`comment_required`).
    if (comment.isEmpty && (code == 'other' || code == 'no_parts')) comment = title;
    return {
      'cancel_reason': code,
      if (comment.isNotEmpty) 'cancel_comment': comment,
    };
  }

  /// Ilovadagi sabab matni (joriy tilda) → server kodi.
  static String _reasonCode(String title) {
    // Tezkor taymer tugaganda bloc `timeout` yuboradi (tizim kodi).
    if (title == 'timeout') return 'timeout';
    final s = AppStrings(AppLocale.current);
    final codes = {
      s.reasonTooFar: 'too_far',
      s.reasonBusy: 'busy',
      s.reasonNotMyJob: 'wont_do',
      s.reasonNoTools: 'no_tools',
      s.cancelClientNoAnswer: 'client_no_answer',
      s.cancelClientAsked: 'client_asked',
      s.cancelWrongAddress: 'wrong_address',
      s.cancelNoParts: 'no_parts',
    };
    return codes[title] ?? 'other';
  }

  // ==================== METODLAR ====================

  @override
  Future<List<OrderEntity>> getOrders() async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      return List.unmodifiable(_orders);
    }
    return dioGuard(() async {
      final skipQuick = _quickPausedUntil?.isAfter(DateTime.now()) ?? false;
      final responses = await Future.wait([
        _dio.get(ApiConst.orders, queryParameters: {'status': 'all', 'per_page': 50, 'page': 1, 'format': 'items'}),
        // Tezkor arizalar (usta liniyada bo'lmasa bo'sh yoki xato bo'lishi mumkin).
        if (!skipQuick)
          _dio
              .get(ApiConst.quickAvailable, queryParameters: {'format': 'items'})
              .then<Response<dynamic>?>((r) => r)
              .catchError((_) => null),
      ]);
      final mine = ApiEnvelope.list(responses[0]!.data, 'items');
      final quickResponse = responses.length > 1 ? responses[1] : null;
      final quick = quickResponse == null
          ? const <Map<String, dynamic>>[]
          : ApiEnvelope.list(quickResponse.data, 'items');
      if (quickResponse != null) {
        // Obuna yo'q (`data.subscription_required`) — tezkor ro'yxat 5 daqiqa so'ralmaydi.
        final required = jsonBool(jsonMap(jsonMap(quickResponse.data)['data'])['subscription_required']) ||
            jsonBool(jsonMap(jsonMap(quickResponse.data)['meta'])['subscription_required']);
        _quickPausedUntil = required ? DateTime.now().add(const Duration(minutes: 5)) : null;
      }
      final byNumber = <String, OrderEntity>{};
      final now = DateTime.now();
      _dismissedQuick.removeWhere((_, at) => now.difference(at) > const Duration(minutes: 15));
      for (final json in quick) {
        final order = fromJson(json, quick: true);
        // Muddati o'tgan (`seconds_left = 0`) yoki usta allaqachon rad etgan /
        // muddati tugagan taklif ko'rsatilmaydi: qabul qilib bo'lmaydi (410).
        if (order.status == OrderStatus.newRequest &&
            ((order.secondsLeft ?? 1) <= 0 || _dismissedQuick.containsKey(order.number))) {
          continue;
        }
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
        try {
          final response = await _dio.post(ApiConst.quickAccept(idOf(number)));
          ApiEnvelope.ensure(response.data);
        } on DioException catch (e) {
          // `410 offer_expired | offer_declined` — muddat (60 + 3 s) o'tgan yoki
          // rad etilgan: taklif ro'yxatdan olib tashlanadi.
          if (e.response?.statusCode == 410) {
            _dismiss(number);
            _store(order!.copyWith(status: OrderStatus.cancelled));
          }
          rethrow;
        }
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
    // Tezkor so'rov vaqti tugadi: ro'yxatdan darhol olib tashlanadi va
    // serverga `cancel_reason=timeout` yuboriladi — ariza kutmasdan boshqa
    // ustalarga o'tadi. Javob kutilmaydi (muddat o'tgani uchun 410 ham bo'lishi mumkin).
    if (reason == 'timeout' && order != null) {
      if (order.isQuick && order.status == OrderStatus.newRequest) {
        _dismiss(number);
        unawaited(
          _dio.post(ApiConst.quickReject(idOf(number)), data: {'cancel_reason': 'timeout'}).then<void>(
                (_) {},
                onError: (_) {},
              ),
        );
      }
      final expired = order.copyWith(status: OrderStatus.cancelled);
      _store(expired);
      return expired;
    }
    if (order != null && order.isQuick && order.status == OrderStatus.newRequest) {
      return dioGuard(() async {
        final response = await _dio.post(ApiConst.quickReject(idOf(number)), data: _cancelFields(reason));
        ApiEnvelope.ensure(response.data);
        _dismiss(number);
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
        final id = idOf(number);
        Future<void> set(String status) async {
          final response = await _dio.post(ApiConst.quickStatus(id), data: {'status': status});
          ApiEnvelope.ensure(response.data);
        }

        try {
          await set('on_the_way');
        } on DioException catch (e) {
          // Tezkor holatlarning bosqich cheklovi bor (`in_conversation` dan
          // keyin): server rad etsa — avval `in_conversation`, so'ng yana.
          final code = e.response?.statusCode;
          if (code != 422 && code != 400) rethrow;
          await set('in_conversation');
          await set('on_the_way');
        }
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
    final order = await _setStatus(
      number,
      'done',
      extra: {
        'final_price': amount,
        'call_fee': 0,
        if ((comment ?? '').trim().isNotEmpty) 'work_comment': comment!.trim(),
        if ((priceNote ?? '').trim().isNotEmpty) 'price_note': priceNote!.trim(),
      },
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
      final raw = ApiEnvelope.list(response.data, 'messages');
      var maxId = _seenUpTo[number] ?? -1;
      var maxAt = _seenAt[number];
      var fromPeer = false;
      for (final json in raw) {
        final messageId = jsonIntOrNull(json['id']);
        if (messageId != null && messageId > maxId) maxId = messageId;
        final at = jsonDate(json['created_at'])?.toUtc();
        if (at != null && (maxAt == null || at.isAfter(maxAt))) maxAt = at;
        if (!jsonBool(json['is_mine'])) {
          fromPeer = true;
          continue;
        }
        // O'z xabarimiz — `sender_id` bizning `users.id`.
        _myUserId ??= jsonIntOrNull(json['sender_id']);
        if (messageId != null && (jsonBool(json['is_read']) || json['read_at'] != null)) {
          _markRead(number, messageId);
        }
      }
      if (maxId >= 0) _seenUpTo[number] = maxId;
      if (maxAt != null) _seenAt[number] = maxAt;
      final messages = [for (final json in raw) _message(json)]..sort((a, b) => a.time.compareTo(b.time));
      // "O'qildi" javobi kutiladi (avval fonda yuborilardi): keyingi
      // `GET /user/chats` da `unread_count` allaqachon 0 bo'ladi.
      if (fromPeer) {
        try {
          final read = await _dio.post(ApiConst.orderMessagesRead(id));
          if (kDebugMode) debugPrint('[chat-unread] $number o\'qildi: ${read.statusCode} ${read.data}');
        } catch (e) {
          if (kDebugMode) debugPrint('[chat-unread] $number o\'qildi XATO: $e');
        }
      }
      return messages;
    });
  }

  @override
  Future<ChatMessageEntity> sendMessage(
    String number,
    String text, {
    String? clientId,
    List<String> files = const [],
  }) async {
    if (StaticMode.enabled) {
      final message = ChatMessageEntity(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}',
        text: text,
        time: DateTime.now(),
        mine: true,
        attachments: [for (final f in files) ChatAttachment(path: f)],
      );
      (_chats[number] ??= OrdersStaticData.chat(number)).add(message);
      return message;
    }
    return dioGuard(() async {
      final Object body;
      if (files.isEmpty) {
        body = {'text': text, if (clientId != null) 'client_id': clientId};
      } else {
        // Mijoz ilovasi bilan bir xil: multipart `text` + `files[]` + `client_id`.
        body = FormData.fromMap({
          if (text.trim().isNotEmpty) 'text': text.trim(),
          if (clientId != null) 'client_id': clientId,
          'files': [
            for (final f in files.take(5)) await MultipartFile.fromFile(f, filename: f.split('/').last),
          ],
        }, ListFormat.multiCompatible);
      }
      final response = await _dio.post(ApiConst.orderMessages(idOf(number)), data: body);
      final data = ApiEnvelope.dataMap(response.data);
      final json = data.containsKey('message') ? jsonMap(data['message']) : data;
      return _message({...json, 'is_mine': true});
    });
  }

  /// `GET /user/chats` — `{order_id, order, peer, last_message, unread_count}`.
  @override
  Future<List<ChatThreadEntity>> getChats() async {
    if (StaticMode.enabled) {
      await StaticMode.delay(300);
      final threads = <ChatThreadEntity>[];
      for (final order in _orders) {
        if (order.status != OrderStatus.assigned && order.status != OrderStatus.started) continue;
        final messages = (_chats[order.number] ??= OrdersStaticData.chat(order.number))
            .where((m) => !m.isSystem)
            .toList();
        if (messages.isEmpty) continue;
        final last = messages.last;
        threads.add(ChatThreadEntity(
          orderNumber: order.number,
          clientName: order.clientName,
          serviceTitle: order.serviceTitle,
          lastMessage: last.text,
          lastFromMe: last.mine,
          lastAt: last.time,
          unread: last.mine ? 0 : 1,
        ));
      }
      return threads;
    }
    return dioGuard(() async {
      final response = await _dio.get(ApiConst.chats);
      final body = jsonMap(response.data);
      final data = body['data'];
      final list = data is List
          ? data
          : jsonList(jsonMap(data)['chats'] ?? jsonMap(data)['threads'] ?? jsonMap(data)['items']);
      return [for (final item in list) _thread(jsonMap(item))]..sort((a, b) => b.lastAt.compareTo(a.lastAt));
    });
  }

  /// `ui-avatars.com` — server yasagan standart rasm, bosh harflar afzal.
  static String? _avatar(dynamic value) {
    final url = jsonStringOrNull(value);
    if (url == null || url.isEmpty || url.contains('ui-avatars.com')) return null;
    return ApiConst.imageUrl(url);
  }

  ChatThreadEntity _thread(Map<String, dynamic> json) {
    final order = jsonMap(json['order']);
    final orderId = jsonInt(json['order_id'] ?? order['id']);
    final peer = jsonMap(json['peer'] ?? json['user'] ?? json['client']);
    final last = jsonMap(json['last_message']);
    final service = jsonMap(json['service'] ?? order['service']);
    final files = jsonList(last['files']);
    final text = jsonString(last['text']);
    final number = jsonStringOrNull(order['number']) ?? 'JB-$orderId';
    final peerId = jsonIntOrNull(peer['id']);
    if (peerId != null) _peerOf[number] = peerId;
    final lastId = jsonIntOrNull(last['id']);
    final lastAt = jsonDate(last['created_at'] ?? json['updated_at']);
    final seenAt = _seenAt[number];
    // Chatda ko'rilgan xabargacha — o'qilgan (server soni kechiksa ham).
    final seen = (lastId != null && (_seenUpTo[number] ?? -1) >= lastId) ||
        (seenAt != null && lastAt != null && !lastAt.toUtc().isAfter(seenAt));
    final serverUnread = jsonInt(json['unread_count']);
    if (kDebugMode && serverUnread > 0) {
      debugPrint('[chat-unread] $number: server unread_count=$serverUnread, last_message.id=${last['id']}, '
          'ko\'rilgan=${_seenUpTo[number]} / $seenAt → ${seen ? 0 : serverUnread}');
    }
    return ChatThreadEntity(
      orderNumber: number,
      clientName: jsonStringOrNull(peer['full_name']) ?? jsonStringOrNull(peer['name']) ?? 'Mijoz',
      clientAvatar: _avatar(peer['avatar']),
      clientId: jsonIntOrNull(peer['id']),
      serviceTitle: jsonString(service['title'] ?? service['title_uz'] ?? json['title']),
      lastMessage: text,
      lastHasMedia: text.isEmpty && files.isNotEmpty,
      lastFromMe: jsonBool(last['is_mine']),
      lastRead: jsonBool(last['is_read']) ||
          last['read_at'] != null ||
          (lastId != null && (_readUpTo[number] ?? -1) >= lastId),
      lastAt: jsonDate(last['created_at'] ?? json['updated_at'])?.toLocal() ?? DateTime.now(),
      unread: seen ? 0 : serverUnread,
    );
  }

  void _markRead(String number, int messageId) {
    final current = _readUpTo[number];
    if (current == null || messageId > current) _readUpTo[number] = messageId;
  }

  /// `messages.read {order_id, reader_id, read_at, last_read_message_id}` —
  /// mijoz o'qigan bo'lsa belgilaydi va `true` qaytaradi (o'zimiz o'qiganimiz
  /// — `false`).
  bool _onRead(String number, Map<String, dynamic> data) {
    final reader = jsonIntOrNull(data['reader_id']);
    final peer = _peerOf[number];
    final me = _myUserId;
    final byPeer = peer != null && reader != null
        ? reader == peer
        : me != null && reader != null && reader != me;
    if (!byPeer) return false;
    final last = jsonIntOrNull(data['last_read_message_id']);
    if (last != null) _markRead(number, last);
    return true;
  }

  Stream<String> _orderEvents(String number) {
    final id = int.tryParse(number.replaceAll(RegExp(r'\D'), ''));
    if (id == null) return const Stream.empty();
    return _realtime
        .privateEvents('private-order.$id', const ['message.sent', 'messages.read'])
        .where((e) => e.event != 'messages.read' || _onRead(number, e.data))
        .map((e) => e.event);
  }

  @override
  Stream<String> watchChat(String number) {
    if (StaticMode.enabled) return const Stream.empty();
    return _orderEvents(number);
  }

  @override
  Stream<String> watchChats(Iterable<String> numbers) {
    if (StaticMode.enabled) return const Stream.empty();
    final user = Stream.fromFuture(_myId()).asyncExpand(
      (me) => me == null
          ? const Stream<String>.empty()
          : _realtime
              .privateEvents('private-user.$me', const ['chat.updated', 'message.sent'])
              .map((e) => e.event),
    );
    return MergeStream([user, for (final number in numbers) _orderEvents(number)]);
  }

  @override
  Stream<void> watchReconnected() => StaticMode.enabled ? const Stream.empty() : _realtime.reconnected;

  @override
  Stream<String> watchOrders() {
    if (StaticMode.enabled) return const Stream.empty();
    return Stream.fromFuture(_myId()).asyncExpand(
      (me) => me == null
          ? const Stream<String>.empty()
          : _realtime
              .privateEvents('private-provider.$me', const ['order.offered', 'order.taken', 'order.updated'])
              .map((e) => e.event),
    );
  }

  /// Ustaning `users.id` si: `websocket/config` (`channels.provider`), chat
  /// xabarlaridagi `sender_id` (o'zimizniki) yoki `GET /provider/profile`.
  Future<int?> _myId() async {
    final known = _myUserId;
    if (known != null) return known;
    final fromConfig = await _realtime.myUserId();
    if (fromConfig != null) return _myUserId = fromConfig;
    try {
      final response = await _dio.get(ApiConst.profile);
      final data = ApiEnvelope.dataMap(response.data);
      final user = jsonMap(data['user']);
      final profile = jsonMap(data['profile'] ?? data['user'] ?? data);
      return _myUserId ??= jsonIntOrNull(user['id']) ??
          jsonIntOrNull(profile['user_id']) ??
          jsonIntOrNull(data['user_id']) ??
          jsonIntOrNull(profile['id']);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> deleteChat(String number) async {
    if (StaticMode.enabled) return StaticMode.delay(200);
    await dioGuard(() async {
      final response = await _dio.delete(ApiConst.chat(idOf(number)));
      ApiEnvelope.ensure(response.data);
    });
  }
}
