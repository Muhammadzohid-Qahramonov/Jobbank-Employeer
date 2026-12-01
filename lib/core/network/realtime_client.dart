import 'dart:async';
import 'dart:convert';

import 'package:dart_pusher_channels/dart_pusher_channels.dart';

import '../../src.dart';

/// Kanal hodisasi: nomi va ma'lumoti.
typedef RealtimeEvent = ({String event, Map<String, dynamic> data});

/// Real vaqt ulanishi (Pusher) — mijoz ilovasi (Jobbank) bilan bir xil paket.
///
/// Sozlamalar `GET /websocket/config` dan: `pusher {key, cluster, forceTLS}`,
/// `channels.provider` (`provider.{user_id}` — ustaning `users.id` si).
/// Private kanallar `POST /broadcasting/auth` orqali Bearer token bilan
/// avtorizatsiya qilinadi. Ustaga kerakli kanallar:
/// * `private-provider.{user_id}` — `order.offered`, `order.taken`,
///   `order.updated`, `notification.created`;
/// * `private-user.{user_id}` — `chat.updated`, `message.sent`;
/// * `private-order.{order_id}` — `message.sent`, `messages.read`.
///
/// Bitta umumiy ulanish; bir kanalga bir nechta tinglovchi bo'lsa ham kanalga
/// bir marta obuna bo'linadi. Oxirgi tinglovchi ketganda ulanish uziladi.
@lazySingleton
class RealtimeClient {
  final Dio _dio;
  final AppConfigService _appConfig;
  final AuthTokenStore _tokens;

  RealtimeClient(this._dio, this._appConfig, this._tokens);

  PusherChannelsClient? _client;
  StreamSubscription<void>? _connectionSub;
  bool _connectedOnce = false;
  _Config? _config;
  final Map<String, _SharedChannel> _channels = {};

  /// Uzilib qayta ulanganda — o'tkazib yuborilgan hodisalar o'rniga
  /// ekranlar ma'lumotni bir marta qayta oladi.
  final StreamController<void> _reconnected = StreamController<void>.broadcast();

  Stream<void> get reconnected => _reconnected.stream;

  /// Ustaning `users.id` si (`channels.provider` → `provider.123`).
  Future<int?> myUserId() async => (await _loadConfig())?.userId;

  /// `channelName` (masalan `private-order.45`) dagi `eventNames` hodisalari.
  /// Sozlama yoki token bo'lmasa — oqim darhol yopiladi.
  Stream<RealtimeEvent> privateEvents(String channelName, List<String> eventNames) {
    final eventSubs = <StreamSubscription<ChannelReadEvent>>[];
    _SharedChannel? shared;
    var cancelled = false;

    late final StreamController<RealtimeEvent> controller;
    controller = StreamController<RealtimeEvent>(
      onListen: () async {
        if (StaticMode.enabled) {
          await controller.close();
          return;
        }
        final channel = await _acquire(channelName);
        if (channel == null) {
          await controller.close();
          return;
        }
        if (cancelled) {
          _release(channelName);
          return;
        }
        shared = channel;
        for (final name in eventNames) {
          eventSubs.add(channel.channel.bind(name).listen((event) {
            final data = _decode(event.data);
            if (data != null && !controller.isClosed) {
              controller.add((event: name, data: data));
            }
          }));
        }
      },
      onCancel: () async {
        cancelled = true;
        for (final sub in eventSubs) {
          await sub.cancel();
        }
        if (shared != null) _release(channelName);
      },
    );
    return controller.stream;
  }

  Future<_Config?> _loadConfig() async {
    final cached = _config;
    if (cached != null) return cached;
    if (StaticMode.enabled || !await _tokens.hasToken()) return null;
    try {
      final response = await _dio.get(ApiConst.websocketConfig).timeout(const Duration(seconds: 10));
      final data = ApiEnvelope.dataMap(response.data);
      final pusher = jsonMap(data['pusher'] ?? data);
      String? str(dynamic v) {
        final value = jsonStringOrNull(v)?.trim();
        return value == null || value.isEmpty ? null : value;
      }

      final key = str(pusher['key']);
      final cluster = str(pusher['cluster']);
      if (key != null && cluster != null) {
        final provider = str(jsonMap(data['channels'])['provider']);
        final auth = str(data['auth_endpoint'] ?? pusher['auth_endpoint']);
        return _config = _Config(
          key: key,
          cluster: cluster,
          forceTls: pusher['forceTLS'] != false && pusher['encrypted'] != false,
          authEndpoint: auth == null
              ? ApiConst.broadcastingAuth
              : (auth.startsWith('http') ? auth : '${ApiConst.baseUrl}$auth'),
          userId: provider == null ? null : int.tryParse(provider.replaceAll(RegExp(r'\D'), '')),
        );
      }
    } catch (_) {}
    // Zaxira: `public/app-config` → `realtime {key, cluster, auth_endpoint}`.
    final app = await _appConfig.load();
    if (!app.hasRealtime) return null;
    return _config = _Config(
      key: app.realtimeKey!,
      cluster: app.realtimeCluster!,
      forceTls: app.realtimeForceTls,
      authEndpoint: app.realtimeAuthEndpoint!,
      userId: null,
    );
  }

  Future<_SharedChannel?> _acquire(String channelName) async {
    final existing = _channels[channelName];
    if (existing != null) {
      existing.listeners++;
      return existing;
    }
    final config = await _loadConfig();
    final token = await _tokens.read();
    if (config == null || token == null || token.isEmpty) return null;
    // Kutish paytida boshqa tinglovchi ochgan bo'lishi mumkin.
    final again = _channels[channelName];
    if (again != null) {
      again.listeners++;
      return again;
    }
    final client = _connect(config);
    // Har obunaga yangi nusxa: avval `unsubscribe` qilingan (keshdagi)
    // kanal `subscribeIfNotUnsubscribed` da qayta obuna bo'lmaydi.
    final channel = client.privateChannel(
      channelName,
      forceCreateNewInstance: true,
      authorizationDelegate: EndpointAuthorizableChannelTokenAuthorizationDelegate.forPrivateChannel(
        authorizationEndpoint: Uri.parse(config.authEndpoint),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );
    final shared = _SharedChannel(channel);
    _channels[channelName] = shared;
    channel.subscribeIfNotUnsubscribed();
    return shared;
  }

  PusherChannelsClient _connect(_Config config) {
    final existing = _client;
    if (existing != null) return existing;
    final options = PusherChannelsOptions.fromCluster(
      scheme: config.forceTls ? 'wss' : 'ws',
      cluster: config.cluster,
      key: config.key,
      host: 'pusher.com',
      shouldSupplyMetadataQueries: true,
      metadata: PusherChannelsOptionsMetadata.byDefault(),
      port: config.forceTls ? 443 : 80,
    );
    late final PusherChannelsClient client;
    client = PusherChannelsClient.websocket(
      options: options,
      connectionErrorHandler: (exception, trace, refresh) {
        // Internet yo'qolsa — 3 soniyadan keyin qayta urinadi.
        Future<void>.delayed(const Duration(seconds: 3), () {
          if (identical(_client, client)) refresh();
        });
      },
    );
    _client = client;
    _connectedOnce = false;
    // Qayta ulanganda obunalar tiklanadi va ekranlarga xabar beriladi.
    _connectionSub = client.onConnectionEstablished.listen((_) {
      for (final shared in _channels.values) {
        shared.channel.subscribeIfNotUnsubscribed();
      }
      if (_connectedOnce) _reconnected.add(null);
      _connectedOnce = true;
    });
    unawaited(client.connect());
    return client;
  }

  void _release(String channelName) {
    final shared = _channels[channelName];
    if (shared == null) return;
    shared.listeners--;
    if (shared.listeners > 0) return;
    _channels.remove(channelName);
    shared.channel.unsubscribe();
    if (_channels.isNotEmpty) return;
    // Hech kim tinglamayapti — ulanish uziladi. Sozlama ham tozalanadi
    // (boshqa akkaunt bilan kirilsa, kanal ID si boshqa bo'ladi).
    _connectionSub?.cancel();
    _connectionSub = null;
    _client?.dispose();
    _client = null;
    _config = null;
  }

  static Map<String, dynamic>? _decode(dynamic data) {
    try {
      final value = data is String ? jsonDecode(data) : data;
      return value is Map ? Map<String, dynamic>.from(value) : null;
    } catch (_) {
      return null;
    }
  }
}

class _Config {
  final String key;
  final String cluster;
  final bool forceTls;
  final String authEndpoint;
  final int? userId;

  const _Config({
    required this.key,
    required this.cluster,
    required this.forceTls,
    required this.authEndpoint,
    required this.userId,
  });
}

class _SharedChannel {
  final PrivateChannel channel;
  int listeners = 1;

  _SharedChannel(this.channel);
}
