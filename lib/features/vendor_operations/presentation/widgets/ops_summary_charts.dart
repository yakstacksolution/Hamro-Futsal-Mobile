import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/app_theme_controller.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_home_style.dart';

/// The summary as two rings: how much of the open time is booked, and how the
/// bookings are paid. Every number is written beside its ring.
class OpsSummaryCharts extends StatelessWidget {
  const OpsSummaryCharts({super.key, required this.summary});

  /// Null while it is being read.
  final OpsSummary? summary;

  /// From here on each ring has half the width to itself.
  static const double _roomy = 440;

  static bool get _isDark => AppThemeController.instance.isDark;

  // Told apart by colour-blind readers too, on the card in either theme.
  static const Color _booked = Color(0xFF2C7969);
  static Color get _available =>
      _isDark ? const Color(0xFF7FBFA5) : const Color(0xFFA9D8C3);
  static const Color _paid = Color(0xFF1F8A5B);
  static Color get _partial =>
      _isDark ? const Color(0xFFCC8B26) : const Color(0xFFD9962A);
  static const Color _unpaid = Color(0xFFD03B3B);

  @override
  Widget build(BuildContext context) {
    final OpsSummary? s = summary;
    String number(int? value) => value == null ? '–' : '$value';
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double size = c.maxWidth < 290 ? 48 : 64;
        final Widget time = _Ring(
          size: size,
          center: s == null ? '–' : '${(s.occupancy * 100).round()}%',
          // By time, like the percentage; what is gone unbooked stays empty.
          total: s?.sellableMinutes ?? 0,
          parts: <(int, Color)>[
            (s?.bookedMinutes ?? 0, _booked),
            (s?.availableMinutes ?? 0, _available),
          ],
          keys: <(String, String, Color)>[
            (number(s?.bookingCount), StringConstants.booked, _booked),
            (number(s?.availableSlots), StringConstants.available, _available),
          ],
        );
        final Widget payments = _Ring(
          size: size,
          center: number(s?.bookingCount),
          total: s?.bookingCount ?? 0,
          parts: <(int, Color)>[
            (s?.countOf(OpsPaymentState.paid) ?? 0, _paid),
            (s?.countOf(OpsPaymentState.partial) ?? 0, _partial),
            (s?.countOf(OpsPaymentState.unpaid) ?? 0, _unpaid),
          ],
          keys: <(String, String, Color)>[
            (
              number(s?.countOf(OpsPaymentState.paid)),
              StringConstants.paid,
              _paid,
            ),
            (
              number(s?.countOf(OpsPaymentState.partial)),
              StringConstants.partial,
              _partial,
            ),
            (
              number(s?.countOf(OpsPaymentState.unpaid)),
              StringConstants.unpaid,
              _unpaid,
            ),
          ],
        );
        if (c.maxWidth >= _roomy) {
          return Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: time,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: payments,
                ),
              ),
            ],
          );
        }
        // The full width; longer words shrink it all evenly.
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: c.maxWidth),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 12,
              children: <Widget>[time, payments],
            ),
          ),
        );
      },
    );
  }
}

/// A ring with its number in the middle and its key beside it.
class _Ring extends StatelessWidget {
  const _Ring({
    required this.size,
    required this.center,
    required this.total,
    required this.parts,
    required this.keys,
  });

  final double size;
  final String center;
  final int total;
  final List<(int, Color)> parts;
  final List<(String, String, Color)> keys;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(
              total: total,
              parts: parts,
              track: OpsHomeStyle.track,
            ),
            child: Padding(
              padding: const EdgeInsets.all(11),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  center,
                  style: OpsHomeStyle.text(
                    size: OpsHomeStyle.medium,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      SizedBox(width: size < 64 ? 7 : 10),
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (String value, String label, Color color) in keys)
            _KeyLine(value: value, label: label, color: color),
        ],
      ),
    ],
  );
}

class _KeyLine extends StatelessWidget {
  const _KeyLine({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: OpsHomeStyle.text(
            size: OpsHomeStyle.label,
            weight: FontWeight.w700,
            height: 1.6,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: OpsHomeStyle.text(
            size: OpsHomeStyle.small,
            color: HomeHeaderColors.inkMuted,
            height: 1.6,
          ),
        ),
      ],
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.total,
    required this.parts,
    required this.track,
  });

  final int total;
  final List<(int, Color)> parts;
  final Color track;

  static const double _stroke = 8;

  /// Between two parts, so that they do not run into each other.
  static const double _gap = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = (size.shortestSide - _stroke) / 2;
    final Rect circle = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    canvas.drawArc(circle, 0, math.pi * 2, false, paint..color = track);

    final List<(int, Color)> shown = <(int, Color)>[
      for (final (int, Color) part in parts)
        if (part.$1 > 0) part,
    ];
    final int sum = shown.fold(0, (int s, (int, Color) p) => s + p.$1);
    // Bookings outside the opening hours can come to more than the total.
    final int whole = math.max(total, sum);
    if (whole <= 0) return;
    final double gap = shown.length > 1 ? _gap / radius : 0;
    double from = -math.pi / 2;
    for (final (int value, Color color) in shown) {
      final double sweep = math.pi * 2 * value / whole;
      canvas.drawArc(
        circle,
        from + gap / 2,
        // A small part still shows.
        math.max(sweep - gap, 0.04),
        false,
        paint..color = color,
      );
      from += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.total != total ||
      old.track != track ||
      old.parts.length != parts.length ||
      Iterable<int>.generate(
        parts.length,
      ).any((int i) => old.parts[i] != parts[i]);
}
