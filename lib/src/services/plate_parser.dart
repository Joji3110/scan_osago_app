import 'package:flutter/foundation.dart';

import '../core/utils/plate_validator.dart';

class PlateParser {
  static const _digitReplacements = {
    'O': '0', 'Q': '0', 'D': '0',
    'I': '1', 'L': '1', 'T': '1',
    'Z': '2', 'S': '5', 'B': '8',
    'G': '9',
  };

  static const _letterReplacements = {
    '0': 'O', '1': 'I', '2': 'Z',
    '5': 'S', '8': 'B', '6': 'G',
    '4': 'A', '9': 'G',
  };

  String? parse(String text) {
    final cleanedText = _cleanOcrText(text);
    if (kDebugMode) {
      print('📝 ОЧИЩЕННЫЙ OCR ТЕКСТ: "$cleanedText"');
    }


    final fullPlateReg = RegExp(
      r'([0-9OQDILTZSBG]{2})'
      r'\s*'
      r'(?:KG\s*)?'
      r'([0-9OQDILTZSBG]{3})'
      r'\s*'
      r'([A-Z0125849]{3})',
      caseSensitive: false,
    );

    final plateMatch = fullPlateReg.firstMatch(cleanedText);

    if (plateMatch != null) {
      final regionPart = plateMatch.group(1);
      final numberPart = plateMatch.group(2);
      final seriesPart = plateMatch.group(3);

      if (kDebugMode) {
        print('Найдено совпадение по RegExp: Регион="$regionPart", Номер="$numberPart", Серия="$seriesPart"');
      }

      final potentialPlate = _normalizeAndBuild(
        regionPart: regionPart,
        numberPart: numberPart,
        seriesPart: seriesPart,
      );

      if (potentialPlate == null) return null;

      if (kDebugMode) {
        print('(Parser) Исправленный номер: $potentialPlate');
      }

      if (isValidKyrgyzPlate(potentialPlate)) {
        if (kDebugMode) {
          print('(Parser) Валидация пройдена: $potentialPlate');
        }
        return potentialPlate;
      } else {
        if (kDebugMode) {
          print('(Parser) Номер после исправления не прошел валидацию: $potentialPlate');
        }
      }
    }

    if (kDebugMode) {
      print('(Parser) Номер формата КР не найден в тексте.');
    }
    return null;
  }


  String? _normalizeAndBuild({String? regionPart, String? numberPart, String? seriesPart}) {
    if (regionPart == null || numberPart == null || seriesPart == null) return null;

    final fixedRegion = _fixRegion(regionPart);
    final fixedNumber = _fixPart(numberPart, _digitReplacements);
    final fixedSeries = _fixPart(seriesPart, _letterReplacements);

    if (fixedRegion.length != 2 || fixedNumber.length != 3 || fixedSeries.length != 3) {
      if (kDebugMode) {
        print('(Parser) Нормализация не удалась, неверная длина частей: "$fixedRegion", "$fixedNumber", "$fixedSeries"');
      }
      return null;
    }

    final regionNum = int.tryParse(fixedRegion);
    if (regionNum == null || regionNum < 1 || regionNum > 10) {
      if (kDebugMode) {
        print('(Parser) Некорректный регион: $fixedRegion');
      }
      return null;
    }

    return '${fixedRegion}KG$fixedNumber$fixedSeries';
  }

  String _fixPart(String part, Map<String, String> replacements) {
    String fixed = '';
    for (final char in part.toUpperCase().replaceAll(' ', '').split('')) {
      fixed += replacements[char] ?? char;
    }
    return fixed;
  }

  String _fixRegion(String regionPart) {
    String fixedRegion = '';
    final regionChars = regionPart.toUpperCase().split('');

    if (regionChars.isNotEmpty) {
      fixedRegion += _digitReplacements[regionChars[0]] ?? regionChars[0];
    }
    if (regionChars.length > 1) {
      fixedRegion += _digitReplacements[regionChars[1]] ?? regionChars[1];
    }

    return fixedRegion;
  }

  String _cleanOcrText(String text) {
    return text.replaceAll(RegExp(r'[^A-Z0-9\s]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

}
