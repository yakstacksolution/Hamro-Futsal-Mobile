import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/core/theme/app_theme_controller.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';

/// The vendor home's look: the text of the player's home page, on the cards of
/// the bookings page.
abstract final class OpsHomeStyle {
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(8));

  /// The hairline around a card.
  static const double cardLine = 0.8;

  /// Inside a card, left and right.
  static const double cardInset = 16;

  static BoxDecoration get card => BoxDecoration(
    color: BookingsColors.surface,
    borderRadius: cardRadius,
    border: Border.all(color: BookingsColors.cardBorder, width: cardLine),
  );

  static bool get _isDark => AppThemeController.instance.isDark;

  /// Behind the Day / Week switch, and under a bar.
  static Color get track =>
      _isDark ? const Color(0xFF232A26) : BookingsColors.segment;

  /// The week's slots by status, each a fill and the text on it.
  static (Color, Color) get slotBooked => _isDark
      ? (const Color(0xFF451F1F), const Color(0xFFFCA5A5))
      : (const Color(0xFFFEE2E2), const Color(0xFF991B1B));
  static (Color, Color) get slotAvailable => _isDark
      ? (const Color(0xFF14321F), const Color(0xFF86EFAC))
      : (const Color(0xFFDCFCE7), const Color(0xFF166534));
  static const (Color, Color) slotSelected = (Color(0xFF2457D6), Colors.white);
  static (Color, Color) get slotDisabled => _isDark
      ? (const Color(0xFF1F2326), const Color(0xFF9CA3AF))
      : (const Color(0xFFF3F4F6), const Color(0xFF374151));

  /// Time that is taken, on [track].
  static Color get booked => BookingsColors.greenFill;

  // The player home's text sizes: a price, a name, a chip and a venue's
  // address there are the same as a total, a customer, a tab and a note here.
  static const double large = AppDimens.fontBodyTextLarge;
  static const double medium = AppDimens.fontBodyTextMedium;
  static const double label = 12.5;
  static const double small = AppDimens.fontBodyTextSmall;

  /// Text in the player home's typeface.
  static TextStyle text({
    required double size,
    Color? color,
    FontWeight weight = FontWeight.w400,
    double height = 1.4,
  }) => TextStyle(
    fontFamily: 'Figtree',
    // Figtree has no Devanagari, for Nepali and Hindi.
    fontFamilyFallback: _fallback,
    fontSize: size,
    fontWeight: weight,
    color: color ?? HomeHeaderColors.ink,
    height: height,
    letterSpacing: 0,
  );

  static final List<String> _fallback = <String>[
    ?GoogleFonts.poppins().fontFamily,
  ];
}

String opsRupees(num amount) => Money.npr(amount).replaceFirst('NPR', 'Rs');

/// "Poush 10 – 16, 2083", for the seven days from [start].
String opsWeekRange(DateTime start, {bool withYear = false}) {
  final DateTime end = DateTime(start.year, start.month, start.day + 6);
  final String startMonth = AppDateFormat.monthShort(start);
  final String endMonth = AppDateFormat.monthShort(end);
  final String a = '$startMonth ${AppDateFormat.day(start)}';
  final String b = endMonth == startMonth
      ? AppDateFormat.day(end)
      : '$endMonth ${AppDateFormat.day(end)}';
  return withYear ? '$a – $b, ${AppDateFormat.year(end)}' : '$a – $b';
}

/// Whether a booked slot still has money to come in.
bool opsOwes(OpsCell cell) =>
    cell.kind == OpsCellKind.booked && cell.payment != OpsPaymentState.paid;

/// Whether a booking still waits for an answer or for money.
class OpsBookingState extends StatelessWidget {
  const OpsBookingState(
    this.cell, {
    this.textColor,
    super.key,
    this.size = OpsHomeStyle.label,
    this.dot = 8,
  });

  final OpsCell cell;
  final double size;
  final double dot;

  /// The words' colour on a coloured fill; the dot keeps the status colour.
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final bool pending = cell.phase == OpsBookingPhase.pending;
    final bool open = pending || opsOwes(cell);
    final (Color mark, Color ink) = BookingsColors.status(
      open ? BookingStatus.pending : BookingStatus.confirmed,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: dot,
          height: dot,
          decoration: BoxDecoration(color: mark, shape: BoxShape.circle),
        ),
        SizedBox(width: dot * 0.75),
        Flexible(
          child: Text(
            pending
                ? StringConstants.pending
                : open
                ? StringConstants.paymentDue
                : StringConstants.paid,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OpsHomeStyle.text(
              size: size,
              color: textColor ?? ink,
              weight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// A square button of the page's header, or a bare one without [boxed].
class OpsIconButton extends StatelessWidget {
  const OpsIconButton({
    super.key,
    required this.glyph,
    required this.tooltip,
    required this.onPressed,
    this.boxed = true,
  });

  final BookingsGlyph glyph;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool boxed;

  static const double size = 44;

  /// A bare one sits in a line of text and stays close to its height.
  static const double bareHeight = 36;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(12);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        child: Material(
          color: boxed ? BookingsColors.surface : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: boxed
                ? BorderSide(color: BookingsColors.cardBorder)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: SizedBox(
              width: size,
              height: boxed ? size : bareHeight,
              child: Center(
                child: BookingsIcon(
                  glyph,
                  size: 20,
                  color: HomeHeaderColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
