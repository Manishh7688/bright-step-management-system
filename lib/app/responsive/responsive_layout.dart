import 'package:material_ui/material_ui.dart';
import 'responsive_breakpoints.dart';

enum ScreenSizeType { mobile, tablet, desktop }

class ResponsiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget desktop;

  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    required this.desktop,
  });

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width <= ResponsiveBreakpoints.mobileMax;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= ResponsiveBreakpoints.tabletMin &&
        width <= ResponsiveBreakpoints.tabletMax;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= ResponsiveBreakpoints.desktopMin;

  static ScreenSizeType screenType(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= ResponsiveBreakpoints.desktopMin) return ScreenSizeType.desktop;
    if (width >= ResponsiveBreakpoints.tabletMin) return ScreenSizeType.tablet;
    return ScreenSizeType.mobile;
  }

  static int gridColumns(
    BuildContext context, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 4,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= ResponsiveBreakpoints.desktopMin) return desktop;
    if (width >= ResponsiveBreakpoints.tabletMin) return tablet;
    return mobile;
  }

  static double pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= ResponsiveBreakpoints.desktopMin) return 24;
    if (width >= ResponsiveBreakpoints.tabletMin) return 20;
    return 14;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= ResponsiveBreakpoints.desktopMin) {
          return desktop;
        }
        if (constraints.maxWidth >= ResponsiveBreakpoints.tabletMin) {
          return tablet ?? desktop;
        }
        return mobile;
      },
    );
  }
}
