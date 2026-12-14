import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tradewise/app/theme/tw_colors.dart';
import 'package:tradewise/app/widgets/tw_back_handler.dart';
import 'package:tradewise/app/widgets/tw_status_bar.dart';
import 'package:tradewise/core/widgets/index_strip.dart';
import 'package:tradewise/core/widgets/tw_notification.dart';

import 'package:tradewise/features/orders/domain/order.dart';
import 'package:tradewise/features/orders/presentation/order_providers.dart';
import 'package:tradewise/features/orders/presentation/widgets/order_tile.dart';
import 'package:tradewise/features/orders/presentation/widgets/orders_empty_state.dart';
import 'package:tradewise/features/orders/presentation/widgets/orders_tab_selector.dart';
import 'package:tradewise/features/orders/presentation/widgets/orders_toolbar.dart';

/// Orders screen.
///
/// Mirrors the Watchlist page structure (Scaffold → SafeArea → Column →
/// [header, tab selector, divider, Expanded(swipeable page view)]) while displaying
/// order-specific information: side pill, symbol, exchange • product,
/// quantity, price, time, status. The swipeable page view mirrors
/// Portfolio's interactive drag transition: the page follows the user's
/// finger during the drag, the adjacent page becomes progressively visible,
/// and releasing completes or cancels the transition naturally.
///
/// Reads [orderHistoryProvider] and splits entries between the Open and
/// Executed tabs. With no pending-order functionality yet, the Open tab
/// genuinely shows its empty state.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  static const List<String> _tabs = <String>['Open', 'Executed'];

  /// Drives the swipeable Open/Executed pages and is kept in sync with
  /// [_selectedTab] whether the user swipes or taps.
  late final PageController _pageController;

  /// Index of the tab last synced to the swipeable page view. Used to detect
  /// external tab changes (a tap) and animate the page to match, without
  /// reacting to the page's own position updates.
  int? _lastSelectedTabIndex;

  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedTab);
    _pageController.addListener(_onPageChanged);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    super.dispose();
  }

  /// Animates the swipeable pages to [index] when the selected tab changes
  /// from outside the page view (a tap). No-ops when the page is already
  /// there, so a user swipe cannot loop back into itself.
  void _syncPage(int index) {
    if (_pageController.hasClients && _pageController.page!.round() != index) {
      _pageController.animateToPage(
        index,
        duration: kTabScrollDuration,
        curve: Curves.ease,
      );
    }
  }

  /// Reacts to user-initiated tab swipes: updates [_selectedTab] so the
  /// selector indicator and content follow. When the page is being animated
  /// programmatically (see [_syncPage]), the resulting [setState] call is a
  /// no-op because the tab is already set.
  void _onPageChanged() {
    final int page = _pageController.page!.round();
    if (page != _selectedTab && page >= 0 && page < _tabs.length) {
      setState(() => _selectedTab = page);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Order> orders = ref.watch(orderHistoryProvider);
    final List<Order> openOrders = orders
        .where((Order order) => order.status == OrderStatus.open)
        .toList();
    final List<Order> executedOrders = orders
        .where((Order order) => order.status == OrderStatus.executed)
        .toList();
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color pageColor = isDark
        ? TWColors.darkBackgroundPrimary
        : TWColors.lightBackgroundSecondary;

    // Keep the swipeable page in sync with the selected tab when it changes
    // externally (a tap). The callback runs after build so animateToPage is
    // invoked outside of build; [_syncPage] no-ops if the page is already on
    // target, so a user swipe cannot loop back into itself.
    final int targetTabIndex = _selectedTab;
    if (_lastSelectedTabIndex != targetTabIndex) {
      _lastSelectedTabIndex = targetTabIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _syncPage(targetTabIndex);
        }
      });
    }

    return TWStatusBar(
      statusBarColor: pageColor,
      child: TWBackHandler(
        child: Scaffold(
          backgroundColor: pageColor,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const IndexStrip(),
                OrdersTabSelector(
                  tabs: _tabs,
                  selectedIndex: _selectedTab,
                  onTabSelected: (int index) =>
                      setState(() => _selectedTab = index),
                ),
                OrdersToolbar(
                  onNotice: (String message) =>
                      TWNotifications.showAlert(context, message),
                ),
                const Divider(height: 1),
                Expanded(
                  child: _buildBody(context, openOrders, executedOrders),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<Order> openOrders,
    List<Order> executedOrders,
  ) {
    return PageView(
      controller: _pageController,
      children: <Widget>[
        _buildTabBody(context, openOrders, 'No pending orders'),
        _buildTabBody(context, executedOrders, 'No executed orders'),
      ],
    );
  }

  Widget _buildTabBody(
    BuildContext context,
    List<Order> orders,
    String emptyMessage,
  ) {
    if (orders.isEmpty) {
      return OrdersEmptyState(message: emptyMessage);
    }
    // Use AlwaysScrollableScrollPhysics so the list fills the viewport
    // even with few items, allowing horizontal drags to pass through
    // to the parent PageView for tab switching (matching Watchlist).
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (BuildContext context, int index) {
        final Order order = orders[index];
        return OrderTile(order: order);
      },
    );
  }
}
