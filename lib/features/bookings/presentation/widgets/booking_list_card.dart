import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_card_labels.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:shimmer/shimmer.dart';

/// One booking on the phone: when, who and where, and how the payment stands.
class BookingListCard extends StatelessWidget {
  const BookingListCard({
    super.key,
    required this.booking,
    required this.forVendor,
    this.onTap,
    this.nameTheDay = false,
    this.showId = true,
    this.isDeciding = false,
    this.onDecline,
    this.onConfirm,
    this.onProducts,
    this.onComplete,
  });

  final BookingModel booking;

  /// A vendor reads who booked; a player reads which venue.
  final bool forVendor;

  /// Whether "Today" or "Tomorrow" goes before the date, for cards that are
  /// not already under such a heading.
  final bool nameTheDay;

  /// Off where the booking's ID is given next to the card.
  final bool showId;
  final VoidCallback? onTap;

  /// Shown together, as buttons, when both are given.
  final VoidCallback? onDecline;
  final VoidCallback? onConfirm;

  /// The same place on a confirmed booking: sell add-ons, or close it out.
  final VoidCallback? onProducts;
  final VoidCallback? onComplete;

  /// While the answer is on its way neither button can be pressed again.
  final bool isDeciding;

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    final BookingCardLabels labels = BookingCardLabels(
      booking,
      forVendor: forVendor,
      nameTheDay: nameTheDay,
    );
    final Widget? actions = _actions();
    return Material(
      color: BookingsColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: BorderSide(color: BookingsColors.cardBorder),
      ),
      // Only the ink needs the rounded corners. Clipping the whole card would
      // cost a path clip per card on every frame of a scroll.
      child: InkWell(
        onTap: onTap,
        borderRadius: _radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _When(labels, showId: showId),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: BookingsColors.divider,
                ),
              ),
              _WhoAndPayment(labels),
              if (labels.kind.isNotEmpty ||
                  labels.bookedOn.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                // How it was booked, then when.
                _Ends(labels.kind, labels.bookedOn),
              ],
              if (actions != null) ...<Widget>[
                const SizedBox(height: 14),
                actions,
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Answer a request, or sell add-ons and close a confirmed booking.
  Widget? _actions() {
    if (onDecline != null && onConfirm != null) {
      return _ActionPair(
        _CardButton(
          key: Key('decline-booking-${booking.id}'),
          label: StringConstants.decline,
          onPressed: isDeciding ? null : onDecline,
        ),
        _CardButton(
          key: Key('confirm-booking-${booking.id}'),
          label: StringConstants.confirm,
          onPressed: isDeciding ? null : onConfirm,
          filled: true,
          isBusy: isDeciding,
        ),
      );
    }
    if (onProducts != null && onComplete != null) {
      return _ActionPair(
        _CardButton(
          key: Key('products-booking-${booking.id}'),
          // Once some are sold, how many matters more.
          label: booking.extraItemsCount > 0
              ? '${StringConstants.products} (${booking.extraItemsCount})'
              : StringConstants.addProducts,
          onPressed: onProducts,
        ),
        _CardButton(
          key: Key('complete-booking-${booking.id}'),
          label: StringConstants.completeSetup,
          onPressed: onComplete,
          filled: true,
        ),
      );
    }
    return null;
  }
}

/// The card's four text styles, so that each means one thing.
abstract final class _CardText {
  /// The time: what a list of bookings is read by.
  static TextStyle time(BuildContext context) => bookingsText(
    context,
    size: 17,
    color: BookingsColors.ink,
    weight: FontWeight.w700,
    height: 1.25,
  );

  /// The customer and the total.
  static TextStyle strong(BuildContext context) => bookingsText(
    context,
    size: 15,
    color: BookingsColors.ink,
    weight: FontWeight.w600,
  );

  /// What needs noticing: the status, and what is still to be paid.
  static TextStyle state(BuildContext context, Color color) =>
      bookingsText(context, size: 13, color: color, weight: FontWeight.w600);

  static TextStyle detail(BuildContext context) =>
      bookingsText(context, size: 13, color: BookingsColors.muted);
}

/// The time, the day and the sport, with the status and the booking's ID
/// beside them.
class _When extends StatelessWidget {
  const _When(this.labels, {required this.showId});

  final BookingCardLabels labels;
  final bool showId;

  @override
  Widget build(BuildContext context) {
    final (Color dot, Color ink) = BookingsColors.status(labels.booking.status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              // Shrinks when tight: the end time must never be cut.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  labels.time,
                  maxLines: 1,
                  style: _CardText.time(context),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(labels.status, style: _CardText.state(context, ink)),
          ],
        ),
        const SizedBox(height: 2),
        _Ends(labels.day, showId ? labels.booking.bookingRef : ''),
      ],
    );
  }
}

/// Who and where on the left; the total and what is left of it on the right.
class _WhoAndPayment extends StatelessWidget {
  const _WhoAndPayment(this.labels);

  final BookingCardLabels labels;

  @override
  Widget build(BuildContext context) {
    // The colours of "pending" and "confirmed": still open, or settled.
    final (_, Color paymentInk) = BookingsColors.status(
      labels.due > 0 ? BookingStatus.pending : BookingStatus.confirmed,
    );
    return Column(
      children: <Widget>[
        _Line(
          left: labels.title,
          leftStyle: _CardText.strong(context),
          right: labels.total,
          rightStyle: _CardText.strong(context),
        ),
        const SizedBox(height: 2),
        _Line(
          left: labels.place,
          leftStyle: _CardText.detail(context),
          right: labels.payment,
          rightStyle: _CardText.state(context, paymentInk),
        ),
      ],
    );
  }
}

/// Two details at the ends of a line, or on two lines when a small phone
/// cannot hold both on one: neither is ever cut short.
class _Ends extends StatelessWidget {
  const _Ends(this.start, this.end);

  final String start;
  final String end;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = _CardText.detail(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      runSpacing: 2,
      children: <Widget>[
        if (start.isNotEmpty) Text(start, style: style),
        if (end.isNotEmpty) Text(end, style: style),
      ],
    );
  }
}

/// Two texts at the ends of a line. The left one gives way when it is tight.
class _Line extends StatelessWidget {
  const _Line({
    required this.left,
    required this.leftStyle,
    required this.right,
    required this.rightStyle,
  });

  final String left;
  final TextStyle leftStyle;
  final String right;
  final TextStyle rightStyle;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: Text(
          left,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: leftStyle,
        ),
      ),
      if (right.isNotEmpty) ...<Widget>[
        const SizedBox(width: 12),
        Text(right, maxLines: 1, style: rightStyle),
      ],
    ],
  );
}

class _ActionPair extends StatelessWidget {
  const _ActionPair(this.left, this.right);

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(child: left),
      const SizedBox(width: 10),
      Expanded(child: right),
    ],
  );
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.isBusy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final bool isBusy;

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(10));

  @override
  Widget build(BuildContext context) {
    final Color ink = filled ? Colors.white : BookingsColors.ink;
    // Drawn on the card's own Material. An OutlinedButton brings its own, with
    // animations for each state, and two of them doubled the cost of a card
    // scrolling into view.
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      child: Ink(
        decoration: BoxDecoration(
          color: !filled
              ? BookingsColors.surface
              : onPressed == null
              ? BookingsColors.greenFill.withValues(alpha: 0.7)
              : BookingsColors.greenFill,
          // On both, so that the two are the same height.
          border: Border.all(
            color: filled ? Colors.transparent : BookingsColors.fieldBorder,
          ),
          borderRadius: _radius,
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: _radius,
          child: ConstrainedBox(
            // 40 with the border.
            constraints: const BoxConstraints(minHeight: 38),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                heightFactor: 1,
                child: isBusy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: bookingsText(
                          context,
                          size: 14,
                          color: onPressed == null
                              ? ink.withValues(alpha: 0.5)
                              : ink,
                          weight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stands in for the cards while they load.
class BookingListSkeleton extends StatelessWidget {
  const BookingListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget bone(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: LightColor.skeletonBaseColor,
        borderRadius: BorderRadius.circular(4),
      ),
    );
    Widget line(double left, double right, double height) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[bone(left, height), bone(right, height)],
    );
    return Semantics(
      label: StringConstants.loadingBookings,
      child: ExcludeSemantics(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          itemCount: 4,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: BookingsColors.surface,
              borderRadius: BookingListCard._radius,
              border: Border.all(color: BookingsColors.cardBorder),
            ),
            child: Shimmer.fromColors(
              baseColor: LightColor.skeletonBaseColor,
              highlightColor: LightColor.skeletonHighlightColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  line(136, 74, 17),
                  const SizedBox(height: 8),
                  line(150, 84, 12),
                  const SizedBox(height: 20),
                  line(110, 76, 14),
                  const SizedBox(height: 8),
                  line(150, 90, 12),
                  const SizedBox(height: 24),
                  line(100, 130, 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
