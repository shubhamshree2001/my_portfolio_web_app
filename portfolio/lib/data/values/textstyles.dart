import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';

class AppTextStyles {
  final AppColors _colors;

  const AppTextStyles(this._colors);

  static const serif = 'Fraunces';
  static const sans = 'Inter';
  static const mono = 'JetBrainsMono';

  TextStyle display(double size) => TextStyle(
        fontFamily: serif,
        fontWeight: FontWeight.w400,
        fontSize: size,
        height: 1.1,
        letterSpacing: size * -0.02,
        color: _colors.text,
      );

  TextStyle get title => TextStyle(
    fontFamily: serif,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontSize: 24,
    height: 1.25,
    color: _colors.text,
  );

  TextStyle get lead => TextStyle(
    fontFamily: sans,
    letterSpacing: 0,
    fontSize: 18,
    height: 1.6,
    color: _colors.textMuted,
  );

  TextStyle get body => TextStyle(
    fontFamily: sans,
    letterSpacing: 0,
    fontSize: 15,
    height: 1.6,
    color: _colors.textMuted,
  );

  TextStyle get label => TextStyle(
    fontFamily: sans,
    letterSpacing: 0,
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: _colors.text,
  );

  TextStyle get meta => TextStyle(
    fontFamily: mono,
    letterSpacing: 0,
    fontSize: 12.5,
    height: 1.6,
    color: _colors.textMuted,
  );
}

extension AppTextStylesContext on BuildContext {
  /// Text styles in the current mode's colours.
  AppTextStyles get textStyles => AppTextStyles(colors);
}
