import 'package:flutter/material.dart';

class ThemePalette {
  final Color background;
  final Color text;
  final Color accent;

  ThemePalette({
    required this.background,
    required this.text,
    required this.accent,
  });

  // Linear interpolation between two palettes
  ThemePalette lerp(ThemePalette other, double t) {
    Color lerpColor(Color a, Color b) =>
        Color.lerp(a, b, t) ?? a;  // fallback to a if null

    return ThemePalette(
      background: lerpColor(background, other.background),
      text: lerpColor(text, other.text),
      accent: lerpColor(accent, other.accent),
    );
  }
}