import '../../../../src2.dart';
import '../../../../src.dart';

@lazySingleton
class GetSavedLanguageUseCase extends BaseUseCase<String, NoParams> {
  final SettingsRepository _repository;

  GetSavedLanguageUseCase(this._repository);

  @override
  Future<Either<Failure, String>> call(NoParams params) {
    return _repository.getLanguage();
  }
}
