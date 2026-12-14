import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// Handles Android system back navigation for shell root screens
/// (Watchlist, Orders, Portfolio, Profile).
///
/// Uses only verified GoRouter 18.0.1 public APIs:
/// - [GoRouter.canPop] checks the root Navigator and the active shell branch
///   Navigator.
/// - [GoRouter.pop] pops the innermost navigator that can pop (root-level
///   pushed routes are popped before hidden branch routes, because
///   `_findCurrentNavigators` stops walking the match tree once the current
///   top match is not a [ShellRouteMatch]).
///
/// When no route can be popped, an exit confirmation dialog is shown.
/// `cancel` dismisses the dialog without exiting; `exit` closes the app.
class TWBackHandler extends StatelessWidget {
  const TWBackHandler({super.key, required this.child});

  final Widget child;

  Future<void> _handlePop(BuildContext context) async {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }
    final dialogContext =
        router.routerDelegate.navigatorKey.currentContext ?? context;
    if (!dialogContext.mounted) return;
    final shouldExit = await showDialog<bool>(
      context: dialogContext,
      builder: (ctx) => AlertDialog(
        title: const Text('Do you want to exit the app?'),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          TextButton(
            child: const Text('Exit'),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (shouldExit == true) {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handlePop(context);
      },
      child: child,
    );
  }
}
