import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:scan_osago_anpr/src/screens/osago_scan/widgets/camera_button.dart';
import 'package:scan_osago_anpr/src/screens/osago_scan/widgets/plate_frame.dart';
import 'package:image/image.dart' as img;
import 'dart:io';


import '../osago_scan_cubit.dart';
import '../osago_scan_state.dart';



class CameraView extends StatelessWidget {
  const CameraView({super.key, this.controller, required this.state});

  final CameraController? controller;
  final OsagoScanState state;

  @override
  Widget build(BuildContext context) {

    final size = MediaQuery.sizeOf(context);
    final mediaQuery = MediaQuery.of(context);

    final cubit = context.read<OsagoScanCubit>();

    if (controller == null || !controller!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.red));
    }

    return Stack(
      children: [
        SizedBox.expand(child: CameraPreview(controller!)),
        Center(
          child: CustomPaint(
            size: size,
            painter: PlateOverlayPainter(),
          ),
        ),

        Positioned(
          top: mediaQuery.padding.top + 16,
          right: 16,
          child: Row(
            children: [
              // Вспышка
              CameraButton(
                isActive: state.isFlashOn,
                icon: state.isFlashOn ? Icons.flash_on : Icons.flash_off,
                onPressed: () => cubit.toggleFlash(),
              ),
              const SizedBox(width: 12),
              //Пуаза
              CameraButton(
                isActive: state.isPaused,
                icon: state.isPaused ? Icons.play_arrow : Icons.pause,
                onPressed: () => cubit.togglePause(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}





