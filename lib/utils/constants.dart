import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Cafe Nest';

  static const double screenPadding = 20.0;

  static const double radiusSmall = 10.0;
  static const double radiusMedium = 14.0;
  static const double radiusLarge = 20.0;

  static const double buttonHeight = 52.0;

  static const Duration animationDuration = Duration(milliseconds: 300);

  static const EdgeInsets pagePadding = EdgeInsets.all(screenPadding);

  static const SizedBox verticalSpace8 = SizedBox(height: 8);
  static const SizedBox verticalSpace12 = SizedBox(height: 12);
  static const SizedBox verticalSpace16 = SizedBox(height: 16);
  static const SizedBox verticalSpace20 = SizedBox(height: 20);
  static const SizedBox verticalSpace24 = SizedBox(height: 24);
  static const SizedBox verticalSpace32 = SizedBox(height: 32);

  static const SizedBox horizontalSpace8 = SizedBox(width: 8);
  static const SizedBox horizontalSpace12 = SizedBox(width: 12);
  static const SizedBox horizontalSpace16 = SizedBox(width: 16);
}