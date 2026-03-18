import 'package:flutter/material.dart';

double fontScale(BuildContext context, double baseSize) {
  final textScaler = MediaQuery.textScalerOf(context);
  final scaleFactor = textScaler.scale(1.0);

  print("scaleFactor");
  print(scaleFactor);

  if (scaleFactor >= 1.4) {
    return baseSize * 0.7;
  } else if (scaleFactor >= 1.3) {
    return baseSize * 0.75;
  } else if (scaleFactor >= 1.2) {
    return baseSize * 0.85;
  } else if (scaleFactor >= 1.1) {
    return baseSize * 0.95;
  } else {
    return baseSize;
  }
}
