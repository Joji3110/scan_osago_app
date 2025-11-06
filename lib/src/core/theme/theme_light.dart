import 'package:flutter/material.dart';
import 'package:scan_osago_anpr/src/core/theme/app_text_srtyles.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: Colors.black,
  textTheme: TextTheme(
    titleMedium: AppTextStyles.s22Bold,
    bodyMedium: AppTextStyles.s16,
    labelMedium: AppTextStyles.s14White,
  ),
);
