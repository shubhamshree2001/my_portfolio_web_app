import 'package:flutter/material.dart';

/// The site's colours. Each mode has one accent, used for every button, link
/// and hover state; change it here to re-colour the site.
///
/// The loading screen (web/index.html) and resume page (web/resume.html) are
/// plain HTML and repeat a few of these values.
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color border;

  /// Outlines of things you can press.
  final Color borderStrong;

  /// Resting dots of the hero and contact backgrounds.
  final Color dot;
  final Color text;
  final Color textMuted;
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color error;

  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.borderStrong,
    required this.dot,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.error,
  });

  static const dark = AppColors(
    background: Color(0xff0A0A0B),
    surface: Color(0xff111113),
    border: Color(0xff27272B),
    borderStrong: Color(0xff4A4A50),
    dot: Color(0xff36363E),
    text: Color(0xffF5F1EA),
    textMuted: Color(0xff9A9FA8),
    accent: Color(0xff54C5F8),
    onAccent: Color(0xff06141B),
    success: Color(0xff3FCF8E),
    error: Color(0xffFF8A80),
  );

  static const light = AppColors(
    background: Color(0xffF6F7F9),
    surface: Color(0xffFFFFFF),
    border: Color(0xffDDE1E6),
    borderStrong: Color(0xffA0A7B1),
    dot: Color(0xffC9CED6),
    text: Color(0xff14161A),
    textMuted: Color(0xff565D67),
    accent: Color(0xff0560C7),
    onAccent: Color(0xffFFFFFF),
    success: Color(0xff0B7246),
    error: Color(0xffB8322A),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      dot: mix(dot, other.dot),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      success: mix(success, other.success),
      error: mix(error, other.error),
    );
  }
}

extension AppColorsContext on BuildContext {
  /// The current mode's colours.
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
