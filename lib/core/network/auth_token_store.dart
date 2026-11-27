import '../../src.dart';

/// Mobil API uchun Laravel Sanctum Bearer token.
///
/// Token `login-otp` / `register` javobidan olinadi, xavfsiz xotirada
/// (Keychain / EncryptedSharedPreferences) saqlanadi va [DioInterceptors]
/// har bir mobil API so'roviga `Authorization: Bearer <token>` qo'shadi.
/// Token muddatsiz; server 401 qaytarsa o'chiriladi.
@lazySingleton
class AuthTokenStore {
  static const String _key = 'auth_token';

  final SecureStorageService _storage;

  String? _token;
  bool _loaded = false;

  AuthTokenStore(this._storage);

  Future<String?> read() async {
    if (!_loaded) {
      try {
        _token = await _storage.read(_key);
      } catch (_) {
        _token = null;
      }
      _loaded = true;
    }
    return _token;
  }

  Future<bool> hasToken() async => (await read())?.isNotEmpty ?? false;

  Future<void> save(String token) async {
    _token = token;
    _loaded = true;
    await _storage.write(key: _key, value: token);
  }

  Future<void> clear() async {
    _token = null;
    _loaded = true;
    try {
      await _storage.delete(_key);
    } catch (_) {}
  }
}
