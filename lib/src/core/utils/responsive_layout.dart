import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';

/// Simple responsive helpers for Flutter Web (mobile / tablet / desktop).
class ResponsiveLayout {
  ResponsiveLayout._();

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppConstants.mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= AppConstants.mobileBreakpoint &&
        w < AppConstants.tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppConstants.tabletBreakpoint;

  static int productGridColumns(double width) {
    if (width >= 1060) return 4;
    if (width >= 720) return 3;
    return 2;
  }

  static double horizontalPadding(double width) {
    if (width >= 1024) return 32;
    if (width >= 640) return 24;
    return 16;
  }
}
