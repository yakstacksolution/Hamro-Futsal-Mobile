import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_text.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/app_message_view.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/loading_widget.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/date_format.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';
import 'package:hamro_futsal/features/services/data/repositories/services_repository.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/services_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// One service payment (`GET /vendor/subscription/payments/{id}`): status and
/// amount, where the review is, what was paid for, and the receipt. Opened
/// from history and from a `subscription_payment` notification.
class ServicePaymentDetailsPage extends StatefulWidget {
  const ServicePaymentDetailsPage({
    super.key,
    required this.paymentId,
    this.initial,
    this.repository,
  });

  final int paymentId;

  /// Shown while the fresh copy loads, when opened from the list.
  final SubscriptionPayment? initial;
  final ServicesRepository? repository;

  @override
  State<ServicePaymentDetailsPage> createState() =>
      _ServicePaymentDetailsPageState();
}

class _ServicePaymentDetailsPageState extends State<ServicePaymentDetailsPage> {
  late final ServicesRepository _repository =
      widget.repository ?? const ServicesRepositoryImpl();
  late SubscriptionPayment? _payment = widget.initial;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final Either<AppException, SubscriptionPayment> result = await _repository
        .getPayment(widget.paymentId);
    if (!mounted) return;
    result.fold(
      (AppException e) => setState(() {
        _loading = false;
        _error = e.errorMessage;
      }),
      (SubscriptionPayment p) => setState(() {
        _loading = false;
        _payment = p;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LightColor.background,
      appBar: CustomAppBar(title: StringConstants.paymentDetails),
      body: SafeArea(top: false, child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    final SubscriptionPayment? payment = _payment;
    if (payment == null) {
      if (_loading) {
        return Center(
          child: CustomLoading(
            color: LightColor.secondaryColor,
            size: 30,
            strokeWidth: 3.5,
            secondCircleColor: LightColor.secondaryLight,
            thirdCircleColor: LightColor.secondaryLight,
          ),
        );
      }
      return AppMessageView(
        icon: Icons.receipt_long_outlined,
        title: StringConstants.couldNotLoadServicePayments,
        message: _error ?? StringConstants.somethingWentWrong,
        actionLabel: StringConstants.retry,
        onAction: _load,
      );
    }

    final bool desktop = context.isDesktop;
    final bool wide = context.isTabletOrWider;
    final double maxWidth = desktop
        ? AppDimens.serviceDashboardMaxWidth
        : AppDimens.serviceListMaxWidth;
    final double side = !wide
        ? AppDimens.paddingX16
        : math.max(AppDimens.paddingX24, (context.screenWidth - maxWidth) / 2);
    const SizedBox gap = SizedBox(height: AppDimens.paddingX16);

    final List<Widget> main = <Widget>[
      _PaymentHero(payment: payment),
      gap,
      _ReviewProgress(payment: payment),
      gap,
      _DetailsCard(payment: payment),
      if (payment.venues.isNotEmpty) ...<Widget>[
        gap,
        _VenuesCard(payment: payment),
      ],
    ];
    final Widget? receipt = payment.proofUrl.isEmpty
        ? null
        : _ReceiptCard(url: payment.proofUrl, isPdf: payment.proofIsPdf);

    return Stack(
      children: <Widget>[
        RefreshIndicator(
          color: LightColor.secondaryColor,
          onRefresh: _load,
          child: ListView(
            key: const Key('service-payment-details'),
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(
              side,
              wide ? AppDimens.paddingX24 : AppDimens.paddingX16,
              side,
              AppDimens.paddingX32,
            ),
            children: <Widget>[
              if (desktop && receipt != null)
                // Receipt beside the facts, both from the same top edge.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: Column(children: main)),
                    const SizedBox(width: AppDimens.paddingX24),
                    SizedBox(
                      width: AppDimens.serviceSideColumnWidth,
                      child: receipt,
                    ),
                  ],
                )
              else ...<Widget>[
                ...main,
                if (receipt != null) ...<Widget>[gap, receipt],
              ],
            ],
          ),
        ),
        // A copy is already on screen; show the refresh quietly on top.
        if (_loading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(minHeight: 2),
          ),
      ],
    );
  }
}

/// Status, amount and what it bought, tinted by status; the reason when
/// rejected, what happens next while under review.
class _PaymentHero extends StatelessWidget {
  const _PaymentHero({required this.payment});

  final SubscriptionPayment payment;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final Color color = paymentStatusColor(payment.status);
    final String? footnote = switch (payment.status) {
      SubscriptionPaymentStatus.pending =>
        StringConstants.servicePaymentUnderReviewHint,
      SubscriptionPaymentStatus.rejected =>
        payment.rejectionReason == null
            ? null
            : '${StringConstants.reason}: ${payment.rejectionReason}',
      SubscriptionPaymentStatus.verified => null,
    };
    return Container(
      key: const Key('service-payment-hero'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.paddingX16),
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            LightColor.categoryContainer(color),
            LightColor.cardColor,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(paymentStatusIcon(payment.status), color: color),
              ),
              const SizedBox(width: AppDimens.paddingX12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ServiceStatusPill(
                      label: paymentStatusLabel(payment),
                      color: color,
                    ),
                    const SizedBox(height: AppDimens.paddingX6),
                    Text(
                      Money.npr(payment.amount),
                      style: textTheme.headingSmall?.copyWith(
                        color: LightColor.primaryTextColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX12),
          Text(
            payment.title.isNotEmpty ? payment.title : payment.packageName,
            style: textTheme.bodyTextMedium?.copyWith(
              color: LightColor.primaryTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (payment.paidAt != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              StringConstants.paidOnDate(DateFmt.dateTime(payment.paidAt!)),
              style: textTheme.bodyTextSmall?.copyWith(
                color: LightColor.hintTextColor,
                fontSize: AppDimens.fontBodySubTitle,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (footnote != null) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimens.paddingX10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppDimens.radiusX10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    payment.status == SubscriptionPaymentStatus.rejected
                        ? Icons.error_outline_rounded
                        : Icons.info_outline_rounded,
                    size: AppDimens.sizeX16,
                    color: color,
                  ),
                  const SizedBox(width: AppDimens.paddingX8),
                  Expanded(
                    child: Text(
                      footnote,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: LightColor.primaryTextColor,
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
    );
  }
}

/// Submitted → Under review → Verified / Rejected, with the dates known.
class _ReviewProgress extends StatelessWidget {
  const _ReviewProgress({required this.payment});

  final SubscriptionPayment payment;

  @override
  Widget build(BuildContext context) {
    final SubscriptionPaymentStatus status = payment.status;
    final bool reviewed = status != SubscriptionPaymentStatus.pending;
    final Color done = LightColor.brandTextColor;
    final Color last = reviewed
        ? paymentStatusColor(status)
        : LightColor.iconGrey;
    final List<_Step> steps = <_Step>[
      _Step(
        label: StringConstants.submitted,
        date: payment.paidAt,
        color: done,
        icon: Icons.upload_rounded,
        reached: true,
      ),
      _Step(
        label: StringConstants.underReview,
        color: reviewed ? done : LightColor.warningColor,
        icon: Icons.hourglass_top_rounded,
        reached: true,
        current: !reviewed,
      ),
      _Step(
        label: status == SubscriptionPaymentStatus.rejected
            ? StringConstants.rejected
            : StringConstants.verified,
        date: payment.reviewedAt,
        color: last,
        icon: status == SubscriptionPaymentStatus.rejected
            ? Icons.close_rounded
            : Icons.check_rounded,
        reached: reviewed,
      ),
    ];
    return ServiceCard(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.paddingX12,
        AppDimens.paddingX16,
        AppDimens.paddingX12,
        AppDimens.paddingX14,
      ),
      child: Row(
        key: const Key('service-payment-progress'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < steps.length; i++)
            Expanded(
              child: _StepView(
                step: steps[i],
                lineBefore: i == 0
                    ? null
                    : steps[i].reached
                    ? steps[i].color
                    : LightColor.dividerColor,
                lineAfter: i == steps.length - 1
                    ? null
                    : steps[i + 1].reached
                    ? steps[i + 1].color
                    : LightColor.dividerColor,
              ),
            ),
        ],
      ),
    );
  }
}

class _Step {
  const _Step({
    required this.label,
    required this.color,
    required this.icon,
    required this.reached,
    this.date,
    this.current = false,
  });

  final String label;
  final Color color;
  final IconData icon;
  final bool reached;
  final bool current;
  final DateTime? date;
}

class _StepView extends StatelessWidget {
  const _StepView({required this.step, this.lineBefore, this.lineAfter});

  final _Step step;
  final Color? lineBefore;
  final Color? lineAfter;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    Widget line(Color? color) => Expanded(
      child: Container(height: 2, color: color ?? Colors.transparent),
    );
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            line(lineBefore),
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: step.reached && !step.current
                    ? step.color
                    : LightColor.cardColor,
                border: Border.all(
                  color: step.reached ? step.color : LightColor.dividerColor,
                  width: 2,
                ),
              ),
              child: Icon(
                step.icon,
                size: 16,
                color: step.reached && !step.current
                    ? LightColor.onBrandSurface
                    : step.reached
                    ? step.color
                    : LightColor.iconGrey,
              ),
            ),
            line(lineAfter),
          ],
        ),
        const SizedBox(height: AppDimens.paddingX8),
        Text(
          step.label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: textTheme.bodyTextSmall?.copyWith(
            color: step.reached
                ? LightColor.primaryTextColor
                : LightColor.hintTextColor,
            fontSize: AppDimens.fontBodySubTitle,
            fontWeight: step.current ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        if (step.date != null)
          Text(
            DateFmt.date(step.date!),
            textAlign: TextAlign.center,
            style: textTheme.bodyMiniSubTitle?.copyWith(
              color: LightColor.hintTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }
}

/// Plan, coverage, price, reference (copyable), dates and note: one tile
/// shape for every fact — icon, label above, value below — so labels and
/// values line up at any width. Two columns from tablet up.
class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.payment});

  final SubscriptionPayment payment;

  Future<void> _copyReference(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: payment.transactionReference));
    HapticFeedback.selectionClick();
    if (!context.mounted) return;
    AppUtils().showSnackBar(
      context,
      MsgType.success,
      StringConstants.referenceCopied,
    );
  }

  @override
  Widget build(BuildContext context) {
    final int venueCount = payment.venueCount > 0
        ? payment.venueCount
        : payment.venues.length;
    final List<_InfoTile> tiles = <_InfoTile>[
      if (payment.packageName.isNotEmpty)
        _InfoTile(
          icon: Icons.workspace_premium_outlined,
          color: LightColor.brandTextColor,
          label: StringConstants.plan,
          value: payment.durationLabel.isEmpty
              ? payment.packageName
              : '${payment.packageName} · ${payment.durationLabel}',
        ),
      if (venueCount > 0)
        _InfoTile(
          icon: Icons.stadium_outlined,
          color: LightColor.blueColor,
          label: StringConstants.coverage,
          value: payment.scope == CheckoutScope.all
              ? '${StringConstants.allVenues} · ${StringConstants.venuesCount(venueCount)}'
              : StringConstants.venuesCount(venueCount),
        ),
      if (payment.unitPrice > 0)
        _InfoTile(
          icon: Icons.sell_outlined,
          color: LightColor.warningColor,
          label: StringConstants.pricePerVenue,
          value: Money.npr(payment.unitPrice),
        ),
      if (payment.amountDue > 0 && payment.amountDue != payment.amount)
        _InfoTile(
          icon: Icons.account_balance_wallet_outlined,
          color: LightColor.redColor,
          label: StringConstants.amountDue,
          value: Money.npr(payment.amountDue),
        ),
      if (payment.transactionReference.isNotEmpty)
        _InfoTile(
          key: const Key('service-payment-reference'),
          icon: Icons.tag_rounded,
          color: LightColor.secondaryColor,
          label: StringConstants.transactionReference,
          value: payment.transactionReference,
          selectable: true,
          trailing: IconButton(
            key: const Key('service-payment-copy-reference'),
            tooltip: StringConstants.copy,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.copy_rounded,
              size: AppDimens.sizeX18,
              color: LightColor.brandTextColor,
            ),
            onPressed: () => _copyReference(context),
          ),
        ),
      if (payment.paidAt != null)
        _InfoTile(
          icon: Icons.event_outlined,
          color: LightColor.blueColor,
          label: StringConstants.paidOn,
          value: DateFmt.dateTime(payment.paidAt!),
        ),
      if (payment.reviewedAt != null)
        _InfoTile(
          icon: Icons.fact_check_outlined,
          color: paymentStatusColor(payment.status),
          label: StringConstants.reviewedOn,
          value: DateFmt.dateTime(payment.reviewedAt!),
        ),
      if (payment.note.isNotEmpty)
        _InfoTile(
          icon: Icons.notes_rounded,
          color: LightColor.hintTextColor,
          label: StringConstants.note,
          value: payment.note,
          fullWidth: true,
        ),
    ];
    final bool twoColumns = context.isTabletOrWider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ServiceSectionHeading(StringConstants.details),
        const SizedBox(height: AppDimens.paddingX10),
        ServiceCard(
          key: const Key('service-payment-details-card'),
          child: twoColumns ? _grid(tiles) : _divided(tiles),
        ),
      ],
    );
  }

  /// Pairs short facts side by side; a full-width fact (the note) takes a row.
  Widget _grid(List<_InfoTile> tiles) {
    final List<Widget> rows = <Widget>[];
    final List<_InfoTile> pending = <_InfoTile>[];
    void flush() {
      if (pending.isEmpty) return;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(child: pending[0]),
              VerticalDivider(
                width: 1,
                thickness: 0.5,
                color: LightColor.dividerColor,
              ),
              Expanded(
                child: pending.length > 1 ? pending[1] : const SizedBox(),
              ),
            ],
          ),
        ),
      );
      pending.clear();
    }

    for (final _InfoTile tile in tiles) {
      if (tile.fullWidth) {
        flush();
        rows.add(tile);
        continue;
      }
      pending.add(tile);
      if (pending.length == 2) flush();
    }
    flush();
    return _divided(rows, indent: 0);
  }
}

Widget _divided(List<Widget> rows, {double indent = 58}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: <Widget>[
    for (int i = 0; i < rows.length; i++) ...<Widget>[
      if (i > 0)
        Padding(
          padding: EdgeInsets.only(left: indent),
          child: Divider(
            height: 1,
            thickness: 0.5,
            color: LightColor.dividerColor,
          ),
        ),
      rows[i],
    ],
  ],
);

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.trailing,
    this.selectable = false,
    this.fullWidth = false,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final Widget? trailing;
  final bool selectable;

  /// Long text (the note) always takes the whole row.
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final TextStyle? valueStyle = textTheme.bodyTextSmall?.copyWith(
      color: LightColor.primaryTextColor,
      fontWeight: FontWeight.w700,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimens.paddingX14,
        AppDimens.paddingX12,
        trailing == null ? AppDimens.paddingX14 : AppDimens.paddingX4,
        AppDimens.paddingX12,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: LightColor.categoryContainer(color),
              borderRadius: BorderRadius.circular(AppDimens.radiusX8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: AppDimens.paddingX12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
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
                const SizedBox(height: 2),
                if (selectable)
                  SelectableText(value, style: valueStyle)
                else
                  Text(value, style: valueStyle),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Each venue, its share, and — once verified — the plan period it got.
class _VenuesCard extends StatelessWidget {
  const _VenuesCard({required this.payment});

  final SubscriptionPayment payment;

  CreatedSubscription? _planFor(int venueId) {
    for (final CreatedSubscription s in payment.subscriptions) {
      if (s.venueId == venueId) return s;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final Color accent = LightColor.brandTextColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ServiceSectionHeading(
          StringConstants.venues,
          subtitle: payment.subscriptions.isEmpty
              ? null
              : StringConstants.plansCreated,
        ),
        const SizedBox(height: AppDimens.paddingX10),
        ServiceCard(
          child: Column(
            children: <Widget>[
              _divided(<Widget>[
                for (final SubscriptionPaymentVenue v in payment.venues)
                  Padding(
                    key: Key('service-payment-venue-${v.venueId}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingX14,
                      vertical: AppDimens.paddingX12,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: LightColor.categoryContainer(accent),
                            borderRadius: BorderRadius.circular(
                              AppDimens.radiusX8,
                            ),
                          ),
                          child: Icon(
                            Icons.stadium_outlined,
                            size: 16,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: AppDimens.paddingX12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                v.venueName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyTextSmall?.copyWith(
                                  color: LightColor.primaryTextColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (_planFor(v.venueId)
                                  case final CreatedSubscription plan)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.event_available_rounded,
                                        size: 13,
                                        color: LightColor.successColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          servicePeriod(
                                            plan.startsOn,
                                            plan.endsOn,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodyTextSmall
                                              ?.copyWith(
                                                color: LightColor.successColor,
                                                fontSize:
                                                    AppDimens.fontBodySubTitle,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppDimens.paddingX8),
                        Text(
                          Money.npr(v.amount),
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: LightColor.primaryTextColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ]),
              Container(
                color: LightColor.categoryContainer(accent),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingX14,
                  vertical: AppDimens.paddingX12,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        StringConstants.total,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: LightColor.primaryTextColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      Money.npr(payment.amount),
                      style: textTheme.bodyTextMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The uploaded receipt: an image preview that opens full screen and zooms,
/// or a PDF that opens in the device's viewer.
class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.url, required this.isPdf});

  final String url;
  final bool isPdf;

  Future<void> _openExternal() async {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _openViewer(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (BuildContext context, _, __) => _ReceiptViewer(url: url),
        transitionsBuilder: (_, Animation<double> a, __, Widget child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final Widget body = isPdf
        ? ListTile(
            key: const Key('service-payment-receipt-pdf'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingX14,
              vertical: AppDimens.paddingX4,
            ),
            leading: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: LightColor.categoryContainer(LightColor.redColor),
                borderRadius: BorderRadius.circular(AppDimens.radiusX10),
              ),
              child: Icon(
                Icons.picture_as_pdf_outlined,
                color: LightColor.redColor,
              ),
            ),
            title: Text(
              StringConstants.pdfReceipt,
              style: textTheme.bodyTextSmall?.copyWith(
                color: LightColor.primaryTextColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              StringConstants.viewReceipt,
              style: textTheme.bodyTextSmall?.copyWith(
                color: LightColor.hintTextColor,
                fontSize: AppDimens.fontBodySubTitle,
              ),
            ),
            trailing: Icon(
              Icons.open_in_new_rounded,
              size: AppDimens.sizeX18,
              color: LightColor.brandTextColor,
            ),
            onTap: _openExternal,
          )
        : InkWell(
            key: const Key('service-payment-receipt-image'),
            onTap: () => _openViewer(context),
            child: Stack(
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: LightColor.background,
                      alignment: Alignment.center,
                      child: const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: LightColor.background,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(AppDimens.paddingX16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.broken_image_outlined,
                            color: LightColor.iconGrey,
                          ),
                          const SizedBox(height: AppDimens.paddingX6),
                          ServiceHint(StringConstants.couldNotLoadReceipt),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: AppDimens.paddingX10,
                  bottom: AppDimens.paddingX10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingX10,
                      vertical: AppDimens.paddingX6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(AppDimens.radiusX20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.zoom_in_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          StringConstants.viewReceipt,
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: Colors.white,
                            fontSize: AppDimens.fontBodySubTitle,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ServiceSectionHeading(StringConstants.paymentProof),
        const SizedBox(height: AppDimens.paddingX10),
        // Its own Material, so the tile's and image's ink shows.
        ServiceCard(
          child: Material(color: LightColor.cardColor, child: body),
        ),
      ],
    );
  }
}

class _ReceiptViewer extends StatelessWidget {
  const _ReceiptViewer({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Center(
                  child: CachedNetworkImage(imageUrl: url, fit: BoxFit.contain),
                ),
              ),
            ),
            Positioned(
              top: AppDimens.paddingX8,
              right: AppDimens.paddingX8,
              child: IconButton.filledTonal(
                key: const Key('service-receipt-viewer-close'),
                tooltip: StringConstants.close,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
