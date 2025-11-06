import 'package:flutter/material.dart';
import 'package:scan_osago_anpr/src/core/constants/app_border_radius.dart';

class CameraButton extends StatelessWidget {
  const CameraButton({
    required this.icon,
    required this.onPressed,
    this.isActive = false,
    super.key,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool isActive;


  final _btnSize = 48.0;

  @override
  Widget build(BuildContext context) {

    return Material(
      color: Colors.black.withValues(alpha: 0.6),
      borderRadius: AppBorderRadius.all12,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppBorderRadius.all12,
        child: Container(
          width: _btnSize,
          height: _btnSize,
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }
}