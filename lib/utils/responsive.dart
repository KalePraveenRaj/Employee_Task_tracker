import 'package:flutter/material.dart';

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1100;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1100;

  static int dashboardColumns(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    if (width > 1100) return 5;
    if (width > 700) return 3;

    return 2;
  }
}
