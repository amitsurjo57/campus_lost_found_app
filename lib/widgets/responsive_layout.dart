import 'package:flutter/material.dart';

enum DeviceScreenType { smallMobile, mobile, tablet, desktop, largeDesktop }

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

  static const double kSmallMobileBreakpoint = 480;
  static const double kMobileBreakpoint = 768;
  static const double kTabletBreakpoint = 1100;
  static const double kLargeDesktopBreakpoint = 1440;

  static bool isSmallMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < kSmallMobileBreakpoint;

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < kMobileBreakpoint;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= kMobileBreakpoint &&
      MediaQuery.of(context).size.width < kTabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= kTabletBreakpoint;

  static bool isLargeDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= kLargeDesktopBreakpoint;

  static DeviceScreenType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < kSmallMobileBreakpoint) {
      return DeviceScreenType.smallMobile;
    } else if (width < kMobileBreakpoint) {
      return DeviceScreenType.mobile;
    } else if (width < kTabletBreakpoint) {
      return DeviceScreenType.tablet;
    } else if (width < kLargeDesktopBreakpoint) {
      return DeviceScreenType.desktop;
    } else {
      return DeviceScreenType.largeDesktop;
    }
  }

  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    required T desktop,
    T? largeDesktop,
    T? smallMobile,
  }) {
    final width = MediaQuery.of(context).size.width;
    if (width >= kLargeDesktopBreakpoint && largeDesktop != null) {
      return largeDesktop;
    } else if (width >= kTabletBreakpoint) {
      return desktop;
    } else if (width >= kMobileBreakpoint && tablet != null) {
      return tablet;
    } else if (width < kSmallMobileBreakpoint && smallMobile != null) {
      return smallMobile;
    } else {
      return mobile;
    }
  }

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= kLargeDesktopBreakpoint) {
      return 48.0;
    } else if (width >= kTabletBreakpoint) {
      return 36.0;
    } else if (width >= kMobileBreakpoint) {
      return 24.0;
    } else if (width < kSmallMobileBreakpoint) {
      return 12.0;
    } else {
      return 16.0;
    }
  }

  static int gridColumns(
    BuildContext context, {
    int smallMobile = 1,
    int mobile = 1,
    int tablet = 2,
    int desktop = 3,
    int largeDesktop = 4,
  }) {
    final width = MediaQuery.of(context).size.width;
    if (width >= kLargeDesktopBreakpoint) {
      return largeDesktop;
    } else if (width >= kTabletBreakpoint) {
      return desktop;
    } else if (width >= kMobileBreakpoint) {
      return tablet;
    } else if (width < kSmallMobileBreakpoint) {
      return smallMobile;
    } else {
      return mobile;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= kTabletBreakpoint) {
      return desktop;
    } else if (width >= kMobileBreakpoint && tablet != null) {
      return tablet!;
    } else {
      return mobile;
    }
  }
}

/// A wrapper that applies responsive max-width constraints and horizontal padding
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1200,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final hPadding = ResponsiveLayout.horizontalPadding(context);
    final resolvedPadding =
        padding ?? EdgeInsets.symmetric(horizontal: hPadding);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: resolvedPadding, child: child),
      ),
    );
  }
}
