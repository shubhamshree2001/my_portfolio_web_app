import 'package:flutter/widgets.dart';

class AppConfig {
  static const double mobileBreakpoint = 720;
  static const double desktopBreakpoint = 1024;
  static const double maxContentWidth = 1320;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;
}
