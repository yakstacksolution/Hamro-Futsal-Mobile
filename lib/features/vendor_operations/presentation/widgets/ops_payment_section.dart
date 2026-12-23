import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/vendor_operations/data/manual_group_booking_service.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

// The payment part of a manual booking — cash, online, or split between the
// two — shared by the operations booking panel and the bookings page's
// "Manual booking & adjustments" form, so both take payment the same way.

/// The payment lines being entered: one to start, at most one per method.
class ManualPaymentLines {
  ManualPaymentLines();

  static const int maxLines = 2;

  final List<PaymentLineField> lines = <PaymentLineField>[PaymentLineField()];

  static String otherMethod(String method) =>
      method == 'cash' ? 'online' : 'cash';

  static String methodLabel(String method) =>
      method == 'online' ? StringConstants.online : StringConstants.cash;

  double get received =>
      lines.fold<double>(0, (double sum, PaymentLineField p) => sum + p.value);

  bool get canAdd => lines.length < maxLines;

  OpsPaymentPlan planFor(double total, {bool unpriced = false}) {
    final double r = received;
    if (r <= 0) return OpsPaymentPlan.pending;
    if (!unpriced && total > 0 && r >= total - 0.5) return OpsPaymentPlan.full;
    return OpsPaymentPlan.partial;
  }

  /// Amount received per method, methods in the order first entered, with
  /// methods that received nothing left out.
  List<OpsPaymentLine> get paidLines => <OpsPaymentLine>[
    for (final MapEntry<String, double> e in <String, double>{
      for (final String m in <String>{
        for (final PaymentLineField p in lines) p.method,
      })
        m: lines
            .where((PaymentLineField p) => p.method == m)
            .fold<double>(0, (double s, PaymentLineField p) => s + p.value),
    }.entries)
      if (e.value > 0) OpsPaymentLine(method: e.key, amount: e.value),
  ];

  /// The method a single-method API field should carry: the first one that
  /// received money, otherwise the first line's.
  String get primaryMethod =>
      lines.where((PaymentLineField p) => p.value > 0).firstOrNull?.method ??
      lines.first.method;

  String get methodsLabel {
    final List<String> used = <String>[
      for (final PaymentLineField p in lines)
        if (p.value > 0) methodLabel(p.method),
    ];
    return used.isEmpty ? methodLabel(lines.first.method) : used.join(' + ');
  }

  /// Adds the other method's line, pre-filled with what is still owed.
  void add(double total) {
    if (!canAdd) return;
    final PaymentLineField line = PaymentLineField(
      method: otherMethod(lines.first.method),
    );
    final double rest = total - received;
    if (rest > 0) line.amount.text = rest.round().toString();
    lines.add(line);
  }

  void removeAt(int index) {
    if (lines.length <= 1) return;
    lines.removeAt(index).dispose();
  }

  /// Sets the last line so the lines together come to [share] of [total].
  void fillShare(double total, double share) {
    final PaymentLineField last = lines.last;
    final double others = received - last.value;
    final double amount = (total * share - others).clamp(0, double.infinity);
    last.amount.text = amount.round().toString();
  }

  String? problem(double payable) {
    if (lines.length > 1 && lines.any((PaymentLineField p) => p.value <= 0)) {
      return StringConstants.enterAmountForEveryPayment;
    }
    final double r = received;
    if (payable > 0 && r > payable + 0.5) {
      return StringConstants.receivedMoreThanPayable(
        Money.npr(r),
        Money.npr(payable),
      );
    }
    return null;
  }

  /// Back to one empty cash line.
  void reset() {
    for (final PaymentLineField p in lines.skip(1)) {
      p.dispose();
    }
    lines
      ..removeRange(1, lines.length)
      ..first.method = 'cash'
      ..first.amount.clear();
  }

  void dispose() {
    for (final PaymentLineField p in lines) {
      p.dispose();
    }
  }
}

/// The payment lines, the 25% / 50% / Full shortcuts, adding the other
/// method, and the payment status worked out from the amounts.
///
/// It changes [payments] itself and then calls [onChanged], where the owner
/// rebuilds (`setState(() {})`).
class ManualPaymentSection extends StatelessWidget {
  const ManualPaymentSection({
    super.key,
    required this.payments,
    required this.total,
    required this.onChanged,
    this.unpriced = false,
    this.shares = defaultShares,
  });

  /// 25%, 50% and the whole of the total.
  static const List<double> defaultShares = <double>[0.25, 0.5, 1];

  final ManualPaymentLines payments;

  /// The quick-fill buttons before "Add …", as fractions of [total]; 1 shows
  /// as "Full".
  final List<double> shares;

  /// What the booking comes to; 0 when not known.
  final double total;

  /// The total is a floor (some prices are not known yet), so the payment is
  /// never shown as paid in full.
  final bool unpriced;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final List<PaymentLineField> lines = payments.lines;
    final double received = payments.received;
    const SizedBox gap = SizedBox(height: AppDimens.paddingX16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < lines.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: AppDimens.paddingX10),
          PaymentLineRow(
            key: ValueKey<PaymentLineField>(lines[i]),
            line: lines[i],
            // Split: each line is its method's, fixed — one cash, one
            // online.
            locked: lines.length > 1,
            label: lines.length == 1
                ? StringConstants.amountReceivedNpr
                : StringConstants.methodReceivedNpr(
                    ManualPaymentLines.methodLabel(lines[i].method),
                  ),
            onMethodChanged: (String m) {
              lines[i].method = m;
              onChanged();
            },
            onAmountChanged: onChanged,
            onRemove: lines.length > 1
                ? () {
                    payments.removeAt(i);
                    onChanged();
                  }
                : null,
            validator: (String? v) {
              final double r = double.tryParse(v?.trim() ?? '') ?? 0;
              if (lines.length > 1 && r <= 0) {
                return StringConstants.enterAmountOrRemovePayment;
              }
              // The total, once, under the last payment.
              if (i == lines.length - 1 &&
                  !unpriced &&
                  total > 0 &&
                  received > total + 0.5) {
                return StringConstants.moreThanTheTotal(Money.npr(total));
              }
              return null;
            },
          ),
        ],
        const SizedBox(height: AppDimens.paddingX8),
        Row(
          children: <Widget>[
            if (total > 0)
              for (final (String label, double share) in <(String, double)>[
                for (final double share in shares)
                  (
                    share >= 1
                        ? StringConstants.full
                        : '${(share * 100).round()}%',
                    share,
                  ),
              ]) ...<Widget>[
                Expanded(
                  child: CustomButton(
                    text: label,
                    isOutlined: true,
                    foregroundColor: LightColor.brandTextColor,
                    borderColor: LightColor.dividerColor,
                    minWidth: 0,
                    minHeight: AppDimens.sizeX36,
                    verticalPadding: 0,
                    fontSize: AppDimens.fontBodyTextSmall,
                    onPressed: () {
                      payments.fillShare(total, share);
                      onChanged();
                    },
                  ),
                ),
                const SizedBox(width: AppDimens.paddingX8),
              ]
            else
              const Spacer(),
            // Part in cash, the rest online: the other method's line, for
            // what is still owed. Gone once both are there.
            if (payments.canAdd)
              AddPaymentButton(
                label: StringConstants.addPaymentMethod(
                  ManualPaymentLines.methodLabel(
                    ManualPaymentLines.otherMethod(lines.first.method),
                  ).toLowerCase(),
                ),
                onPressed: () {
                  payments.add(total);
                  onChanged();
                },
              ),
          ],
        ),
        gap,
        PaymentStatusLine(
          key: const Key('ops-payment-status'),
          plan: payments.planFor(total, unpriced: unpriced),
          methods: received > 0 ? payments.methodsLabel : null,
        ),
      ],
    );
  }
}

class PaymentMoneyBox extends StatelessWidget {
  const PaymentMoneyBox({super.key, required this.rows, this.footnote});

  final List<(String, String, bool)> rows;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    const List<FontFeature> figures = <FontFeature>[
      FontFeature.tabularFigures(),
    ];
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingX12),
      decoration: BoxDecoration(
        color: LightColor.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (String label, String value, bool strong) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      style:
                          (strong
                                  ? textTheme.bodyTextMedium
                                  : textTheme.bodyTextSmall)
                              ?.copyWith(
                                fontWeight: strong
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: strong
                                    ? LightColor.primaryTextColor
                                    : LightColor.secondaryTextColor,
                              ),
                    ),
                  ),
                  Text(
                    value,
                    style:
                        (strong
                                ? textTheme.bodyTextLarge
                                : textTheme.bodyTextMedium)
                            ?.copyWith(
                              fontWeight: strong
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: LightColor.primaryTextColor,
                              fontFeatures: figures,
                            ),
                  ),
                ],
              ),
            ),
          if (footnote != null) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX6),
            Text(
              footnote!,
              style: textTheme.bodySubTitle?.copyWith(
                color: LightColor.hintTextColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One payment line: its method and the amount received by it.
class PaymentLineField {
  PaymentLineField({this.method = 'cash'});

  String method;
  final TextEditingController amount = TextEditingController();

  double get value =>
      double.tryParse(amount.text.replaceAll(',', '').trim()) ?? 0;

  void dispose() => amount.dispose();
}

class PaymentLineRow extends StatelessWidget {
  const PaymentLineRow({
    super.key,
    required this.line,
    required this.label,
    required this.onMethodChanged,
    required this.onAmountChanged,
    required this.validator,
    this.locked = false,
    this.onRemove,
  });

  final PaymentLineField line;
  final String label;

  final bool locked;
  final ValueChanged<String> onMethodChanged;
  final VoidCallback onAmountChanged;
  final FormFieldValidator<String> validator;

  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        locked
            ? PaymentMethodChip(method: line.method)
            : PaymentMethodToggle(
                value: line.method,
                onChanged: onMethodChanged,
              ),
        const SizedBox(width: AppDimens.paddingX8),
        Expanded(
          child: CustomTextField(
            controller: line.amount,
            labelText: label,
            hintText: '0',
            isRequired: false,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            ensureVisibleOnFocus: true,
            inputFormatters: <TextInputFormatter>[
              // Digits and at most one decimal point, so it always parses.
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              LengthLimitingTextInputFormatter(10),
            ],
            onChanged: (_) => onAmountChanged(),
            validator: validator,
          ),
        ),
        if (onRemove != null)
          SizedBox(
            height: PaymentMethodToggle.height,
            child: IconButton(
              tooltip: StringConstants.removeThisPayment,
              visualDensity: VisualDensity.compact,
              onPressed: onRemove,
              icon: Icon(
                Icons.close_rounded,
                size: 20,
                color: LightColor.secondaryTextColor,
              ),
            ),
          ),
      ],
    );
  }
}

class PaymentMethodToggle extends StatelessWidget {
  const PaymentMethodToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  static const double height = 48;

  @override
  Widget build(BuildContext context) {
    Widget option(String method, String label, IconData icon) {
      final bool selected = method == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          label: StringConstants.paidBy(label),
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(method),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? LightColor.secondaryColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                // Shrinks rather than overflows with large text.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        icon,
                        size: 15,
                        color: selected
                            ? LightColor.onBrandSurface
                            : LightColor.secondaryTextColor,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? LightColor.onBrandSurface
                              : LightColor.secondaryTextColor,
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

    return Container(
      width: 112,
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Row(
        children: <Widget>[
          option('cash', StringConstants.cash, Icons.payments_outlined),
          const SizedBox(width: 3),
          option('online', StringConstants.online, Icons.qr_code_2_rounded),
        ],
      ),
    );
  }
}

class PaymentMethodChip extends StatelessWidget {
  const PaymentMethodChip({super.key, required this.method});

  final String method;

  @override
  Widget build(BuildContext context) {
    final bool cash = method == 'cash';
    final String label = cash ? StringConstants.cash : StringConstants.online;
    return Semantics(
      label: StringConstants.paidBy(label),
      child: ExcludeSemantics(
        child: Container(
          width: 112,
          height: PaymentMethodToggle.height,
          decoration: BoxDecoration(
            color: LightColor.secondaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: LightColor.secondaryColor.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                cash ? Icons.payments_outlined : Icons.qr_code_2_rounded,
                size: 16,
                color: LightColor.brandTextColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: LightColor.brandTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddPaymentButton extends StatelessWidget {
  const AddPaymentButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: LightColor.brandTextColor,
        minimumSize: const Size(0, AppDimens.sizeX36),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        visualDensity: VisualDensity.compact,
      ),
      icon: const Icon(Icons.add_rounded, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class PaymentStatusLine extends StatelessWidget {
  const PaymentStatusLine({super.key, required this.plan, this.methods});

  final OpsPaymentPlan plan;

  final String? methods;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon) = switch (plan) {
      OpsPaymentPlan.full => (
        LightColor.greenLightColor,
        LightColor.onGreenLightColor,
        Icons.check_circle_rounded,
      ),
      OpsPaymentPlan.partial => (
        LightColor.warningLightColor,
        LightColor.onWarningLightColor,
        Icons.timelapse_rounded,
      ),
      OpsPaymentPlan.pending => (
        LightColor.sunkenColor,
        LightColor.secondaryTextColor,
        Icons.hourglass_empty_rounded,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Text(
            StringConstants.paymentStatus,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              methods == null ? plan.label : '${plan.label} · $methods',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
