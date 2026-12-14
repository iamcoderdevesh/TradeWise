import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:tradewise/app/widgets/tw_back_handler.dart';
import 'package:tradewise/features/auth/presentation/login_screen.dart';
import 'package:tradewise/features/auth/presentation/signup_screen.dart';
import 'package:tradewise/features/welcome/presentation/welcome_screen.dart';

/// Pumps a test widget with a GoRouter that includes Welcome, Login, and Signup routes.
Future<void> pumpAuthRoutes(
  WidgetTester tester, {
  String initialLocation = '/welcome',
}) async {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      // Shell placeholder for Try demo navigation
      GoRoute(
        path: '/watchlist',
        builder: (context, state) => const Scaffold(body: Text('Watchlist')),
      ),
      GoRoute(
        path: '/order',
        builder: (context, state) => const Scaffold(body: Text('Order')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: ThemeMode.light,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Simulates Android system back press by sending the `popRoute` message on
/// [SystemChannels.navigation]. This triggers `WidgetsBinding.handlePopRoute`,
/// which routes through the root Navigator and its PopScopes.
Future<void> triggerSystemBack(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.navigation.name,
    const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')),
    null,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('TWBackHandler on Welcome, Login, Signup', () {
    testWidgets(
      'WelcomeScreen shows exit confirmation when back pressed with no history',
      (WidgetTester tester) async {
        await pumpAuthRoutes(tester, initialLocation: '/welcome');

        // Simulate system back press by invoking PopScope callback
        await triggerSystemBack(tester);

        // Exit confirmation dialog should appear
        expect(find.text('Do you want to exit the app?'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Exit'), findsOneWidget);
      },
    );

    testWidgets('LoginScreen navigates back to Welcome when back pressed', (
      WidgetTester tester,
    ) async {
      await pumpAuthRoutes(tester, initialLocation: '/login');

      // Back should navigate to Welcome (previous route exists)
      // Use the custom back button tooltip
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to\nTradeWise'), findsOneWidget);
      expect(find.text('Log in'), findsOneWidget);
    });

    testWidgets('SignupScreen navigates back to Welcome when back pressed', (
      WidgetTester tester,
    ) async {
      await pumpAuthRoutes(tester, initialLocation: '/signup');

      // Back should navigate to Welcome (previous route exists)
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to\nTradeWise'), findsOneWidget);
      expect(find.text('Open a free account'), findsOneWidget);
    });

    testWidgets('Exit confirmation: Cancel dismisses dialog without exiting', (
      WidgetTester tester,
    ) async {
      await pumpAuthRoutes(tester, initialLocation: '/welcome');

      await triggerSystemBack(tester);

      expect(find.text('Do you want to exit the app?'), findsOneWidget);

      // Tap Cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Dialog dismissed, back to Welcome
      expect(find.text('Welcome to\nTradeWise'), findsOneWidget);
      expect(find.text('Do you want to exit the app?'), findsNothing);
    });

    testWidgets('Exit confirmation: Exit closes the app', (
      WidgetTester tester,
    ) async {
      await pumpAuthRoutes(tester, initialLocation: '/welcome');

      // Mock SystemNavigator.pop to track if it's called.
      // SystemChannels.platform uses StandardMethodCodec, so the mock handler
      // must decode with the same codec (not the default JSON codec).
      final List<bool> exitCalled = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall call,
          ) async {
            if (call.method == 'SystemNavigator.pop') {
              exitCalled.add(true);
            }
            return null;
          });

      await triggerSystemBack(tester);

      expect(find.text('Do you want to exit the app?'), findsOneWidget);

      // Tap Exit
      await tester.tap(find.text('Exit'));
      await tester.pumpAndSettle();

      expect(exitCalled, isNotEmpty);
    });

    testWidgets('Login -> Welcome -> back shows exit confirmation', (
      WidgetTester tester,
    ) async {
      await pumpAuthRoutes(tester, initialLocation: '/login');

      // Back to Welcome
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to\nTradeWise'), findsOneWidget);

      // Back again from Welcome should show exit confirmation
      await triggerSystemBack(tester);

      expect(find.text('Do you want to exit the app?'), findsOneWidget);
    });

    testWidgets('Signup -> Welcome -> back shows exit confirmation', (
      WidgetTester tester,
    ) async {
      await pumpAuthRoutes(tester, initialLocation: '/signup');

      // Back to Welcome
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to\nTradeWise'), findsOneWidget);

      // Back again from Welcome should show exit confirmation
      await triggerSystemBack(tester);

      expect(find.text('Do you want to exit the app?'), findsOneWidget);
    });

    testWidgets('Welcome -> Try demo navigates to watchlist shell', (
      WidgetTester tester,
    ) async {
      await pumpAuthRoutes(tester, initialLocation: '/welcome');

      // Tap Try demo to go to shell - uses context.go which REPLACES history
      await tester.tap(find.text('Try demo'));
      await tester.pumpAndSettle();

      expect(find.text('Watchlist'), findsOneWidget);
      expect(find.byType(WelcomeScreen), findsNothing);
    });
  });

  group('TWBackHandler widget integration', () {
    testWidgets('TWBackHandler wraps child and renders it', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: TWBackHandler(
              child: Scaffold(body: Center(child: Text('Test Content'))),
            ),
          ),
        ),
      );

      // Verify the widget renders
      expect(find.text('Test Content'), findsOneWidget);
    });
  });
}
