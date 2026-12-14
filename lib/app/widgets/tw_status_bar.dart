import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Wraps a Scaffold to synchronize the Android status bar with the screen's
/// actual background color and theme brightness.
///
/// The status bar (top) background comes from [Scaffold.backgroundColor] in
/// edge-to-edge mode. This widget sets [SystemUiOverlayStyle.statusBarColor]
/// to match, plus appropriate icon brightness.
///
/// Does NOT touch bottom navigation bar properties — those are managed by
/// the existing `_syncSystemNavigationBar` in `app.dart`.
class TWStatusBar extends StatelessWidget {
  const TWStatusBar({super.key, required this.child, this.statusBarColor});

  final Widget child;
  final Color? statusBarColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: statusBarColor ?? theme.scaffoldBackgroundColor,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        // Intentionally omit: systemNavigationBarColor, systemNavigationBarIconBrightness
        // Those are managed by app.dart's _syncSystemNavigationBar and Android XML styles.
      ),
      child: child,
    );
  }
}
