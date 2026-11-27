part of 'language_bloc.dart';

class LanguageState extends Equatable {
  final String languageCode;

  const LanguageState({this.languageCode = AppLocale.uz});

  @override
  List<Object?> get props => [languageCode];
}
