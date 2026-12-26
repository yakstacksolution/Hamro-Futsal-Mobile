import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';

/// Side margin of everything on the phone bookings page.
const double kBookingsMargin = 20;

/// "Bookings", the page's title.
class BookingsTitleRow extends StatelessWidget {
  const BookingsTitleRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        StringConstants.bookings,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: bookingsText(
          context,
          size: 22,
          color: BookingsColors.ink,
          weight: FontWeight.w700,
          height: 1.25,
          spacing: -0.3,
        ),
      ),
    );
  }
}

/// The vendor's floating button to add a walk-in, above the bottom bar.
class AddBookingButton extends StatelessWidget {
  const AddBookingButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const double height = 48;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: FloatingActionButton.extended(
        heroTag: 'add-booking-button',
        onPressed: onPressed,
        backgroundColor: BookingsColors.greenFill,
        foregroundColor: Colors.white,
        // Enough to lift it off the cards that scroll beneath.
        elevation: 3,
        highlightElevation: 3,
        extendedPadding: const EdgeInsets.fromLTRB(17, 0, 20, 0),
        extendedIconLabelSpacing: 8,
        shape: const StadiumBorder(),
        icon: const BookingsIcon(
          BookingsGlyph.plus,
          size: 17,
          color: Colors.white,
        ),
        label: Text(
          StringConstants.addBooking,
          style: bookingsText(
            context,
            size: 14,
            color: Colors.white,
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Venue bookings | My bookings. The white pill follows the pages' own
/// controller, so it slides along with a swipe.
class BookingsListSwitch extends StatelessWidget {
  const BookingsListSwitch({
    super.key,
    required this.controller,
    required this.labels,
  });

  final TabController controller;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BookingsColors.segment,
        borderRadius: BorderRadius.circular(12),
      ),
      child: AnimatedBuilder(
        animation: controller.animation!,
        builder: (BuildContext context, _) {
          final double at = controller.animation!.value;
          return Stack(
            children: <Widget>[
              Align(
                alignment: Alignment(
                  labels.length < 2 ? 0 : at / (labels.length - 1) * 2 - 1,
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / labels.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: BookingsColors.surface,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ),
              Row(
                children: <Widget>[
                  for (int i = 0; i < labels.length; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: controller.index == i,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => controller.animateTo(i),
                          child: Center(
                            child: Text(
                              labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: bookingsText(
                                context,
                                size: 14,
                                color: Color.lerp(
                                  BookingsColors.ink,
                                  BookingsColors.segmentMuted,
                                  (at - i).abs().clamp(0, 1).toDouble(),
                                )!,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// All · Pending 1 · Confirmed 2 · … with a line under the selected one.
class BookingsStatusTabs extends StatefulWidget {
  const BookingsStatusTabs({
    super.key,
    required this.labels,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;

  /// Null for a tab without a number, or while it is not known yet. Zero is
  /// not shown either.
  final List<int?> counts;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  State<BookingsStatusTabs> createState() => _BookingsStatusTabsState();
}

class _BookingsStatusTabsState extends State<BookingsStatusTabs> {
  late final List<GlobalKey> _keys = <GlobalKey>[
    for (int i = 0; i < widget.labels.length; i++) GlobalKey(),
  ];

  @override
  void didUpdateWidget(BookingsStatusTabs old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? tab = _keys[widget.selected].currentContext;
      if (!mounted || tab == null) return;
      Scrollable.ensureVisible(
        tab,
        alignment: 0.5,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: BookingsColors.cardBorder)),
      ),
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: SingleChildScrollView(
          key: const Key('booking-status-tabs'),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          // Half the gap between tabs is part of each tab's touch area.
          padding: const EdgeInsets.symmetric(horizontal: kBookingsMargin - 10),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < widget.labels.length; i++) _tab(context, i),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int i) {
    final bool isSelected = i == widget.selected;
    final int? count = widget.counts[i];
    final Color color = isSelected
        ? BookingsColors.green
        : BookingsColors.muted;
    return Semantics(
      key: _keys[i],
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onSelected(i);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Container(
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                // Kept while unselected, so the label never shifts.
                top: const BorderSide(color: Colors.transparent, width: 3),
                bottom: BorderSide(
                  color: isSelected ? color : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Text.rich(
              TextSpan(
                text: widget.labels[i],
                children: <InlineSpan>[
                  if (count != null && count > 0)
                    TextSpan(
                      text: ' $count',
                      style: const TextStyle(fontWeight: FontWeight.w400),
                    ),
                ],
              ),
              maxLines: 1,
              style: bookingsText(
                context,
                size: 14,
                color: color,
                weight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
