import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:scan_osago_anpr/src/services/plate_parser.dart';

abstract class OcrService {
  Future<String?> recognizePlateFromCameraImage(
    CameraImage image,
      CameraDescription camera,
      DeviceOrientation deviceOrientation
  );

  Future<RecognizedText> getAllTextFromCameraImage(
      CameraImage image,
      CameraDescription camera,
      DeviceOrientation deviceOrientation,
      );

  String? findPlateInRecognizedText(RecognizedText recognizedText);


  void dispose();
}

class OcrServiceImpl implements OcrService {
  final _textRecognizer = TextRecognizer();
  final _plateParser = PlateParser();

  final _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  @override
  Future<RecognizedText> getAllTextFromCameraImage(
      CameraImage image,
      CameraDescription camera,
      DeviceOrientation deviceOrientation,
      ) async {
    try {
      final inputImage = _inputImageFromCameraImage(
        image,
        camera,
        deviceOrientation,
      );

      if (inputImage == null) {
        return RecognizedText(text: '', blocks: []);
      }

      return await _textRecognizer.processImage(inputImage);
    } catch (_) {
      return RecognizedText(text: '', blocks: []);
    }
  }

  @override
  String? findPlateInRecognizedText(RecognizedText recognizedText) {
    final allText = recognizedText.blocks.map((block) => block.text).join(' ');
    return _plateParser.parse(allText);
  }

  @override
  Future<String?> recognizePlateFromCameraImage(
    CameraImage image,
      CameraDescription camera,
      DeviceOrientation deviceOrientation
  ) async {
    try {
      final inputImage = _inputImageFromCameraImage(
        image,
        camera,
        deviceOrientation,
      );

      if (inputImage == null) return null;

      final result = await _textRecognizer.processImage(inputImage);
      final allText = result.blocks.map((block) => block.text).join(' ');

      print('allText: ${allText}');

      return _plateParser.parse(allText);
    } catch (_) {
      return null;
    }
  }


  InputImage? _inputImageFromCameraImage(
      CameraImage image,
      CameraDescription camera,
      DeviceOrientation deviceOrientation,
      ) {
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;

    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation = _orientations[deviceOrientation];
      if (rotationCompensation == null) return null;

      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
      } else {
        rotationCompensation =
            (sensorOrientation - rotationCompensation + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    }

    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);

    if (format == null ||
        (Platform.isAndroid && format != InputImageFormat.nv21) ||
        (Platform.isIOS && format != InputImageFormat.bgra8888)) {
      return null;
    }

    if (image.planes.isEmpty) return null;

    final plane = image.planes.first;

    final allBytes = WriteBuffer();
    for (final plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();


    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  @override
  void dispose() {
    _textRecognizer.close();
  }
}
