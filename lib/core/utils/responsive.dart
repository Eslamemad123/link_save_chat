import 'package:flutter/material.dart';

class Responsive {
  static const double mobileMaxWidth = 600.0;
  static const double desktopMinWidth = 840.0;
  static const Size mobileDesignSize = Size(375, 812);

  static bool isMobile(BuildContext context) {
    return MediaQuery.sizeOf(context).width < mobileMaxWidth;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= desktopMinWidth;
  }

  static bool isWide(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= mobileMaxWidth;
  }

  static Size designSizeFor(Size windowSize) {
    if (windowSize.width < mobileMaxWidth) {
      return mobileDesignSize;
    }
    final safeWidth = windowSize.width.clamp(mobileMaxWidth, 4096.0);
    final safeHeight = windowSize.height.clamp(400.0, 2160.0);
    return Size(safeWidth, safeHeight);
  }

  static double sidebarWidthFor(double totalWidth) {
    return (totalWidth * 0.35).clamp(320.0, 440.0);
  }
}
