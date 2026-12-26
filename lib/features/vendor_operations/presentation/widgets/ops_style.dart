import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

typedef OpsBookingTap = void Function(BookingModel booking);

@immutable
class OpsCellStyle {
  const OpsCellStyle({
    required this.label,
    required this.icon,
    required this.background,
    required this.border,
    required this.foreground,
    this.solid = false,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color border;
  final Color foreground;

  final bool solid;
}

OpsCellStyle opsPhaseStyle(OpsBookingPhase phase) {
  switch (phase) {
    case OpsBookingPhase.pending:
      return OpsCellStyle(
        label: StringConstants.pending,
        icon: Icons.hourglass_top_rounded,
        background: LightColor.warningLightColor,
        border: LightColor.warningColor.withValues(alpha: 0.6),
        foreground: LightColor.onWarningLightColor,
      );
    case OpsBookingPhase.confirmed:
      return OpsCellStyle(
        label: StringConstants.confirmed,
        icon: Icons.event_available_rounded,
        background: LightColor.blueLightColor,
        border: LightColor.blueColor.withValues(alpha: 0.55),
        foreground: LightColor.onBlueLightColor,
      );
    case OpsBookingPhase.inProgress:
      return OpsCellStyle(
        label: StringConstants.inProgress,
        icon: Icons.play_circle_fill_rounded,
        background: LightColor.purpleLightColor,
        border: LightColor.purpleColor.withValues(alpha: 0.6),
        foreground: LightColor.purpleColor,
      );
    case OpsBookingPhase.completed:
      return OpsCellStyle(
        label: StringConstants.completed,
        icon: Icons.task_alt_rounded,
        background: LightColor.greenLightColor,
        border: LightColor.successColor.withValues(alpha: 0.55),
        foreground: LightColor.onGreenLightColor,
      );
  }
}

String opsPaymentLabel(OpsPaymentState state) {
  switch (state) {
    case OpsPaymentState.paid:
      return StringConstants.paid;
    case OpsPaymentState.partial:
      return StringConstants.partlyPaid;
    case OpsPaymentState.unpaid:
      return StringConstants.unpaid;
  }
}

Color opsPaymentColor(OpsPaymentState state) {
  switch (state) {
    case OpsPaymentState.paid:
      return LightColor.successColor;
    case OpsPaymentState.partial:
      return LightColor.warningColor;
    case OpsPaymentState.unpaid:
      return LightColor.redColor;
  }
}

IconData opsPaymentIcon(OpsPaymentState state) {
  switch (state) {
    case OpsPaymentState.paid:
      return Icons.check_circle_rounded;
    case OpsPaymentState.partial:
      return Icons.timelapse_rounded;
    case OpsPaymentState.unpaid:
      return Icons.error_outline_rounded;
  }
}

class OpsLiveSlotsNotice extends StatelessWidget {
  const OpsLiveSlotsNotice({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
      decoration: BoxDecoration(
        color: LightColor.warningLightColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.cloud_off_rounded,
            size: 16,
            color: LightColor.onWarningLightColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              StringConstants.liveSlotsDidNotLoad,
              style: TextStyle(
                fontSize: 11.5,
                color: LightColor.onWarningLightColor,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(StringConstants.retry)),
        ],
      ),
    );
  }
}

/// A [SliverLayoutBuilder] that only rebuilds its subtree when [select]'s
/// result for the cross-axis extent changes (or this widget is rebuilt).
///
/// A plain [SliverLayoutBuilder] re-runs its builder on every frame of a
/// scroll, because [SliverConstraints] carry the scroll offset. Every widget it
/// returns is new, so the whole subtree below it was rebuilt on every frame.
/// Returning the same widget instance lets the framework skip that subtree.
///
/// Anything [builder] reads from an inherited widget must come from the
/// parent's context, so that a change rebuilds the parent and with it this
/// widget.
class OpsSliverWidthBuilder<T> extends StatefulWidget {
  const OpsSliverWidthBuilder({
    super.key,
    required this.select,
    required this.builder,
  });

  final T Function(double crossAxisExtent) select;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<OpsSliverWidthBuilder<T>> createState() =>
      _OpsSliverWidthBuilderState<T>();
}

class _OpsSliverWidthBuilderState<T> extends State<OpsSliverWidthBuilder<T>> {
  Widget? _child;
  T? _value;

  @override
  void didUpdateWidget(covariant OpsSliverWidthBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _child = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _child = null;
  }

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (BuildContext context, SliverConstraints constraints) {
        final T value = widget.select(constraints.crossAxisExtent);
        final Widget? cached = _child;
        if (cached != null && value == _value) return cached;
        _value = value;
        return _child = widget.builder(context, value);
      },
    );
  }
}
