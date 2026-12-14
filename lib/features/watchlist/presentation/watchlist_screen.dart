import 'package:flutter/material.dart';
import 'package:tradewise/app/theme/tw_spacing.dart';
import 'package:tradewise/app/widgets/tw_back_handler.dart';
import 'package:tradewise/app/widgets/tw_status_bar.dart';
import 'package:tradewise/core/widgets/index_strip.dart';
import 'package:tradewise/core/widgets/tw_notification.dart';
import 'package:tradewise/features/watchlist/presentation/widgets/instrument_bottom_sheet.dart';
import 'package:tradewise/features/watchlist/presentation/widgets/watchlist_empty_state.dart';
import 'package:tradewise/features/watchlist/presentation/widgets/watchlist_instrument_tile.dart';
import 'package:tradewise/features/watchlist/presentation/widgets/watchlist_preview_data.dart';
import 'package:tradewise/features/watchlist/presentation/widgets/watchlist_search_bar.dart';
import 'package:tradewise/features/watchlist/presentation/widgets/watchlist_selector.dart';

/// Watchlist feature screen (Phase 3B, UI-only).
///
/// Composes the reference-derived hierarchy: index strip, watchlist
/// selector, search card, new-group row, then a swipeable tab view kept
/// in sync with the selected tab. The swipeable page view mirrors
/// Portfolio's interactive drag transition: the page follows the user's
/// finger during the drag, the adjacent page becomes progressively visible,
/// and releasing completes or cancels the transition naturally.
/// [instruments] is the seam for future real market data; the preview
/// constants it defaults to are temporary UI data (see
/// `watchlist_preview_data.dart`).
class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({
    super.key,
    this.instruments = kWatchlistPreviewMultiple,
  });

  final List<WatchlistInstrument> instruments;

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen>
    with TickerProviderStateMixin {
  static const int _capacity = 250;
  static const List<String> _tabs = <String>[
    'Watchlist 1',
    'Watchlist 2',
    'Watchlist 3',
  ];

  /// Drives the swipeable watchlist pages and is kept in sync with
  /// [_selectedTab] whether the user swipes or taps.
  late final PageController _pageController;

  /// Index of the tab last synced to the swipeable page view. Used to detect
  /// external tab changes (a tap) and animate the page to match, without
  /// reacting to the page's own position updates.
  int? _lastSelectedTabIndex;

  int _selectedTab = 0;

  /// Search query typed by the user; empty means no filtering.
  String _searchQuery = '';

  /// Controller for the search field; owned by this screen so the
  /// `TextEditingController` persists across rebuilds.
  late final TextEditingController _searchController;

  /// Instruments matching the current search query, filtered by symbol or
  /// exchange (case-insensitive). When the query is empty, the original
  /// watchlist is returned unchanged.
  List<WatchlistInstrument> get _filteredInstruments {
    if (_searchQuery.isEmpty) {
      return widget.instruments;
    }
    final String query = _searchQuery.toLowerCase();
    return widget.instruments.where((WatchlistInstrument instrument) {
      return instrument.symbol.toLowerCase().contains(query) ||
          instrument.exchange.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _pageController = PageController(initialPage: _selectedTab);
    _pageController.addListener(_onPageChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _searchQuery = value);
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
      child: TWBackHandler(
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: <Widget>[
                IndexStrip(
                  onExpandTap: () => TWNotifications.showAlert(
                    context,
                    'Index details are not available yet',
                  ),
                ),
                WatchlistSelector(
                  tabs: _tabs,
                  selectedIndex: _selectedTab,
                  onTabSelected: (int index) =>
                      setState(() => _selectedTab = index),
                  onAddTap: () => TWNotifications.showAlert(
                    context,
                    'Watchlist management is not available yet',
                  ),
                ),
                WatchlistSearchBar(
                  count: widget.instruments.length,
                  capacity: _capacity,
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => TWNotifications.showAlert(
                      context,
                      'Groups are not available yet',
                    ),
                    child: const Text('+ New group'),
                  ),
                ),
                Expanded(child: _buildBody(context)),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            // Unique tag: this FAB shares the shell route subtree with the
            // Portfolio FAB, so the default tag would collide once both
            // branches are built (see portfolio_screen.dart).
            heroTag: 'watchlist-charts-fab',
            onPressed: () => TWNotifications.showAlert(
              context,
              'Charts are not available yet',
            ),
            tooltip: 'Charts',
            child: const Icon(Icons.show_chart),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return PageView(
      controller: _pageController,
      children: _tabs.map((String tab) {
        final List<WatchlistInstrument> displayInstruments =
            _filteredInstruments;
        if (displayInstruments.isEmpty) {
          return const SingleChildScrollView(
            padding: EdgeInsets.only(bottom: TWSpacing.xxl),
            child: WatchlistEmptyState(),
          );
        }
        return ListView.separated(
          itemCount: displayInstruments.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (BuildContext context, int index) {
            final WatchlistInstrument instrument = displayInstruments[index];
            return WatchlistInstrumentTile(
              instrument: instrument,
              // Phase 3C: row tap opens the Instrument Bottom Sheet as a modal
              // layer above the Watchlist (no navigation).
              onTap: () => showInstrumentBottomSheet(context, instrument),
            );
          },
        );
      }).toList(),
    );
  }
}
