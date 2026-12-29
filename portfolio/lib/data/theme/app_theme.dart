import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';

class AppTheme {
  /// Corners of every box, button, field and tag on the site.
  static const radius = BorderRadius.all(Radius.circular(8));

  static const _shape = RoundedRectangleBorder(borderRadius: radius);
  static const _buttonPadding =
      EdgeInsets.symmetric(horizontal: 24, vertical: 20);

  static OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color),
      );

  static final ThemeData dark = _build(Brightness.dark, AppColors.dark);
  static final ThemeData light = _build(Brightness.light, AppColors.light);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final textStyles = AppTextStyles(colors);
    // Buttons skip their own colour fade: it would trail behind the page's
    // when switching modes and leave their labels unreadable for a moment.
    return ThemeData(
      brightness: brightness,
      extensions: [colors],
      fontFamily: AppTextStyles.sans,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.accent,
        onPrimary: colors.onAccent,
        secondary: colors.accent,
        onSecondary: colors.onAccent,
        surface: colors.background,
        onSurface: colors.text,
        error: colors.error,
        onError: colors.background,
      ),
      dividerTheme: DividerThemeData(
        color: colors.border,
        space: 1,
        thickness: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: _shape,
          padding: _buttonPadding,
          textStyle: textStyles.label,
          animationDuration: Duration.zero,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.text,
          side: BorderSide(color: colors.borderStrong),
          shape: _shape,
          padding: _buttonPadding,
          textStyle: textStyles.label,
          animationDuration: Duration.zero,
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(animationDuration: Duration.zero),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          animationDuration: Duration.zero,
          shape: const WidgetStatePropertyAll(_shape),
          textStyle: WidgetStatePropertyAll(textStyles.label),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused)
                ? colors.accent
                : colors.text,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: textStyles.body,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _inputBorder(colors.border),
        enabledBorder: _inputBorder(colors.border),
        focusedBorder: _inputBorder(colors.accent),
        errorBorder: _inputBorder(colors.error),
        focusedErrorBorder: _inputBorder(colors.error),
      ),
    );
  }
}
