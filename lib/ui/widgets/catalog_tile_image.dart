import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

/// Network URL or local asset path; fixed height tile image for offer/accessory cards.
Widget catalogTileImage(String image, {double height = 130}) {
  if (image.startsWith('http')) {
    return Image.network(
      image,
      fit: BoxFit.cover,
      width: 100.w,
      height: height,
      errorBuilder: (_, __, ___) => _catalogImagePlaceholder(height),
    );
  }
  if (image.isEmpty) {
    return _catalogImagePlaceholder(height);
  }
  return Image.asset(
    image,
    fit: BoxFit.cover,
    width: 100.w,
    height: height,
    errorBuilder: (_, __, ___) => _catalogImagePlaceholder(height),
  );
}

Widget _catalogImagePlaceholder(double height) {
  return Container(
    height: height,
    width: 100.w,
    color: const Color(0xFFE8E8E8),
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported_outlined, size: 40),
  );
}
