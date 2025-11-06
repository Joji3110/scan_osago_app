import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';


abstract class CameraService {
  Future<void> startCamera();
  Future<void> stopCamera();
  Future<void> toggleFlash(bool on);
  Future<void> startStream();
  Future<void> stopStream();
  CameraController? get controller;
  CameraDescription? get camera;
  Stream<CameraImage> get cameraImages;
  DeviceOrientation get deviceOrientation;

}

class CameraServiceImpl implements CameraService {
  CameraServiceImpl({this.resolution = ResolutionPreset.high});

  final ResolutionPreset resolution;

  CameraController? _controller;
  CameraDescription? _camera;
  bool _flashOn = false;
  bool _streaming = false;

  final StreamController<CameraImage> _cameraStreamController =
  StreamController<CameraImage>.broadcast();

  @override
  Stream<CameraImage> get cameraImages => _cameraStreamController.stream;

  @override
  CameraDescription? get camera => _camera;

  @override
  DeviceOrientation get deviceOrientation =>
      _controller?.value.deviceOrientation ?? DeviceOrientation.portraitUp;

  @override
  Future<void> startCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      throw Exception('Камера не разрешена');
    }

    final cameras = await availableCameras();

    _camera = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      _camera!,
      resolution,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );

    await _controller!.initialize();
  }

  @override
  Future<void> stopCamera() async {
    await stopStream();
    await _cameraStreamController.close();
    await _controller?.dispose();
    _controller = null;
    _camera = null;
  }

  @override
  Future<void> toggleFlash(bool on) async {
    _flashOn = on;
    await _controller?.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
  }

  @override
  Future<void> startStream() async {
    if (_controller == null || _streaming) return;
    _streaming = true;
    await _controller!.startImageStream((image) {
      if (!_cameraStreamController.isClosed) {
        _cameraStreamController.add(image);
      }
    });
  }

  @override
  Future<void> stopStream() async {
    if (!_streaming || _controller == null) return;
    _streaming = false;
    await _controller?.stopImageStream();
  }

  @override
  CameraController? get controller => _controller;

}