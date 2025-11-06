import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:scan_osago_anpr/src/screens/osago_scan/models/osago_response.dart';
import 'package:scan_osago_anpr/src/screens/osago_scan/widgets/camera_view.dart';
import 'package:scan_osago_anpr/src/services/network_exception.dart';
import '../../core/utils/plate_validator.dart';
import '../../services/camera_service.dart';
import '../../services/ocr_service.dart';
import '../../services/osago_api_service.dart';
import 'osago_scan_screen.dart';
import 'osago_scan_state.dart';
import 'package:image/image.dart' as img;

class OsagoScanCubit extends Cubit<OsagoScanState> {
  final CameraService cameraService;
  final OcrService ocrService;
  final OsagoApiService apiService;

  StreamSubscription? _cameraSubscription;
  Timer? _throttleTimer;
  bool _isProcessing = false;
  String? _lastRecognizedPlate;

  OsagoScanCubit({
    required this.cameraService,
    required this.ocrService,
    required this.apiService,
  }) : super(const OsagoScanState()) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initCamera();
    });
  }

  Future<void> _initCamera() async {
    try {
      await cameraService.startCamera();
      emit(state.copyWith(cameraController: cameraService.controller));
      startScanning();
    } catch (e) {
      emit(
        state.copyWith(
          status: OsagoStatus.error,
          errorMessage: 'Ошибка камеры: ${e.toString()}',
        ),
      );
    }
  }

  void resetScanning() {
    _lastRecognizedPlate = null;
    startScanning();
  }

  Future<void> startScanning() async {
    emit(state.copyWith(status: OsagoStatus.scanning));

    await cameraService.startStream();

    _cameraSubscription = cameraService.cameraImages.listen((image) {
      _processFrame(image);
    });
  }

  Future<void> _processFrame(CameraImage image) async {
    if (_isProcessing || state.isPaused) return;
    _isProcessing = true;

    try {
      final allRecognizedText = await ocrService.getAllTextFromCameraImage(
        image,
        cameraService.camera!,
        cameraService.deviceOrientation,
      );

      if (allRecognizedText.blocks.isEmpty) {
        // Текста нет (стена) -> Номер не найден
        if (state.isPlateFound) {
          emit(state.copyWith(isPlateFound: false));
        }
      } else {
        // Текст есть -> Идет распознавание...
        if (!state.isPlateFound) {
          emit(state.copyWith(isPlateFound: true));
        }

       // Ищем номер в уже полученном тексте
        final String? plate = ocrService.findPlateInRecognizedText(allRecognizedText);

        if (plate != null) {
          // Валидный номер найден
          if (_lastRecognizedPlate != plate) {
            _lastRecognizedPlate = plate;
            plateRecognized(plate);
            await cameraService.stopStream();
            await _checkOsago(plate);
          }
        }
      }
    } catch (e) {
      debugPrint('Ошибка в _processFrame: $e');
    } finally {
      await Future.delayed(const Duration(milliseconds: 100));
      _isProcessing = false;
    }
  }


  Future<void> _checkOsago(String plate) async {
    try {
      final osagoResponse = await apiService.checkOsago(plate);
      setInsuranceResult(osagoResponse);
      await Future.delayed(const Duration(seconds: 3));
    } on NetworkException catch (e) {
      emit(
        state.copyWith(
          status: OsagoStatus.networkError,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      setError(e.toString());
      debugPrint('Ошибка проверки ОСАГО: $e');
      await Future.delayed(const Duration(seconds: 2));
    } finally {
      if (state.status != OsagoStatus.networkError) {
        resetScanning();
      }
    }
  }

  Future<void> retryCheckOsago() async {
    if (_lastRecognizedPlate == null) return;

    emit(state.copyWith(status: OsagoStatus.recognized));
    await _checkOsago(_lastRecognizedPlate!);
  }

  void plateRecognized(String plate) {
    debugPrint('Распознан номер: $plate');
    emit(state.copyWith(status: OsagoStatus.recognized, plate: plate));
  }

  void setInsuranceResult(OsagoResponse osagoResponse) {
    emit(
      state.copyWith(
        osagoResponse: osagoResponse,
        status: osagoResponse.hasOsago
            ? OsagoStatus.hasInsurance
            : OsagoStatus.noInsurance,
      ),
    );
  }

  void setError(String message) {
    emit(state.copyWith(status: OsagoStatus.error, errorMessage: message));
  }

  void reset() async {
    _lastRecognizedPlate = null;
    emit(const OsagoScanState());
    await startScanning();
  }

  Future<void> toggleFlash() async {
    final newFlash = !state.isFlashOn;
    await cameraService.toggleFlash(newFlash);
    emit(state.copyWith(isFlashOn: newFlash));
  }

  Future<void> togglePause() async {
    final isWillBePaused = !state.isPaused;

    if (isWillBePaused) {
      await cameraService.stopStream();
      _cameraSubscription?.pause();
      emit(state.copyWith(isPaused: true, status: OsagoStatus.paused));
    } else {
      emit(state.copyWith(isPaused: false, status: OsagoStatus.scanning));
      _cameraSubscription?.resume();
      await cameraService.startStream();
    }
  }

  @override
  Future<void> close() {
    _cameraSubscription?.cancel();
    _throttleTimer?.cancel();
    cameraService.stopCamera();
    return super.close();
  }
}
