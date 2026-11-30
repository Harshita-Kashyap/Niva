import 'package:flutter/material.dart';

/// Corner radii, deliberately varied by component so nothing reads as the
/// generic "everything is 28px rounded" AI-app look.
class AppRadius {
  AppRadius._();

  static const double control = 12; // chips, small controls
  static const double card = 20; // standard cards
  static const double hero = 28; // hero sections, the daily orb frame
  static const double sheet = 32; // bottom sheets
  static const double button = 15; // buttons

  static const double pill = 999;

  static BorderRadius get controlRadius => BorderRadius.circular(control);
  static BorderRadius get cardRadius => BorderRadius.circular(card);
  static BorderRadius get heroRadius => BorderRadius.circular(hero);
  static BorderRadius get buttonRadius => BorderRadius.circular(button);
  static BorderRadius get sheetRadius =>
      const BorderRadius.vertical(top: Radius.circular(sheet));
}
