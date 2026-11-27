import '../../../../src.dart';

abstract interface class SettingsLocalDataSource {
  String? getLanguage();

  Future<void> saveLanguage(String code);

  String? getThemeMode();

  Future<void> saveThemeMode(String mode);
}

@LazySingleton(as: SettingsLocalDataSource)
class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  static const String _languageKey = 'app_language';
  static const String _themeKey = 'app_theme_mode';

  final SharedPreferencesService _prefs;

  SettingsLocalDataSourceImpl(this._prefs);

  @override
  String? getLanguage() => _prefs.getString(key: _languageKey);

  @override
  Future<void> saveLanguage(String code) async {
    final ok = await _prefs.setString(key: _languageKey, value: code);
    if (!ok) throw const CacheException();
  }

  @override
  String? getThemeMode() => _prefs.getString(key: _themeKey);

  @override
  Future<void> saveThemeMode(String mode) async {
    final ok = await _prefs.setString(key: _themeKey, value: mode);
    if (!ok) throw const CacheException();
  }

}
