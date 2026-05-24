import 'package:flutter/material.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';

/// Maps backend duplicate-VIN / duplicate-plate messages to localized copy.
String localizedVehicleConflictMessage(BuildContext context, String raw) {
  final lower = raw.toLowerCase();
  if (lower.contains('chassis') || lower.contains('vin')) {
    return translate(context, 'add_car_vin_duplicate');
  }
  if (lower.contains('plate')) {
    return translate(context, 'add_car_plate_duplicate');
  }
  return raw;
}
