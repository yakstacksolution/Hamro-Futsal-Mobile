import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/venue_types/venue_types_cubit.dart';
import 'package:hamro_futsal/features/public/presentation/widgets/venue_type_icon.dart';
import 'package:shimmer/shimmer.dart';

const double _circle = 54;
const double _itemWidth = 68;
const double _minGap = 1;
const double _maxGap = 24;

/// The space between sports, so the row lines up with the page on both sides.
///
/// Few enough to fit: they spread out from margin to margin. Too many: the
/// last one in view is cut in half, to show the row scrolls.
double _gapFor(int count, double maxWidth, double margin) {
  if (count < 2) return 0;
  final double spread =
      (maxWidth - 2 * margin - count * _itemWidth) / (count - 1);
  if (spread >= _minGap) return math.min(spread, _maxGap);

  final double beforeLast = maxWidth - margin - _itemWidth / 2;
  final int whole = math.max(1, (beforeLast / (_itemWidth + _minGap)).floor());
  return beforeLast / whole - _itemWidth;
}

/// The sports on offer (`/api/venue-types`) as round icons on the home page.
///
/// Tapping one filters the venues; tapping it again shows them all. Takes no
/// space when there is nothing to offer.
class SportsRow extends StatelessWidget {
  const SportsRow({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.horizontalPadding = 0,
  });

  final int? selectedId;

  /// Page margin. Inside the scroll view, so sports slide to the screen edge.
  final double horizontalPadding;

  /// Called with null when the selected sport is tapped again.
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VenueTypesCubit, VenueTypesState>(
      builder: (BuildContext context, VenueTypesState state) {
        final bool isLoading = state.status == VenueTypesStatus.loading;
        if (state.types.isEmpty && !isLoading) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: AppDimens.sizeX20),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: state.types.isEmpty
                    ? const _SportsSkeleton()
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: _gapFor(
                          state.types.length,
                          constraints.maxWidth,
                          horizontalPadding,
                        ),
                        children: <Widget>[
                          for (final PublicOptionModel type in state.types)
                            _Sport(
                              key: ValueKey<String>(type.id),
                              type: type,
                              isSelected: selectedId == type.idAsInt,
                              onTap: () => onChanged(
                                selectedId == type.idAsInt
                                    ? null
                                    : type.idAsInt,
                              ),
                            ),
                        ],
                      ),
              );
            },
          ),
        );
      },
    );
  }
}

class _Sport extends StatelessWidget {
  const _Sport({
    super.key,
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  final PublicOptionModel type;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: SizedBox(
          width: _itemWidth,
          child: Column(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: _circle,
                height: _circle,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? HomeHeaderColors.greenFill
                      : HomeHeaderColors.greenSoft,
                  shape: BoxShape.circle,
                ),
                child: VenueTypeIcon(
                  type: type,
                  size: 24,
                  color: isSelected ? Colors.white : HomeHeaderColors.green,
                ),
              ),
              const SizedBox(height: AppDimens.sizeX8),
              Text(
                type.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                // Grows with the user's text size only as far as the names fit,
                // so they all stay the same size.
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.1),
                overflow: TextOverflow.ellipsis,
                style: FutsalTheme.getTextTheme(context).bodyTextMedium
                    ?.copyWith(
                      // Same style as the filter chips below.
                      fontSize: 12.5,
                      height: 1.2,
                      color: isSelected
                          ? HomeHeaderColors.green
                          : HomeHeaderColors.inkMuted,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const int _skeletonCount = 5;

class _SportsSkeleton extends StatelessWidget {
  const _SportsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: LightColor.skeletonBaseColor,
      highlightColor: LightColor.skeletonHighlightColor,
      child: Row(
        spacing: _minGap,
        children: <Widget>[
          for (int i = 0; i < _skeletonCount; i++)
            SizedBox(
              width: _itemWidth,
              child: Column(
                children: <Widget>[
                  Container(
                    width: _circle,
                    height: _circle,
                    decoration: BoxDecoration(
                      color: LightColor.skeletonBaseColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: AppDimens.sizeX8),
                  Container(
                    width: AppDimens.sizeX44,
                    height: AppDimens.sizeX12,
                    decoration: BoxDecoration(
                      color: LightColor.skeletonBaseColor,
                      borderRadius: BorderRadius.circular(AppDimens.radiusX8),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
