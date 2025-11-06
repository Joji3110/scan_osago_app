import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';import 'package:scan_osago_anpr/src/screens/osago_scan/widgets/permission_message.dart';

import 'osago_scan_cubit.dart';
import 'osago_scan_state.dart';
import 'widgets/camera_view.dart';
import 'widgets/result_card.dart';

class OsagoScanScreen extends StatefulWidget {
  const OsagoScanScreen({super.key});


  @override
  State<OsagoScanScreen> createState() => _OsagoScanScreenState();
}

class _OsagoScanScreenState extends State<OsagoScanScreen> with WidgetsBindingObserver {
  PermissionStatus? _permissionStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermission(request: true);
  }

  Future<void> _checkPermission({bool request = false}) async {
    PermissionStatus newStatus;
    if (request) {
      newStatus = await Permission.camera.request();
    } else {
      newStatus = await Permission.camera.status;
    }

    if (mounted && newStatus != _permissionStatus) {
      setState(() {
        _permissionStatus = newStatus;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermission();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_permissionStatus == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.red)),
      );
    }

    if (_permissionStatus == PermissionStatus.granted) {
      return BlocBuilder<OsagoScanCubit, OsagoScanState>(
        builder: (context, state) {
          return Scaffold(
            body: Stack(
              children: [
                CameraView(
                  controller: state.cameraController,
                  state: state,
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ResultCard(state: state),
                ),
              ],
            ),
          );
        },
      );
    }
    return const PermissionMessage();
  }
}
