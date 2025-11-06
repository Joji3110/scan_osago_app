import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:scan_osago_anpr/src/core/constants/app_spacing.dart';
import 'package:scan_osago_anpr/src/core/localization/l10n/app_localizations.dart';

class PermissionMessage extends StatelessWidget {
  const PermissionMessage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: AppSpacing.all24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.camera_alt, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
               Text(
                l.cameraAccessRequired,
                style: t.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
               Text(
                l.cameraAccessExplanation,
                style: t.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  openAppSettings();
                },
                child: Text(l.goToSettings),
              ),
            ],
          ),
        ),
      ),
    );
  }
}