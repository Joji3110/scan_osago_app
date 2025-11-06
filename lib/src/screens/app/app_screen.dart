import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_osago_anpr/src/core/theme/theme_light.dart';
import 'package:scan_osago_anpr/src/services/osago_api_service.dart';

import '../../core/localization/l10n/app_localizations.dart' show AppLocalizations;
import '../../services/camera_service.dart';
import '../../services/ocr_service.dart';
import '../osago_scan/osago_scan_cubit.dart';
import '../osago_scan/osago_scan_screen.dart';

class AppScreen extends StatelessWidget {
  const AppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Проверка ОСАГО',
      theme: lightTheme,
      themeMode: ThemeMode.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider(
        create: (_) => OsagoScanCubit(
          cameraService: CameraServiceImpl(),
          ocrService: OcrServiceImpl(),
          apiService: OsagoApiServiceImpl(),
        ),
        child: OsagoScanScreen(),
      ),
    );
  }
}