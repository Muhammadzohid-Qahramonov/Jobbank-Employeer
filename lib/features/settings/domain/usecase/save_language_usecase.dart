import '../../../../src2.dart';
import '../../../../src.dart';

/// Parametr — til kodi: 'uz' | 'ru' | 'en'.
@lazySingleton
class SaveLanguageUseCase extends BaseUseCase<Unit, String> {
  final SettingsRepository _repository;

  SaveLanguageUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(String params) {
    return _repository.saveLanguage(params);
  }
}
