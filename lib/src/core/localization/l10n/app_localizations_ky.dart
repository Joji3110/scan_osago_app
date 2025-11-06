// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kirghiz Kyrgyz (`ky`).
class AppLocalizationsKy extends AppLocalizations {
  AppLocalizationsKy([String locale = 'ky']) : super(locale);

  @override
  String get recognitionInProgress => 'Талдоо жүрүп жатат...';

  @override
  String numberRecognized(Object plate) {
    return 'Номер таанылды:';
  }

  @override
  String get osagoChecking => 'ОСАГОнун текшерилиши...';

  @override
  String get osagoExists => 'ОСАГО бар';

  @override
  String get osagoNotExists => 'ОСАГО жок';

  @override
  String get error => 'Ката';

  @override
  String get networkError => 'Тор ката';

  @override
  String get retry => 'Кайталоо';

  @override
  String get scanPaused => 'Сканирование на паузе';

  @override
  String get plateNotFound => 'Номер не в кадре';

  @override
  String get cameraAccessRequired => 'Камерага жеткиликтүүлүк керек';

  @override
  String get cameraAccessExplanation =>
      'Номерлерди сканерлөө үчүн тиркеме сиздин камерага жеткиликтүүлүккө муктаж';

  @override
  String get goToSettings => 'Параметрлерге өтүү';
}
