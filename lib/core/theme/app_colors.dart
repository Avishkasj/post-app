import 'package:flutter/material.dart';

/// Color roles lifted from the supplied design reference (`uis/`).
///
/// Named by *role* (primary, onSurface, critical, ...) rather than by raw
/// hue, so the rest of the app never hardcodes a hex value - it asks for
/// the role it needs.
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF41AC85);
  static const Color primaryDark = Color(0xFF093726);
  static const Color secondary = Color(0xFF6C6C78);
  static const Color onSurface = Color(0xFF131317);
  static const Color line = Color(0xFFE5E5E5);
  static const Color white = Color(0xFFFFFFFF);

  static const Color critical = Color(0xFFEB5A5A);
  static const Color warning = Color(0xFFFABE3C);
  static const Color success = Color(0xFF41AC85);

  /// Neutral field/card background. The design's "Surface" swatch shared its
  /// hex with "Success", which is almost certainly a labeling slip in the
  /// reference - so this uses the light neutral gray actually visible
  /// behind the input fields in the login mock instead of duplicating the
  /// success color.
  static const Color surface = Color(0xFFF5F5F6);

  static const Gradient loginHeaderGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, primaryDark],
  );
}
