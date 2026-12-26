import 'package:flutter/material.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';

class OpponentCard extends StatelessWidget {
  const OpponentCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(17),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: BookingsColors.surface,
      borderRadius: BorderRadius.circular(AppDimens.radiusX14),
      border: Border.all(color: BookingsColors.cardBorder),
    ),
    child: child,
  );
}

/// The feature's one button: filled for the next step, outlined for the rest.
class OpponentButton extends StatelessWidget {
  const OpponentButton({
    super.key,
    required this.label,
    required this.onTap,
    this.outlined = false,
    this.busy = false,
    this.height = 44,
  });

  final String label;
  final VoidCallback? onTap;
  final bool outlined;
  final bool busy;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null && !busy;
    final Color ink = outlined
        ? BookingsColors.ink
        : LightColor.inverseTextColor;
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: enabled ? onTap : null,
        style: TextButton.styleFrom(
          minimumSize: Size(0, height),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          backgroundColor: outlined
              ? BookingsColors.surface
              : BookingsColors.greenFill,
          disabledBackgroundColor: outlined
              ? BookingsColors.surface
              : busy
              ? BookingsColors.greenFill
              : BookingsColors.greenFill.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: outlined
                ? BorderSide(color: BookingsColors.fieldBorder)
                : BorderSide.none,
          ),
        ),
        child: busy
            ? SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: ink),
              )
            : Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: bookingsText(
                  context,
                  size: 14,
                  color: ink,
                  weight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
      ),
    );
  }
}

/// Holds a page's main action at the bottom, on the form's column.
class OpponentBottomBar extends StatelessWidget {
  const OpponentBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: BookingsColors.surface,
      border: Border(top: BorderSide(color: BookingsColors.cardBorder)),
    ),
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
    child: SafeArea(
      top: false,
      // heightFactor 1: a bottom bar must not fill the height it is allowed.
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTabletOrWider ? 760 : double.infinity,
          ),
          child: child,
        ),
      ),
    ),
  );
}

/// A coloured dot and a word: how every status reads.
class OpponentDotLabel extends StatelessWidget {
  const OpponentDotLabel({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: bookingsText(
          context,
          size: 13,
          color: BookingsColors.ink,
          weight: FontWeight.w500,
        ),
      ),
    ],
  );
}

/// The page's sections: words on a line, the current one underlined.
class OpponentSectionTabs extends StatefulWidget {
  const OpponentSectionTabs({
    super.key,
    required this.labels,
    required this.counts,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final List<int> counts;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<OpponentSectionTabs> createState() => _OpponentSectionTabsState();
}

class _OpponentSectionTabsState extends State<OpponentSectionTabs> {
  final Map<int, GlobalKey> _keys = <int, GlobalKey>{};

  @override
  void didUpdateWidget(covariant OpponentSectionTabs old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex == widget.selectedIndex) return;
    // A swipe can select a tab that is scrolled out of sight.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? tab = _keys[widget.selectedIndex]?.currentContext;
      if (!mounted || tab == null) return;
      Scrollable.ensureVisible(
        tab,
        alignment: 0.5,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: BookingsColors.cardBorder)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < widget.labels.length; i++)
            Semantics(
              key: _keys.putIfAbsent(i, GlobalKey.new),
              button: true,
              selected: i == widget.selectedIndex,
              child: InkWell(
                onTap: () => widget.onSelected(i),
                child: Container(
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: i == widget.selectedIndex
                            ? BookingsColors.green
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Text(
                        widget.labels[i],
                        style: bookingsText(
                          context,
                          size: 14,
                          color: i == widget.selectedIndex
                              ? BookingsColors.ink
                              : BookingsColors.muted,
                          weight: i == widget.selectedIndex
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (widget.counts[i] > 0) ...<Widget>[
                        const SizedBox(width: 6),
                        Text(
                          '${widget.counts[i]}',
                          style: bookingsText(
                            context,
                            size: 13,
                            color: i == widget.selectedIndex
                                ? BookingsColors.green
                                : BookingsColors.muted,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class OpponentSectionLabel extends StatelessWidget {
  const OpponentSectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppUtils().getPadding(bottom: AppDimens.paddingX8),
      child: Text(
        text,
        style: bookingsText(
          context,
          size: 16,
          color: BookingsColors.ink,
          weight: FontWeight.w600,
        ),
      ),
    );
  }
}

class OpponentFieldLabel extends StatelessWidget {
  const OpponentFieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppUtils().getPadding(bottom: AppDimens.paddingX8),
      child: Text(
        text,
        style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
          fontWeight: FontWeight.w500,
          color: BookingsColors.muted,
        ),
      ),
    );
  }
}

class OpponentPillChip extends StatelessWidget {
  const OpponentPillChip({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.compact = false,
    this.padding,
  });

  final String label;
  final bool active, compact;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppDimens.radiusX10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimens.radiusX10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: compact ? AppDimens.sizeX36 : AppDimens.sizeX40,
          padding: padding,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? BookingsColors.greenFill : BookingsColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusX10),
            border: Border.all(
              color: active
                  ? BookingsColors.greenFill
                  : BookingsColors.fieldBorder,
            ),
          ),
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyTextSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: active
                  ? LightColor.inverseTextColor
                  : BookingsColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class OpponentPickerRow extends StatelessWidget {
  const OpponentPickerRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: AppUtils().getPadding(
          symmetricHorizontal: AppDimens.paddingX14,
          symmetricVertical: AppDimens.paddingX14,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: BookingsColors.muted),
            const SizedBox(width: AppDimens.paddingX12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.bodyTextSmall?.copyWith(
                      color: BookingsColors.muted,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyTextMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: BookingsColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.paddingX8),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: BookingsColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class OpponentRowDivider extends StatelessWidget {
  const OpponentRowDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingX14),
      child: Divider(height: 1, color: BookingsColors.cardBorder),
    );
  }
}

class OpponentStatusBadge extends StatelessWidget {
  const OpponentStatusBadge({super.key, required this.status, this.label});
  final RequestStatus status;

  final String? label;

  @override
  Widget build(BuildContext context) {
    // A request I sent stays "Pending" until the opponent replies; a timed
    // out request reads as "Closed".
    final (Color dot, String copy) = switch (status) {
      RequestStatus.accepted => (LightColor.successColor, status.label),
      RequestStatus.rejected => (LightColor.redColor, status.label),
      RequestStatus.pending ||
      RequestStatus.sent => (LightColor.warningColor, StringConstants.pending),
      RequestStatus.fresh ||
      RequestStatus.invitationSent => (BookingsColors.green, status.label),
      RequestStatus.pendingApproval => (LightColor.warningColor, status.label),
      RequestStatus.draft => (BookingsColors.muted, status.label),
      RequestStatus.expired ||
      RequestStatus.cancelled => (BookingsColors.muted, StringConstants.closed),
    };
    // The server's word wins when the row carried one; the tone above still
    // comes from the lifecycle status.
    final String text = (label?.trim().isNotEmpty ?? false)
        ? label!.trim()
        : copy;
    return OpponentDotLabel(label: text, color: dot);
  }
}

abstract final class OpponentLayout {
  static const double _minCardWidth = 440;
  static const double gap = 16;
  static const double requestCardMinWidth = 340;

  static double maxContentWidth(BuildContext context) => context.isDesktop
      ? 1200
      : context.isTablet
      ? 760
      : double.infinity;

  static int gridColumns(
    BuildContext context,
    double width, {
    double minCardWidth = _minCardWidth,
  }) {
    if (!context.isTabletOrWider) return 1;
    return columnsFor(
      availableWidth: width,
      minItemWidth: minCardWidth,
      spacing: gap,
      maxColumns: 3,
    );
  }
}

class OpponentGridRow extends StatelessWidget {
  const OpponentGridRow({
    super.key,
    required this.children,
    required this.columns,
    this.equalHeight = false,
  });

  final List<Widget> children;
  final int columns;
  final bool equalHeight;

  @override
  Widget build(BuildContext context) {
    final Widget row = Row(
      crossAxisAlignment: equalHeight
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < columns; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: OpponentLayout.gap),
          Expanded(
            child: i < children.length ? children[i] : const SizedBox.shrink(),
          ),
        ],
      ],
    );
    return equalHeight ? IntrinsicHeight(child: row) : row;
  }
}

/// One choice in a short list of choices: icon, title, one-line hint, radio.
class OpponentOptionTile extends StatelessWidget {
  const OpponentOptionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: BookingsColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusX12),
          side: BorderSide(
            color: selected
                ? LightColor.secondaryColor
                : BookingsColors.cardBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.paddingX14),
            child: Row(
              children: <Widget>[
                Icon(
                  icon,
                  size: 22,
                  color: selected
                      ? LightColor.secondaryColor
                      : BookingsColors.muted,
                ),
                const SizedBox(width: AppDimens.paddingX12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: textTheme.bodyTextMedium?.copyWith(
                          color: BookingsColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppDimens.sizeX2),
                      Text(
                        subtitle,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: BookingsColors.muted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimens.paddingX8),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected
                      ? LightColor.secondaryColor
                      : BookingsColors.muted,
                  size: AppDimens.sizeX20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
