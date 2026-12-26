import 'package:flutter/widgets.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';

const double kMinVenueCardWidth = 280;

/// The phone home feed: always two cards per row.
const int kPhoneVenueColumns = 2;
const double kPhoneVenueColumnGap = AppDimens.sizeX8;
const double kPhoneVenueRowGap = AppDimens.sizeX12;

/// Grid for the phone home feed, shared with its loading skeleton.
///
/// The cover follows the card width; the text block below it grows with the
/// user's font size, so large text makes cards taller instead of clipping.
SliverGridDelegate phoneVenueGridDelegate(
  BuildContext context,
  double availableWidth,
) {
  final double cardWidth =
      (availableWidth - kPhoneVenueColumnGap * (kPhoneVenueColumns - 1)) /
      kPhoneVenueColumns;
  final double textHeight = MediaQuery.textScalerOf(context).scale(62);
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: kPhoneVenueColumns,
    crossAxisSpacing: kPhoneVenueColumnGap,
    mainAxisSpacing: kPhoneVenueRowGap,
    mainAxisExtent: cardWidth * 0.85 + textHeight + AppDimens.sizeX40,
  );
}

int venueGridColumns(BuildContext context, double availableWidth) {
  // Phones always keep the single-column list.
  if (!context.isTabletOrWider) return 1;

  // Capped at 3: beyond that the cards get thin without adding information.
  return columnsFor(
    availableWidth: availableWidth,
    minItemWidth: kMinVenueCardWidth,
    spacing: AppDimens.sizeX20,
    maxColumns: 3,
  );
}
