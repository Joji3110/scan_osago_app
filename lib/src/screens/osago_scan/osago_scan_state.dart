import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';

import 'models/osago_response.dart';

enum OsagoStatus {
  idle,
  scanning,
  recognized,
  hasInsurance,
  noInsurance,
  error,
  paused,
  networkError,
}

class OsagoScanState extends Equatable {
  final OsagoStatus status;
  final String? plate;
  final String? errorMessage;
  final bool isFlashOn;
  final bool isPaused;
  final CameraController? cameraController;
  final OsagoResponse? osagoResponse;
  final bool isPlateFound;

  const OsagoScanState({
    this.status = OsagoStatus.idle,
    this.plate,
    this.errorMessage,
    this.cameraController,
    this.osagoResponse,
    this.isFlashOn = false,
    this.isPaused = false,
    this.isPlateFound = true,
  });

  OsagoScanState copyWith({
    OsagoStatus? status,
    String? plate,
    String? errorMessage,
    bool? isFlashOn,
    bool? isPaused,
    CameraController? cameraController,
    OsagoResponse? osagoResponse,
    bool? isPlateFound,
  }) {
    return OsagoScanState(
      status: status ?? this.status,
      plate: plate ?? this.plate,
      errorMessage: errorMessage ?? this.errorMessage,
      isFlashOn: isFlashOn ?? this.isFlashOn,
      isPaused: isPaused ?? this.isPaused,
      cameraController: cameraController ?? this.cameraController,
      osagoResponse: osagoResponse ?? this.osagoResponse,
      isPlateFound: isPlateFound ?? this.isPlateFound,
    );
  }

  @override
  List<Object?> get props => [
    status,
    plate,
    errorMessage,
    isFlashOn,
    isPaused,
    cameraController,
    osagoResponse,
    isPlateFound,
  ];
}
