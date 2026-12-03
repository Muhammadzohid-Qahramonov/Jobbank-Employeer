import '../../../../src.dart';

abstract interface class AuthRemoteDataSource {
  /// Telefon raqamga SMS kod yuboradi. `true` — raqam ro'yxatdan o'tmagan
  /// (ro'yxatdan o'tish kodi yuborildi). [register] — darhol ro'yxatdan o'tish
  /// kodini so'rash.
  Future<bool> sendCode(String phone, {bool register = false});

  /// Kirish kodini tekshiradi va tokenni saqlaydi. [isNewUser] bo'lsa —
  /// ro'yxatdan o'tish kodini tekshirib, `register_token` qaytaradi.
  Future<String> verifyCode(String phone, String code, {bool isNewUser = false});

  /// Ro'yxatdan o'tish (SMS kod bilan) — tokenni saqlaydi.
  Future<void> submitRegistration(RegistrationEntity registration);

  /// Serverda tokenni bekor qilib, lokal sessiyani tozalaydi.
  Future<void> logout();

  /// Saqlangan token bormi.
  Future<bool> hasSession();

  /// Akkauntni o'chirish uchun SMS kod.
  Future<void> sendDeleteAccountCode();

  /// SMS kod bilan akkauntni o'chirish (faol buyurtma bo'lsa — 409).
  Future<void> deleteAccount(String code);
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
  final PushService _push;

  AuthRemoteDataSourceImpl(this._dio, this._tokens, this._catalog, this._push);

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
  Future<String> verifyCode(String phone, String code, {bool isNewUser = false}) async {
    if (StaticMode.enabled) {
      await StaticMode.delay();
      if (code.length != AppConstants.otpLength) {
        throw const ServerException("Kod noto'g'ri", statusCode: 422);
      }
      return code;
    }
    if (isNewUser) {
      // `POST /auth/verify-code` → `register_token` (60 daqiqa, bir martalik).
      return dioGuard(() async {
        final response = await _dio.post(ApiConst.verifyCode, data: {'phone': _phone(phone), 'code': code});
        final token = jsonStringOrNull(ApiEnvelope.dataMap(response.data)['register_token']);
        if (token == null) throw const ServerException("Kod noto'g'ri");
        return token;
      });
    }
    return dioGuard(() async {
      final response = await _dio.post(
        ApiConst.loginOtp,
        data: {'phone': _phone(phone), 'code': code},
      );
      await _signIn(response.data);
      return '';
    });
  }

  @override
  Future<void> submitRegistration(RegistrationEntity registration) async {
    if (StaticMode.enabled) {
      await StaticMode.delay(800);
      return;
    }
    if (registration.smsCode.isEmpty) {
      // `verify-code` tokeni yo'qolgan — qaytadan kod so'rash kerak.
      throw ServerException(AppStrings(AppLocale.current).registerTokenMissing, statusCode: 422);
    }
    await dioGuard(() async {
      final categoryIds = await _catalog.categoryIdsOf(registration.specialties);
      final regionId = await _catalog.tashkentId();
      final districtIds = await _catalog.districtIdsOf(registration.districts);
      final response = await _dio.post(
        ApiConst.register,
        data: {
          'phone': _phone(registration.phone),
          // `verify-code` dan olingan `register_token` (bir martalik).
          'register_token': registration.smsCode,
          'full_name': registration.fullName.trim(),
          'role': AppConstants.providerRole,
          'experience': registration.years,
          if (categoryIds.isNotEmpty) 'category_ids': categoryIds,
          if (categoryIds.isNotEmpty) 'category_id': categoryIds.first,
          if (regionId != null) 'region_id': regionId,
          if (districtIds.isNotEmpty) 'district_ids': districtIds,
          if (districtIds.isNotEmpty) 'district_id': districtIds.first,
          'schedule': WorkRemoteDataSourceImpl.scheduleJson(
            WorkSettingsEntity(days: registration.days),
          ),
        },
      );
      await _signIn(response.data);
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
      // Push tokeni shu akkauntdan uziladi (`DELETE /auth/device-token`) —
      // Bearer token hali bor paytda.
      await _push.unregister();
      // Internet bo'lmasa ham chiqish to'xtamasligi kerak — xato e'tiborsiz.
      try {
        await _dio.post(ApiConst.logout).timeout(const Duration(seconds: 8));
      } catch (_) {}
    }
    await _tokens.clear();
  }

  @override
  Future<bool> hasSession() async => StaticMode.enabled ? false : _tokens.hasToken();

  @override
  Future<void> sendDeleteAccountCode() async {
    if (StaticMode.enabled) return StaticMode.delay();
    await dioGuard(() async {
      final response = await _dio.post(ApiConst.accountSendCode);
      ApiEnvelope.ensure(response.data);
    });
  }

  @override
  Future<void> deleteAccount(String code) async {
    if (StaticMode.enabled) return StaticMode.delay();
    await dioGuard(() async {
      final response = await _dio.delete(ApiConst.account, data: {'code': code});
      ApiEnvelope.ensure(response.data);
    });
    await _tokens.clear();
  }
}
