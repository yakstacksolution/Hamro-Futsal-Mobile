import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/date_format.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';

/// Receipts the server takes: jpg, jpeg, png or pdf, up to 5 MB.
const List<String> kServiceProofTypes = <String>['jpg', 'jpeg', 'png', 'pdf'];
const int kServiceProofMaxMb = 5;

/// Server label first; the app's own wording when the server sends none.
String coverageLabel(CoverageStatus status, [String serverLabel = '']) {
  if (serverLabel.trim().isNotEmpty) return serverLabel.trim();
  return switch (status) {
    CoverageStatus.trial => StringConstants.freeTrial,
    CoverageStatus.active => StringConstants.planActive,
    CoverageStatus.scheduled => StringConstants.planScheduled,
    CoverageStatus.expired => StringConstants.planExpired,
    CoverageStatus.none => StringConstants.noPlan,
  };
}

Color coverageColor(CoverageStatus status) => switch (status) {
  CoverageStatus.trial => LightColor.blueColor,
  CoverageStatus.active => LightColor.brandTextColor,
  CoverageStatus.scheduled => LightColor.warningColor,
  CoverageStatus.expired => LightColor.redColor,
  CoverageStatus.none => LightColor.hintTextColor,
};

/// "Free trial · 18 days left", "Plan scheduled · Starts 5 Jan 2027",
/// "Plan expired · Ended 22 Nov 2026", "No plan".
String venueCoverageLine(VenueCoverage venue) {
  final String label = coverageLabel(venue.status, venue.statusLabel);
  final String? detail = switch (venue.status) {
    CoverageStatus.trial ||
    CoverageStatus.active => StringConstants.daysLeft(venue.daysLeft),
    CoverageStatus.scheduled =>
      venue.next?.startsOn == null
          ? null
          : StringConstants.startsOnDate(DateFmt.date(venue.next!.startsOn!)),
    CoverageStatus.expired =>
      venue.endedOn == null
          ? null
          : StringConstants.endedOnDate(DateFmt.date(venue.endedOn!)),
    CoverageStatus.none => null,
  };
  return detail == null ? label : '$label · $detail';
}

String paymentStatusLabel(SubscriptionPayment payment) {
  if (payment.statusLabel.isNotEmpty) return payment.statusLabel;
  return switch (payment.status) {
    SubscriptionPaymentStatus.pending => StringConstants.underReview,
    SubscriptionPaymentStatus.verified => StringConstants.verified,
    SubscriptionPaymentStatus.rejected => StringConstants.rejected,
  };
}

Color paymentStatusColor(SubscriptionPaymentStatus status) => switch (status) {
  SubscriptionPaymentStatus.pending => LightColor.warningColor,
  SubscriptionPaymentStatus.verified => LightColor.brandTextColor,
  SubscriptionPaymentStatus.rejected => LightColor.redColor,
};

/// "3 Dec 2026 – 20 Jun 2027", in the user's calendar.
String servicePeriod(DateTime? start, DateTime? end) {
  if (start == null && end == null) return '';
  if (start == null) return DateFmt.date(end!);
  if (end == null) return DateFmt.date(start);
  return '${DateFmt.date(start)} – ${DateFmt.date(end)}';
}

/// The green card from the overview's `summary`: status, days left with the
/// upgrade button beside it, one line of detail, the bar, and the server's
/// renewal line when there is one.
class ServiceStatusCard extends StatelessWidget {
  const ServiceStatusCard({
    super.key,
    required this.summary,
    required this.onUpgrade,
  });

  final SubscriptionSummary summary;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final bool covered = summary.isCovered;
    final Color onBrand = LightColor.onBrandSurface;
    final Color muted = onBrand.withValues(alpha: 0.8);
    final String label = coverageLabel(summary.state, summary.stateLabel);
    final String headline = covered
        ? StringConstants.daysLeft(summary.daysLeft)
        : summary.endsOn != null
        ? StringConstants.endedOnDate(DateFmt.date(summary.endsOn!))
        : label;
    final DateTime? until = summary.coveredUntil ?? summary.endsOn;
    final String detail = <String>[
      if (summary.venue != null)
        covered && until != null
            ? '${summary.venue!.name} · ${StringConstants.endsOnDate(DateFmt.date(until))}'
            : summary.venue!.name,
      StringConstants.venuesCoveredCount(
        summary.venuesCovered,
        summary.venuesTotal,
      ),
    ].join('  ·  ');

    return Container(
      key: const Key('service-status-card'),
      padding: const EdgeInsets.fromLTRB(
        AppDimens.paddingX16,
        AppDimens.paddingX14,
        AppDimens.paddingX16,
        AppDimens.paddingX14,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[LightColor.secondaryColor, LightColor.primaryDark],
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: LightColor.shadowOf(0.16),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          covered
                              ? Icons.workspace_premium_outlined
                              : Icons.error_outline_rounded,
                          size: AppDimens.sizeX14,
                          color: muted,
                        ),
                        const SizedBox(width: AppDimens.paddingX4),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyTextSmall?.copyWith(
                              color: muted,
                              fontSize: AppDimens.fontBodySubTitle,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.headingSmall?.copyWith(
                        color: onBrand,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.paddingX12),
              Material(
                color: onBrand,
                borderRadius: BorderRadius.circular(AppDimens.radiusX8),
                child: InkWell(
                  key: const Key('service-upgrade-button'),
                  onTap: onUpgrade,
                  borderRadius: BorderRadius.circular(AppDimens.radiusX8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingX12,
                      vertical: AppDimens.paddingX8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.upgrade_rounded,
                          size: AppDimens.sizeX16,
                          color: LightColor.secondaryColor,
                        ),
                        const SizedBox(width: AppDimens.paddingX4),
                        Text(
                          summary.needsRenewal && !covered
                              ? StringConstants.renewPlan
                              : StringConstants.upgradePlan,
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: LightColor.secondaryColor,
                            fontSize: AppDimens.fontBodySubTitle,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX6),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyTextSmall?.copyWith(
              color: onBrand.withValues(alpha: 0.75),
              fontSize: AppDimens.fontBodySubTitle,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (covered) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX10),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radiusX8),
              child: LinearProgressIndicator(
                value: coverageRemainingFraction(
                  summary.state,
                  summary.daysLeft,
                ),
                minHeight: 4,
                backgroundColor: onBrand.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(onBrand),
              ),
            ),
          ],
          if (summary.message != null) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX8),
            Text(
              summary.message!,
              style: textTheme.bodyTextSmall?.copyWith(
                color: onBrand,
                fontSize: AppDimens.fontBodySubTitle,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Three tiles under the hero: on trial, on a paid plan, not covered today.
class ServiceStatsRow extends StatelessWidget {
  const ServiceStatsRow({super.key, required this.counts});

  final SubscriptionCounts counts;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _StatTile(
            label: StringConstants.venuesOnTrial,
            value: '${counts.trial}',
            icon: Icons.hourglass_top_rounded,
            color: LightColor.blueColor,
          ),
        ),
        const SizedBox(width: AppDimens.paddingX8),
        Expanded(
          child: _StatTile(
            label: StringConstants.planActive,
            value: '${counts.active}',
            icon: Icons.verified_outlined,
            color: LightColor.secondaryColor,
          ),
        ),
        const SizedBox(width: AppDimens.paddingX8),
        Expanded(
          child: _StatTile(
            label: StringConstants.notCovered,
            value: '${counts.notCovered}',
            icon: Icons.error_outline_rounded,
            color: LightColor.redColor,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingX12),
      decoration: BoxDecoration(
        color: LightColor.elevatedCardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icon,
            size: AppDimens.sizeX16,
            color: LightColor.categoryAccent(color),
          ),
          const SizedBox(height: AppDimens.paddingX8),
          Text(
            value,
            maxLines: 1,
            style: textTheme.bodyTextSmall?.copyWith(
              color: LightColor.primaryTextColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyTextSmall?.copyWith(
              color: LightColor.hintTextColor,
              fontSize: AppDimens.fontBodySubTitle,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Days left at which a covered venue is flagged as ending soon.
const int kServiceEndingSoonDays = 7;

/// Full length of a paid (active) plan, used as the coverage bar's max.
const int kServicePaidPlanDays = 365;

/// Full length of a trial, used as the coverage bar's max.
const int kServiceTrialDays = 90;

/// How full the coverage bar is: days left out of a fixed full length,
/// 90 days for a trial and 365 for a paid plan. More days left than that
/// (e.g. bonus trial days carried over) still shows a full bar.
double coverageRemainingFraction(CoverageStatus status, int daysLeft) {
  final int max = status == CoverageStatus.trial
      ? kServiceTrialDays
      : kServicePaidPlanDays;
  return (daysLeft / max).clamp(0.0, 1.0);
}

IconData coverageIcon(CoverageStatus status) => switch (status) {
  CoverageStatus.trial => Icons.hourglass_top_rounded,
  CoverageStatus.active => Icons.verified_rounded,
  CoverageStatus.scheduled => Icons.event_rounded,
  CoverageStatus.expired => Icons.error_outline_rounded,
  CoverageStatus.none => Icons.remove_circle_outline_rounded,
};

/// Every venue with its plan: status, how far through it is, when it ends
/// (or starts, or ended), a booked renewal, and any payment under review.
/// Long lists show the first few, most urgent first, with "Show all".
class ServiceCoverageList extends StatefulWidget {
  const ServiceCoverageList({
    super.key,
    required this.venues,
    this.collapsedCount = 5,
  });

  final List<VenueCoverage> venues;
  final int collapsedCount;

  @override
  State<ServiceCoverageList> createState() => _ServiceCoverageListState();
}

class _ServiceCoverageListState extends State<ServiceCoverageList> {
  bool _expanded = false;

  /// Needs attention first: run out, never covered, ending soonest; then the
  /// rest by days left. Ties keep the server's order.
  List<VenueCoverage> get _sorted {
    int rank(VenueCoverage v) => switch (v.status) {
      CoverageStatus.expired => 0,
      CoverageStatus.none => 1,
      CoverageStatus.trial ||
      CoverageStatus.active => v.daysLeft <= kServiceEndingSoonDays ? 2 : 4,
      CoverageStatus.scheduled => 3,
    };
    final List<(int, VenueCoverage)> indexed = <(int, VenueCoverage)>[
      for (int i = 0; i < widget.venues.length; i++) (i, widget.venues[i]),
    ];
    indexed.sort(((int, VenueCoverage) a, (int, VenueCoverage) b) {
      final int byRank = rank(a.$2).compareTo(rank(b.$2));
      if (byRank != 0) return byRank;
      if (a.$2.isCovered && b.$2.isCovered) {
        final int byDays = a.$2.daysLeft.compareTo(b.$2.daysLeft);
        if (byDays != 0) return byDays;
      }
      return a.$1.compareTo(b.$1);
    });
    return <VenueCoverage>[for (final (_, VenueCoverage v) in indexed) v];
  }

  @override
  Widget build(BuildContext context) {
    if (widget.venues.isEmpty) {
      return ServiceCard(
        padding: const EdgeInsets.all(AppDimens.paddingX14),
        child: ServiceHint(StringConstants.noVenuesToCover),
      );
    }
    final List<VenueCoverage> sorted = _sorted;
    final bool collapsible = sorted.length > widget.collapsedCount + 1;
    final List<VenueCoverage> shown = collapsible && !_expanded
        ? sorted.take(widget.collapsedCount).toList()
        : sorted;
    final textTheme = FutsalTheme.getTextTheme(context);
    return ServiceCard(
      child: Material(
        color: LightColor.cardColor,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < shown.length; i++) ...<Widget>[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 0.5,
                    indent: AppDimens.paddingX14,
                    endIndent: AppDimens.paddingX14,
                    color: LightColor.dividerColor,
                  ),
                _CoverageTile(
                  key: Key('service-coverage-${shown[i].id}'),
                  venue: shown[i],
                ),
              ],
              if (collapsible) ...<Widget>[
                Divider(
                  height: 1,
                  thickness: 0.5,
                  color: LightColor.dividerColor,
                ),
                InkWell(
                  key: const Key('service-coverage-toggle'),
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimens.paddingX12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          _expanded
                              ? StringConstants.showLess
                              : StringConstants.showAllCount(sorted.length),
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: LightColor.brandTextColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: AppDimens.paddingX4),
                        Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: AppDimens.sizeX18,
                          color: LightColor.brandTextColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverageTile extends StatelessWidget {
  const _CoverageTile({super.key, required this.venue});

  final VenueCoverage venue;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final CoverageStatus status = venue.status;
    final bool covered =
        status == CoverageStatus.trial || status == CoverageStatus.active;
    final bool endingSoon = covered && venue.daysLeft <= kServiceEndingSoonDays;
    final Color color = endingSoon
        ? LightColor.warningColor
        : coverageColor(status);
    final SubscriptionPeriod? current = venue.current;
    final String planName = current?.packageName ?? '';
    final DateTime? endsOn = venue.coveredUntil ?? current?.endsOn;
    final TextStyle? smallStyle = textTheme.bodyTextSmall?.copyWith(
      color: LightColor.hintTextColor,
      fontSize: AppDimens.fontBodySubTitle,
      fontWeight: FontWeight.w500,
    );

    // The one line under the bar (or in its place) that says what is next.
    final Widget? timing = switch (status) {
      // Side by side when they fit; the date drops below on a narrow card.
      CoverageStatus.trial || CoverageStatus.active => Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppDimens.paddingX8,
        runSpacing: 2,
        children: <Widget>[
          Text(
            StringConstants.daysLeft(venue.daysLeft),
            style: textTheme.bodyTextSmall?.copyWith(
              color: color,
              fontSize: AppDimens.fontBodySubTitle,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (endsOn != null)
            Text(
              StringConstants.endsOnDate(DateFmt.date(endsOn)),
              style: smallStyle,
            ),
        ],
      ),
      CoverageStatus.scheduled =>
        venue.next?.startsOn == null
            ? null
            : _IconLine(
                icon: Icons.event_rounded,
                color: color,
                text: StringConstants.startsOnDate(
                  DateFmt.date(venue.next!.startsOn!),
                ),
              ),
      CoverageStatus.expired => _IconLine(
        icon: Icons.event_busy_rounded,
        color: color,
        text: venue.endedOn == null
            ? coverageLabel(status, venue.statusLabel)
            : StringConstants.endedOnDate(DateFmt.date(venue.endedOn!)),
      ),
      CoverageStatus.none => _IconLine(
        icon: Icons.info_outline_rounded,
        color: LightColor.hintTextColor,
        text: StringConstants.noPlanForVenueYet,
      ),
    };

    final SubscriptionPeriod? renewal = covered ? venue.next : null;

    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingX14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: LightColor.categoryContainer(color),
                  borderRadius: BorderRadius.circular(AppDimens.radiusX10),
                ),
                child: Icon(coverageIcon(status), size: 20, color: color),
              ),
              const SizedBox(width: AppDimens.paddingX12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      venue.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: LightColor.primaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (planName.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.workspace_premium_outlined,
                            size: 13,
                            color: LightColor.iconGrey,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              planName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: smallStyle,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.paddingX8),
              ServiceStatusPill(
                label: coverageLabel(status, venue.statusLabel),
                color: coverageColor(status),
              ),
            ],
          ),
          if (covered && current != null) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX12),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radiusX8),
              child: LinearProgressIndicator(
                // Days left out of 90 (trial) or 365 (paid); full beyond that.
                value: coverageRemainingFraction(status, venue.daysLeft),
                minHeight: 6,
                backgroundColor: LightColor.categoryContainer(color),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
          if (timing != null) ...<Widget>[
            SizedBox(
              height: covered && current != null
                  ? AppDimens.paddingX6
                  : AppDimens.paddingX10,
            ),
            timing,
          ],
          if (endingSoon ||
              renewal?.startsOn != null ||
              venue.hasPendingPayment) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX10),
            Wrap(
              spacing: AppDimens.paddingX6,
              runSpacing: AppDimens.paddingX6,
              children: <Widget>[
                if (endingSoon && renewal == null)
                  _CoverageChip(
                    icon: Icons.notifications_active_outlined,
                    color: LightColor.warningColor,
                    text: StringConstants.endingSoon,
                  ),
                if (renewal?.startsOn != null)
                  _CoverageChip(
                    icon: Icons.autorenew_rounded,
                    color: LightColor.brandTextColor,
                    text: StringConstants.renewalStartsOn(
                      DateFmt.date(renewal!.startsOn!),
                    ),
                  ),
                if (venue.hasPendingPayment)
                  _CoverageChip(
                    icon: Icons.hourglass_top_rounded,
                    color: LightColor.warningColor,
                    text: StringConstants.paymentUnderReview,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 14, color: color),
        const SizedBox(width: AppDimens.paddingX6),
        Expanded(
          child: Text(
            text,
            style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
              color: color,
              fontSize: AppDimens.fontBodySubTitle,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _CoverageChip extends StatelessWidget {
  const _CoverageChip({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingX8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppDimens.radiusX8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
                color: color,
                fontSize: AppDimens.fontBodySubTitle,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Who the money goes to and what it buys, from checkout: each venue with its
/// estimated dates and any trial days carried over, then the total.
class ServicePayToCard extends StatelessWidget {
  const ServicePayToCard({super.key, required this.checkout});

  final SubscriptionCheckout checkout;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingX14),
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                height: 46,
                width: 90,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: LightColor.categoryContainer(
                    LightColor.secondaryColor,
                  ),
                  borderRadius: BorderRadius.circular(AppDimens.radiusX10),
                ),
                child: Icon(
                  Icons.account_balance_rounded,
                  size: 20,
                  color: LightColor.brandTextColor,
                ),
              ),
              const SizedBox(width: AppDimens.paddingX12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      StringConstants.payTo,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: LightColor.hintTextColor,
                        fontSize: AppDimens.fontBodySubTitle,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      checkout.payToName.isNotEmpty
                          ? checkout.payToName
                          : StringConstants.hamroFutsalPvtLtd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextMedium?.copyWith(
                        color: LightColor.primaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX12),
          Divider(height: 1, thickness: 1, color: LightColor.dividerColor),
          const SizedBox(height: AppDimens.paddingX12),
          for (final CheckoutItem item in checkout.items) ...<Widget>[
            _PayRow(label: item.venueName, value: Money.npr(item.amount)),
            if (item.startsOn != null || item.bonusDays > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  <String>[
                    servicePeriod(item.startsOn, item.endsOn),
                    if (item.bonusDays > 0)
                      StringConstants.bonusDays(item.bonusDays),
                  ].where((String s) => s.isNotEmpty).join(' · '),
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: item.bonusDays > 0
                        ? LightColor.successColor
                        : LightColor.hintTextColor,
                    fontSize: AppDimens.fontBodySubTitle,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            const SizedBox(height: AppDimens.paddingX8),
          ],
          _PayRow(
            label: StringConstants.amountToPay,
            value: Money.npr(checkout.total),
            emphasise: true,
          ),
          const SizedBox(height: AppDimens.paddingX8),
          ServiceHint(StringConstants.datesAreEstimates),
        ],
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  const _PayRow({
    required this.label,
    required this.value,
    this.emphasise = false,
  });

  final String label;
  final String value;
  final bool emphasise;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyTextSmall?.copyWith(
              color: LightColor.secondaryTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: AppDimens.paddingX8),
        Text(
          value,
          style: textTheme.bodyTextSmall?.copyWith(
            color: emphasise
                ? LightColor.brandTextColor
                : LightColor.primaryTextColor,
            fontWeight: emphasise ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// A section title ("Manage", "Venue coverage"), with an optional line
/// under it.
class ServiceSectionHeading extends StatelessWidget {
  const ServiceSectionHeading(this.text, {super.key, this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingX4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            text,
            style: textTheme.bodyTextMedium?.copyWith(
              color: LightColor.primaryTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: textTheme.bodyTextSmall?.copyWith(
                color: LightColor.secondaryTextColor,
                fontSize: AppDimens.fontBodySubTitle,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ServiceStepHeader extends StatelessWidget {
  const ServiceStepHeader({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
  });

  final int step;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: AppDimens.sizeX24,
          height: AppDimens.sizeX24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: LightColor.secondaryColor,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$step',
            style: textTheme.bodyMiniSubTitle?.copyWith(
              color: LightColor.onBrandSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: AppDimens.paddingX10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: textTheme.bodyTextMedium?.copyWith(
                  color: LightColor.primaryTextColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: LightColor.secondaryTextColor,
                  fontSize: AppDimens.fontBodySubTitle,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ServiceHint extends StatelessWidget {
  const ServiceHint(this.text, {super.key, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
        color: error ? LightColor.redColor : LightColor.hintTextColor,
        fontSize: AppDimens.fontBodySubTitle,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// A plain bordered card, the container every list on these pages uses.
class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        child: child,
      ),
    );
  }
}

/// The plans from `/auth/packages`: stacked on a phone, side by side from
/// tablet up. Nothing is selected until the vendor picks one.
class ServicePlanPicker extends StatelessWidget {
  const ServicePlanPicker({
    super.key,
    required this.plans,
    required this.selectedId,
    required this.horizontal,
    required this.onChanged,
  });

  final List<ServicePackage> plans;
  final int? selectedId;
  final bool horizontal;
  final ValueChanged<ServicePackage> onChanged;

  @override
  Widget build(BuildContext context) {
    if (plans.isEmpty) {
      return ServiceCard(
        padding: const EdgeInsets.all(AppDimens.paddingX14),
        child: ServiceHint(StringConstants.noPlansAvailable),
      );
    }
    final List<Widget> cards = <Widget>[
      for (final ServicePackage plan in plans)
        _PlanCard(
          key: Key('service-plan-${plan.id}'),
          plan: plan,
          selected: plan.id == selectedId,
          onTap: () => onChanged(plan),
        ),
    ];
    if (!horizontal) {
      return Column(
        children: <Widget>[
          for (int i = 0; i < cards.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppDimens.paddingX10),
            cards[i],
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < cards.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: AppDimens.paddingX12),
            Expanded(child: cards[i]),
          ],
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final ServicePackage plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final Color accent = LightColor.brandTextColor;
    final bool saves = plan.savePercent > 0;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? LightColor.categoryContainer(LightColor.secondaryColor)
            : LightColor.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusX12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(AppDimens.paddingX14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusX12),
              border: Border.all(
                color: selected ? accent : LightColor.dividerColor,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: AppDimens.sizeX20,
                  color: selected ? accent : LightColor.iconGrey,
                ),
                const SizedBox(width: AppDimens.paddingX10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: AppDimens.paddingX6,
                        runSpacing: AppDimens.paddingX4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            plan.name,
                            style: textTheme.bodyTextMedium?.copyWith(
                              color: LightColor.primaryTextColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (plan.badge != null) _Badge(plan.badge!),
                        ],
                      ),
                      if (plan.durationLabel.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          plan.durationLabel,
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: LightColor.secondaryTextColor,
                            fontSize: AppDimens.fontBodySubTitle,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (saves) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          '${StringConstants.pricePerMonth(Money.npr(plan.monthlyFigure))}'
                          ' · ${plan.discountLabel ?? StringConstants.savePercent(plan.savePercent)}',
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: LightColor.successColor,
                            fontSize: AppDimens.fontBodySubTitle,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (plan.description.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppDimens.paddingX4),
                        Text(
                          plan.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: LightColor.hintTextColor,
                            fontSize: AppDimens.fontBodySubTitle,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppDimens.paddingX8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      Money.npr(plan.finalPrice),
                      style: textTheme.bodyTextLarge?.copyWith(
                        color: selected ? accent : LightColor.primaryTextColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      StringConstants.perVenue,
                      style: textTheme.bodyMiniSubTitle?.copyWith(
                        color: LightColor.hintTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingX8,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: LightColor.secondaryColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX20),
      ),
      child: Text(
        text,
        style: FutsalTheme.getTextTheme(context).bodyMiniSubTitle?.copyWith(
          color: LightColor.onBrandSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// "Per venue" / "All at once" — the same segmented look as the operations
/// day/week switch.
class ServiceScopeToggle extends StatelessWidget {
  const ServiceScopeToggle({
    super.key,
    required this.payAll,
    required this.onChanged,
  });

  final bool payAll;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    Widget tab(bool value, String label, IconData icon) {
      final bool selected = value == payAll;
      final Color fg = selected
          ? LightColor.onBrandSurface
          : LightColor.secondaryTextColor;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              height: AppDimens.sizeX36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? LightColor.secondaryColor
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppDimens.radiusX8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: AppDimens.sizeX16, color: fg),
                  const SizedBox(width: AppDimens.paddingX6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextSmall?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX10),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Row(
        children: <Widget>[
          tab(false, StringConstants.payPerVenue, Icons.stadium_outlined),
          const SizedBox(width: 3),
          tab(true, StringConstants.payAllAtOnce, Icons.select_all_rounded),
        ],
      ),
    );
  }
}

/// The venues to pay for. A venue with a payment under review cannot be
/// picked; "All at once" ticks every other one.
class ServiceVenueList extends StatelessWidget {
  const ServiceVenueList({
    super.key,
    required this.venues,
    required this.price,
    required this.payAll,
    required this.picked,
    required this.onToggle,
  });

  final List<VenueCoverage> venues;
  final double price;
  final bool payAll;
  final Set<int> picked;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return ServiceCard(
      child: Column(
        children: <Widget>[
          for (int i = 0; i < venues.length; i++) ...<Widget>[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: AppDimens.paddingX46),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: LightColor.dividerColor,
                ),
              ),
            _VenueTile(
              key: Key('service-venue-${venues[i].id}'),
              venue: venues[i],
              price: price,
              checked:
                  !venues[i].hasPendingPayment &&
                  (payAll || picked.contains(venues[i].id)),
              locked: payAll || venues[i].hasPendingPayment,
              onTap: payAll || venues[i].hasPendingPayment
                  ? null
                  : () => onToggle(venues[i].id),
            ),
          ],
        ],
      ),
    );
  }
}

class _VenueTile extends StatelessWidget {
  const _VenueTile({
    super.key,
    required this.venue,
    required this.price,
    required this.checked,
    required this.locked,
    required this.onTap,
  });

  final VenueCoverage venue;
  final double price;
  final bool checked;
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final bool pending = venue.hasPendingPayment;
    final Color boxColor = !checked
        ? LightColor.iconGrey
        : locked
        ? LightColor.brandTextColor.withValues(alpha: 0.5)
        : LightColor.brandTextColor;
    return Semantics(
      checked: checked,
      enabled: !locked,
      child: Opacity(
        opacity: pending ? 0.6 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingX14,
                vertical: AppDimens.paddingX12,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    pending
                        ? Icons.hourglass_top_rounded
                        : checked
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: AppDimens.sizeX22,
                    color: pending ? LightColor.warningColor : boxColor,
                  ),
                  const SizedBox(width: AppDimens.paddingX10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          venue.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: LightColor.primaryTextColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pending
                              ? StringConstants.paymentUnderReview
                              : venueCoverageLine(venue),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: pending
                                ? LightColor.warningColor
                                : coverageColor(venue.status),
                            fontSize: AppDimens.fontBodySubTitle,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimens.paddingX8),
                  Text(
                    Money.npr(price),
                    style: textTheme.bodyTextSmall?.copyWith(
                      color: checked
                          ? LightColor.primaryTextColor
                          : LightColor.hintTextColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The receipt field: the chosen file's name, or the prompt and the limits.
class ServiceProofPicker extends StatelessWidget {
  const ServiceProofPicker({
    super.key,
    required this.fileName,
    required this.errorText,
    required this.onTap,
  });

  final String? fileName;
  final String? errorText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final bool showError = errorText != null;
    final Color borderColor = showError
        ? LightColor.redColor
        : fileName == null
        ? LightColor.dividerColor
        : LightColor.brandTextColor;
    final String hint = StringConstants.proofTypesMaxSize(
      kServiceProofTypes.map((String e) => e.toUpperCase()).join(', '),
      kServiceProofMaxMb,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkWell(
          key: const Key('service-proof-picker'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusX12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppDimens.paddingX14),
            decoration: BoxDecoration(
              color: LightColor.cardColor,
              borderRadius: BorderRadius.circular(AppDimens.radiusX12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  fileName == null
                      ? Icons.cloud_upload_outlined
                      : Icons.check_circle_rounded,
                  size: AppDimens.sizeX22,
                  color: LightColor.brandTextColor,
                ),
                const SizedBox(width: AppDimens.paddingX12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        fileName ?? StringConstants.uploadPaymentProof,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: LightColor.primaryTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: LightColor.hintTextColor,
                          fontSize: AppDimens.fontBodySubTitle,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: LightColor.iconGrey,
                  size: AppDimens.sizeX20,
                ),
              ],
            ),
          ),
        ),
        if (showError) ...<Widget>[
          const SizedBox(height: AppDimens.paddingX6),
          ServiceHint(errorText!, error: true),
        ],
      ],
    );
  }
}

IconData paymentStatusIcon(SubscriptionPaymentStatus status) =>
    switch (status) {
      SubscriptionPaymentStatus.pending => Icons.hourglass_top_rounded,
      SubscriptionPaymentStatus.verified => Icons.verified_rounded,
      SubscriptionPaymentStatus.rejected => Icons.cancel_rounded,
    };

/// A history row: status icon, what it bought, when and with which
/// reference; the amount and status on the right; the reason when rejected.
class ServicePaymentTile extends StatelessWidget {
  const ServicePaymentTile({super.key, required this.payment, this.onTap});

  final SubscriptionPayment payment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final Color color = paymentStatusColor(payment.status);
    final int venueCount = payment.venueCount > 0
        ? payment.venueCount
        : payment.venues.length;
    final String plan = <String>[
      if (payment.packageName.isNotEmpty) payment.packageName,
      if (payment.durationLabel.isNotEmpty) payment.durationLabel,
      if (venueCount > 0) StringConstants.venuesCount(venueCount),
    ].join(' · ');
    final TextStyle? metaStyle = textTheme.bodyTextSmall?.copyWith(
      color: LightColor.hintTextColor,
      fontSize: AppDimens.fontBodySubTitle,
      fontWeight: FontWeight.w500,
    );
    Widget meta(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: LightColor.iconGrey),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: metaStyle,
          ),
        ),
      ],
    );

    return ServiceCard(
      child: Material(
        color: LightColor.cardColor,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.paddingX14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: LightColor.categoryContainer(color),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        paymentStatusIcon(payment.status),
                        size: 20,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingX12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            payment.title.isNotEmpty
                                ? payment.title
                                : payment.packageName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyTextSmall?.copyWith(
                              color: LightColor.primaryTextColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (plan.isNotEmpty && plan != payment.title) ...[
                            const SizedBox(height: 2),
                            Text(
                              plan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyTextSmall?.copyWith(
                                color: LightColor.secondaryTextColor,
                                fontSize: AppDimens.fontBodySubTitle,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppDimens.paddingX6),
                          Wrap(
                            spacing: AppDimens.paddingX12,
                            runSpacing: 2,
                            children: <Widget>[
                              if (payment.paidAt != null)
                                meta(
                                  Icons.event_outlined,
                                  DateFmt.date(payment.paidAt!),
                                ),
                              if (payment.transactionReference.isNotEmpty)
                                meta(
                                  Icons.tag_rounded,
                                  payment.transactionReference,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppDimens.paddingX8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          Money.npr(payment.amount),
                          style: textTheme.bodyTextMedium?.copyWith(
                            color: LightColor.primaryTextColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppDimens.paddingX6),
                        ServiceStatusPill(
                          label: paymentStatusLabel(payment),
                          color: color,
                        ),
                      ],
                    ),
                  ],
                ),
                if (payment.status == SubscriptionPaymentStatus.rejected &&
                    payment.rejectionReason != null) ...<Widget>[
                  const SizedBox(height: AppDimens.paddingX10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingX10,
                      vertical: AppDimens.paddingX8,
                    ),
                    decoration: BoxDecoration(
                      color: LightColor.redColor.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(AppDimens.radiusX8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.error_outline_rounded,
                          size: 15,
                          color: LightColor.redColor,
                        ),
                        const SizedBox(width: AppDimens.paddingX6),
                        Expanded(
                          child: Text(
                            '${StringConstants.reason}: ${payment.rejectionReason}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyTextSmall?.copyWith(
                              color: LightColor.redColor,
                              fontSize: AppDimens.fontBodySubTitle,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ServiceStatusPill extends StatelessWidget {
  const ServiceStatusPill({
    super.key,
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingX8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: LightColor.categoryContainer(color),
        borderRadius: BorderRadius.circular(AppDimens.radiusX20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppDimens.paddingX4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
                color: color,
                fontSize: AppDimens.fontBodySubTitle,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
