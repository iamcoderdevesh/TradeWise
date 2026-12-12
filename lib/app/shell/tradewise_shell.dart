import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Main TradeWise application shell.
///
/// Hosts the persistent bottom navigation for the four shell destinations
/// (Watchlist, Orders, Portfolio, Profile) and renders the currently
/// active branch through [navigationShell] (`StatefulShellRoute.indexedStack`,
/// see `app_router.dart`).
///
/// The selected destination is read from `navigationShell.currentIndex`, which
/// the router owns, so there is no second source of truth (no Riverpod
/// provider for the selected tab). Because the router uses an `IndexedStack`,
/// each branch keeps its own navigation stack and scroll position while the
/// other branches are offstage.
///
/// Destination names and icons are TradeWise's own (Material outline glyphs);
/// nothing is copied from the reference product's navigation, which uses
/// different destinations entirely.
class TradeWiseShell extends StatelessWidget {
  const TradeWiseShell({super.key, required this.navigationShell});

  /// The router-owned shell state (branch index + branch navigators).
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor;
    final colorScheme = Theme.of(context).colorScheme;
    final selectedIndex = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: dividerColor)),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: _onDestinationSelected,
          indicatorColor: Colors.transparent,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          destinations: <NavigationDestination>[
            _buildDestination(
              context,
              index: 0,
              selectedIndex: selectedIndex,
              icon: Icons.bookmark_border,
              selectedIcon: Icons.bookmark,
              label: 'Watchlist',
              colorScheme: colorScheme,
            ),
            _buildDestination(
              context,
              index: 1,
              selectedIndex: selectedIndex,
              icon: Icons.receipt_long_outlined,
              selectedIcon: Icons.receipt_long,
              label: 'Orders',
              colorScheme: colorScheme,
            ),
            _buildDestination(
              context,
              index: 2,
              selectedIndex: selectedIndex,
              icon: Icons.work_outline,
              selectedIcon: Icons.work,
              label: 'Portfolio',
              colorScheme: colorScheme,
            ),
            _buildDestination(
              context,
              index: 3,
              selectedIndex: selectedIndex,
              icon: Icons.person_outline,
              selectedIcon: Icons.person,
              label: 'Profile',
              colorScheme: colorScheme,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a navigation destination with an animated active background
  /// behind the icon only (not the label), matching the Instagram reference.
  NavigationDestination _buildDestination(
    BuildContext context, {
    required int index,
    required int selectedIndex,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required ColorScheme colorScheme,
  }) {
    return NavigationDestination(
      label: label,
      // Use selectedIcon to show the active background; the unselected icon
      // has no background. Both use the same icon size.
      icon: _ActiveIcon(
        icon: icon,
        isSelected: false,
        colorScheme: colorScheme,
      ),
      selectedIcon: _ActiveIcon(
        icon: selectedIcon,
        isSelected: true,
        colorScheme: colorScheme,
      ),
    );
  }

  void _onDestinationSelected(int index) {
    // `initialLocation: true` when the already-active destination is tapped
    // again, so a second tap returns that branch to its initial location
    // (standard shell behaviour); otherwise the branch's last location is
    // restored, preserving its navigation stack.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

/// An icon widget that shows a compact rounded background when selected.
///
/// The background is a pill-shaped container centered behind the icon,
/// sized to fit the icon with modest padding. It does not extend into
/// the label area. Animation is handled by NavigationBar's built-in
/// cross-fade between [icon] and [selectedIcon].
class _ActiveIcon extends StatelessWidget {
  const _ActiveIcon({
    required this.icon,
    required this.isSelected,
    required this.colorScheme,
  });

  final IconData icon;
  final bool isSelected;
  final ColorScheme colorScheme;

  // Icon size must match NavigationBar iconTheme (24).
  static const double _iconSize = 24;

  // Background pill dimensions - compact, fits icon with padding.
  // Instagram reference shows ~32-36dp height, ~40-44dp width.
  static const double _pillHeight = 32.0;
  static const double _pillWidth = 60.0;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(
      icon,
      size: _iconSize,
      // Color comes from NavigationBar iconTheme (resolves to primary when selected)
      color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
    );

    if (!isSelected) {
      return iconWidget;
    }

    // Selected: wrap icon in animated background pill.
    // NavigationBar cross-fades between icon and selectedIcon,
    // so we animate the pill's appearance.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      width: _pillWidth,
      height: _pillHeight,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(_pillHeight / 2),
      ),
      alignment: Alignment.center,
      child: iconWidget,
    );
  }
}
