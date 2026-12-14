import 'package:flutter/material.dart';

import 'package:tradewise/app/theme/tw_colors.dart';
import 'package:tradewise/app/theme/tw_spacing.dart';
import 'package:tradewise/core/data/index_preview_data.dart';
import 'package:tradewise/core/format/index_format.dart';
import 'package:tradewise/core/models/index_quote.dart';

/// Shared market-index strip component.
///
/// Displays two index columns side by side (name over value + signed change)
/// with a trailing dropdown chevron. Reuses canonical index data and formatting
/// from core. Accepts optional [onExpandTap] for the chevron interaction.
class IndexStrip extends StatelessWidget {
  const IndexStrip({
    super.key,
    this.indices = kIndexStripPreview,
    this.onExpandTap,
  });

  final List<IndexQuote> indices;
  final VoidCallback? onExpandTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: TWSpacing.l,
        right: TWSpacing.xs,
        top: TWSpacing.s,
        bottom: TWSpacing.s,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          for (final IndexQuote quote in indices)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: TWSpacing.s),
                child: _IndexColumn(quote: quote),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, size: 22),
            onPressed: onExpandTap,
            tooltip: 'Indices',
          ),
        ],
      ),
    );
  }
}

/// One two-line index column: name over value + signed change.
class _IndexColumn extends StatelessWidget {
  const _IndexColumn({required this.quote});

  final IndexQuote quote;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color semanticColor;
    if (quote.change > 0) {
      semanticColor = isDark ? TWColors.darkPositive : TWColors.lightPositive;
    } else if (quote.change < 0) {
      semanticColor = isDark ? TWColors.darkNegative : TWColors.lightNegative;
    } else {
      semanticColor = isDark
          ? TWColors.darkTextPrimary
          : TWColors.lightTextPrimary;
    }
    final Color mutedColor = isDark
        ? TWColors.darkTextTertiary
        : TWColors.lightTextTertiary;
    final Color nameColor = isDark
        ? TWColors.darkTextSecondary
        : TWColors.lightTextSecondary;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String changeText =
        '${formatIndexSigned(quote.change)} '
        '(${formatIndexPercent(quote.changePercent)})';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          quote.name,
          style: textTheme.bodySmall?.copyWith(
            color: nameColor,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                formatIndexPrice(quote.value),
                style: textTheme.bodyMedium?.copyWith(
                  color: semanticColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                maxLines: 1,
              ),
              const SizedBox(width: TWSpacing.xs),
              Text(
                changeText,
                style: textTheme.bodyMedium?.copyWith(
                  color: mutedColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                maxLines: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
