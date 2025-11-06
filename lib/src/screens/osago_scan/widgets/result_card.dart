import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_osago_anpr/src/core/constants/app_border_radius.dart';
import 'package:scan_osago_anpr/src/core/constants/app_spacing.dart';
import 'package:scan_osago_anpr/src/screens/osago_scan/osago_scan_cubit.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../osago_scan_state.dart';

class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.state});

  final OsagoScanState state;


  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OsagoScanCubit>();
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;


    Color backgroundColor;
    IconData icon;
    String title;
    String? subtitle;

    switch (state.status) {
      case OsagoStatus.scanning:
        backgroundColor = Colors.blueGrey;
        if(state.isPlateFound) {
          icon = Icons.search;
          title = l.recognitionInProgress;
        } else {
          icon = Icons.visibility_off_outlined;
          title = l.plateNotFound;
        }
        break;
      case OsagoStatus.paused:
        backgroundColor = Colors.blueGrey;
        icon = Icons.pause_circle_outline;
        title = l.scanPaused;
        break;
      case OsagoStatus.recognized:
        backgroundColor = Colors.blue;
        icon = Icons.credit_card;
        title = l.numberRecognized(state.plate ?? '');
        subtitle = l.osagoChecking;
        break;
      case OsagoStatus.hasInsurance:
        backgroundColor = Colors.green;
        icon = Icons.check_circle;
        title = l.osagoExists;
        break;
      case OsagoStatus.noInsurance:
        backgroundColor = Colors.red;
        icon = Icons.cancel;
        title = l.osagoNotExists;
        subtitle = state.osagoResponse?.status;
        break;
      case OsagoStatus.error:
        backgroundColor = Colors.orange;
        icon = Icons.error;
        title = l.error;
        subtitle = state.errorMessage;
        break;
      case OsagoStatus.networkError:
        backgroundColor = Colors.blueGrey;
        icon = Icons.wifi_off;
        title = l.networkError;
        subtitle = state.errorMessage;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      margin: AppSpacing.all16,
      padding: AppSpacing.all16,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppBorderRadius.all12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: t.bodyMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: t.labelMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (state.status == OsagoStatus.networkError)
            Padding(
              padding: AppSpacing.t12,
              child: ElevatedButton.icon(
                onPressed: () => cubit.retryCheckOsago(),
                label: Text(l.retry),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.blue,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
