import 'package:flutter/material.dart';

const webMaxWidth = 1240.0;

const webGutter = 40.0;

const webSectionGap = 96.0;

const webRadius = 20.0;

extension WebText on ThemeData {
  TextStyle get webDisplay =>
      textTheme.displayMedium!.copyWith(fontSize: 60, fontWeight: FontWeight.w800, height: 1.08, letterSpacing: -1.2);
  TextStyle get webPageTitle =>
      textTheme.displaySmall!.copyWith(fontSize: 44, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.8);
  TextStyle get webSectionTitle =>
      textTheme.headlineMedium!.copyWith(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.4);
  TextStyle get webCardTitle => textTheme.titleLarge!.copyWith(fontWeight: FontWeight.w700);
  TextStyle get webLead => textTheme.titleMedium!.copyWith(fontSize: 19, height: 1.55, fontWeight: FontWeight.w400);
  TextStyle get webBody => textTheme.bodyLarge!.copyWith(fontSize: 17, height: 1.7);

  TextStyle get webEyebrow =>
      textTheme.labelLarge!.copyWith(color: colorScheme.primary, fontWeight: FontWeight.w700, letterSpacing: 1.4);
}
