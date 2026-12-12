import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router/app_router.dart';
import 'theme/theme_mode_provider.dart';
import 'theme/tw_colors.dart';
import 'theme/tw_theme.dart';

/// Root TradeWise application widget.
class TradeWiseApp extends ConsumerWidget {
  const TradeWiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    // Sync system navigation bar when theme mode changes
    ref.listen<ThemeMode>(themeModeProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _syncSystemNavigationBar(context, ref.read(themeModeProvider));
      });
    });

    // Initial sync
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncSystemNavigationBar(context, themeMode);
    });

    return MaterialApp.router(
      title: 'TradeWise',
      theme: TWTheme.light(),
      darkTheme: TWTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

void _syncSystemNavigationBar(BuildContext context, ThemeMode themeMode) {
  final brightness = _resolveBrightness(context, themeMode);
  if (brightness == null) return;

  final isDark = brightness == Brightness.dark;
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      systemNavigationBarColor: isDark
          ? TWColors.darkBackgroundPrimary
          : TWColors.lightBackgroundPrimary,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    ),
  );
}

Brightness? _resolveBrightness(BuildContext context, ThemeMode themeMode) {
  if (themeMode == ThemeMode.dark) return Brightness.dark;
  if (themeMode == ThemeMode.light) return Brightness.light;
  // ThemeMode.system - use platform brightness
  return MediaQuery.platformBrightnessOf(context);
}
