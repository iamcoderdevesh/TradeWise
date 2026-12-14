/// Canonical preview data for the market-index strip.
///
/// Used by the shared [IndexStrip] component across Watchlist, Orders,
/// Portfolio, and Profile screens.
library;

import 'package:tradewise/core/models/index_quote.dart';

/// Two major Indian market indices with representative preview values.
const List<IndexQuote> kIndexStripPreview = <IndexQuote>[
  IndexQuote(
    name: 'NIFTY 50',
    value: 24812.30,
    change: -104.62,
    changePercent: -0.42,
  ),
  IndexQuote(
    name: 'NIFTY BANK',
    value: 51203.10,
    change: 92.11,
    changePercent: 0.18,
  ),
];
