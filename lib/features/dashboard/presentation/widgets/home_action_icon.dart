import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';

/// An icon button at the top right of the home pages, the player's and the
/// vendor's alike.
class HomeActionIcon extends StatelessWidget {
  const HomeActionIcon({
    super.key,
    required this.glyph,
    required this.tooltip,
    required this.onTap,
    this.showDot = false,
  });

  final BookingsGlyph glyph;
  final String tooltip;
  final VoidCallback? onTap;

  /// Something unread, marked on the icon itself.
  final bool showDot;

  static const double size = 44;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AppDimens.radiusX8);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: LightColor.shadowColor,
                blurRadius: AppDimens.radiusX18,
                offset: const Offset(0, 8),
                spreadRadius: 1,
              ),
            ],
          ),
          child: Material(
            color: LightColor.whiteColor,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: SizedBox.square(
                dimension: size,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    BookingsIcon(
                      glyph,
                      size: 24,
                      strokeWidth: 1.7,
                      color: LightColor.brandTextColor,
                    ),
                    if (showDot)
                      Positioned(
                        // On the bell itself, not the corner of its box.
                        top: AppDimens.sizeX10,
                        right: AppDimens.sizeX12,
                        child: Container(
                          width: AppDimens.sizeX10,
                          height: AppDimens.sizeX10,
                          decoration: BoxDecoration(
                            color: LightColor.redColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: LightColor.whiteColor,
                              width: AppDimens.sizeX2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
