import 'package:flutter/material.dart';
import 'package:volvo/ui/config/colors.dart';

/// Material circular progress (replaces missing assets/loading.gif).
class LoadingWidget extends StatelessWidget {
  final double loadingImageHeight;

  const LoadingWidget({super.key, this.loadingImageHeight = 50});

  @override
  Widget build(BuildContext context) {
    final size = loadingImageHeight.clamp(20.0, 120.0);
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: size > 36 ? 3 : 2,
          color: primaryLightColor,
        ),
      ),
    );
  }
}
