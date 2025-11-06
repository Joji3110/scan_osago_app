// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get recognitionInProgress => 'Идет распознавание...';

  @override
  String numberRecognized(Object plate) {
    return 'Номер распознан: $plate';
  }

  @override
  String get osagoChecking => 'Проверка ОСАГО...';

  @override
  String get osagoExists => 'ОСАГО есть';

  @override
  String get osagoNotExists => 'ОСАГО нет';

  @override
  String get error => 'Ошибка';

  @override
  String get networkError => 'Ошибка сети';

  @override
  String get retry => 'Повторить';

  @override
  String get scanPaused => 'Сканирование на паузе';

  @override
  String get plateNotFound => 'Номер не в кадре';

  @override
  String get cameraAccessRequired => 'Доступ к камере необходим';

  @override
  String get cameraAccessExplanation =>
      'Чтобы сканировать номера, приложению нужен доступ к вашей камере';

  @override
  String get goToSettings => 'Перейти в настройки';
}
