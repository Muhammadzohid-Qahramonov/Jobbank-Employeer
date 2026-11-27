import '../../../../src.dart';

abstract interface class AuthRemoteDataSource {
  /// Telefon raqamga SMS kod yuboradi. `true` — raqam ro'yxatdan o'tmagan
  /// (ro'yxatdan o'tish kodi yuborildi). [register] — darhol ro'yxatdan o'tish
  /// kodini so'rash.
  Future<bool> sendCode(String phone, {bool register = false});

  /// Kirish kodini tekshiradi va tokenni saqlaydi.
  Future<void> verifyCode(String phone, String code);

  /// Ro'yxatdan o'tish (SMS kod bilan) — tokenni saqlaydi.
  Future<void> submitRegistration(RegistrationEntity registration);

  /// Serverda tokenni bekor qilib, lokal sessiyani tozalaydi.
  Future<void> logout();

  /// Saqlangan token bormi.
  Future<bool> hasSession();
}

/// Mobil API (`/api/mobile/v1/auth/*`, Laravel Sanctum Bearer token).
///
/// * Kirish (E1.1–E1.2): `send-otp` → `login-otp` → `{user, token}`.
///   Raqam topilmasa (404) — avtomatik `send-code` (ro'yxatdan o'tish).
/// * Ro'yxatdan o'tish (E1.3–E1.9): `register` (`role = "1"`, SMS kod bilan).
/// * Chiqish: `POST /auth/logout`, so'ng lokal token o'chiriladi.
@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;
  final AuthTokenStore _tokens;
  final CatalogResolver _catalog;

  AuthRemoteDataSourceImpl(this._dio, this._tokens, this._catalog);

  /// API telefonni istalgan ko'rinishda qabul qiladi; bir xillik uchun
  /// `998XXXXXXXXX` yuboramiz.
  String _phone(String input) => PhoneUtils.to998(input);

  @override
  Future<bool> sendCode(String phone, {bool register = false}) async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      return register;
    }
    if (register) return _sendRegisterCode(phone);
    try {
      final response = await _dio.post(ApiConst.sendLoginOtp, data: {'phone': _phone(phone)});
      ApiEnvelope.ensure(response.data);
      return false;
    } on DioException catch (e) {
      // 404 — bu raqam bilan foydalanuvchi yo'q: ro'yxatdan o'tish kodini so'raymiz.
      if (e.response?.statusCode == 404) return _sendRegisterCode(phone);
      throw mapDioError(e);
    }
  }

  Future<bool> _sendRegisterCode(String phone) {
    return dioGuard(() async {
      final response = await _dio.post(ApiConst.sendRegisterCode, data: {'phone': _phone(phone)});
      ApiEnvelope.ensure(response.data);
      return true;
    });
  }

  @override
  Future<void> verifyCode(String phone, String code) async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      if (code.length != AppConstants.otpLength) {
        throw const ServerException("Kod noto'g'ri", statusCode: 422);
      }
      return;
    }
    await dioGuard(() async {
      final response = await _dio.post(
        ApiConst.loginOtp,
        data: {'phone': _phone(phone), 'code': code},
      );
      await _signIn(response.data);
    });
  }

  @override
  Future<void> submitRegistration(RegistrationEntity registration) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(800);
      return;
    }
    await dioGuard(() async {
      final kind = registration.specialties.isEmpty ? null : registration.specialties.first;
      final categoryId = kind == null ? null : await _catalog.categoryIdOf(kind);
      final regionId = await _catalog.tashkentId();
      final districtId =
          registration.districts.isEmpty ? null : await _catalog.districtIdOf(registration.districts.first);
      final response = await _dio.post(
        ApiConst.register,
        data: {
          'phone': _phone(registration.phone),
          'code': registration.smsCode,
          'full_name': registration.fullName.trim(),
          'role': AppConstants.providerRole,
          'experience': registration.years,
          if (categoryId != null) 'category_id': categoryId,
          if (regionId != null) 'region_id': regionId,
          if (districtId != null) 'district_id': districtId,
        },
      );
      await _signIn(response.data);
      // API: ish jadvali va bir nechta tuman uchun endpoint hali yo'q —
      // ular lokal sozlamalarda saqlanadi (WorkSettingsBloc).
    });
  }

  /// `{user: {role}, token}` — tokenni saqlaydi. Usta bo'lmagan akkauntga
  /// ruxsat bermaymiz.
  Future<void> _signIn(dynamic body) async {
    final data = ApiEnvelope.dataMap(body);
    final token = jsonStringOrNull(data['token']);
    if (token == null) throw const ServerException("Serverdan token kelmadi");
    final role = jsonString(jsonMap(data['user'])['role']);
    if (role.isNotEmpty && role != AppConstants.providerRole) {
      throw const ServerException("Bu raqam mijoz akkauntiga tegishli. Usta sifatida boshqa raqam bilan kiring.");
    }
    await _tokens.save(token);
  }

  @override
  Future<void> logout() async {
    if (!StaticMode.enabled && await _tokens.hasToken()) {
      // Internet bo'lmasa ham chiqish to'xtamasligi kerak — xato e'tiborsiz.
      try {
        await _dio.post(ApiConst.logout).timeout(const Duration(seconds: 8));
      } catch (_) {}
    }
    await _tokens.clear();
  }

  @override
  Future<bool> hasSession() async => StaticMode.enabled ? false : _tokens.hasToken();
}
