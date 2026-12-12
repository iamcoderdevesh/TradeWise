import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tradewise/app/router/app_router.dart';
import 'package:tradewise/app/theme/tw_theme.dart';
import 'package:tradewise/features/orders/presentation/orders_screen.dart';
import 'package:tradewise/features/portfolio/presentation/portfolio_screen.dart';
import 'package:tradewise/features/watchlist/presentation/watchlist_screen.dart';

Future<void> pumpShell(
  WidgetTester tester, {
  String initialLocation = '/watchlist',
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final router = buildAppRouter(initialLocation: initialLocation);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(
        theme: TWTheme.light(),
        darkTheme: TWTheme.dark(),
        themeMode: themeMode,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shell renders four destinations', (tester) async {
    await pumpShell(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    for (final label in ['Watchlist', 'Orders', 'Portfolio', 'Profile']) {
      expect(find.text(label), findsWidgets);
    }
    // Home should not be present
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('tapping destinations switches branch', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(find.text('Orders'), findsWidgets);
    expect(find.byType(OrdersScreen), findsOneWidget);
    await tester.tap(find.text('Portfolio'));
    await tester.pumpAndSettle();
    // Portfolio is a real screen now; the Orders placeholder is gone.
    expect(find.byType(PortfolioScreen), findsOneWidget);
    expect(find.text('Temporary placeholder'), findsNothing);
  });

  testWidgets('direct route selects correct tab', (tester) async {
    await pumpShell(tester, initialLocation: '/orders');
    expect(find.text('Orders'), findsWidgets);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 1);
  });

  testWidgets('direct portfolio route selects the Portfolio tab', (
    tester,
  ) async {
    await pumpShell(tester, initialLocation: '/portfolio');
    expect(find.byType(PortfolioScreen), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 2);
  });

  testWidgets('direct watchlist route selects the Watchlist tab', (
    tester,
  ) async {
    await pumpShell(tester, initialLocation: '/watchlist');
    expect(find.byType(WatchlistScreen), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 0);
  });

  testWidgets('direct profile route selects the Profile tab', (tester) async {
    await pumpShell(tester, initialLocation: '/profile');
    expect(find.text('Profile'), findsWidgets);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 3);
  });

  testWidgets('shell renders in dark theme without overflow', (tester) async {
    await pumpShell(tester, themeMode: ThemeMode.dark);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('constrained viewport does not overflow', (tester) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await pumpShell(tester);
    expect(tester.takeException(), isNull);
  });
}
