import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_details_widgets.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/vendor_operations/data/manual_group_booking_service.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

// The payment part of a manual booking — cash, online, or split between the
// two — shared by the operations booking panel and the bookings page's
// "Manual booking & adjustments" form, and by the sheets that complete a booking
// or collect what is due on it, so all of them take payment the same way.

/// The payment lines being entered: one to start, at most one per method.
class ManualPaymentLines {
  /// [amount] pre-fills the first line.
  ManualPaymentLines({double amount = 0}) {
    if (amount > 0) lines.first.amount.text = amountText(amount);
  }

  static const int maxLines = 2;

  final List<PaymentLineField> lines = <PaymentLineField>[PaymentLineField()];

  /// "600", or "600.50" when there are paisa.
  static String amountText(double amount) => amount == amount.roundToDouble()
      ? amount.round().toString()
      : amount.toStringAsFixed(2);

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
    if (rest > 0) line.amount.text = amountText(rest);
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
    // Whole rupees for a part; to the paisa for all of it.
    last.amount.text = share >= 1
        ? amountText(amount)
        : amount.round().toString();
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
    this.allowSplit = true,
    this.amountLabel,
    this.amountKey,
    this.amountValidator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  /// 25%, 50% and the whole of the total.
  static const List<double> defaultShares = <double>[0.25, 0.5, 1];

  final ManualPaymentLines payments;

  /// The quick-fill buttons before "Add …", as fractions of [total]; 1 shows
  /// as "Full".
  final List<double> shares;

  /// Off where one payment goes by one method only.
  final bool allowSplit;

  /// Replaces "Amount received", while there is one line.
  final String? amountLabel;

  /// On the amount field, while there is one line.
  final Key? amountKey;

  /// Replaces the section's own check of the amounts.
  final FormFieldValidator<String>? amountValidator;
  final AutovalidateMode autovalidateMode;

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
          if (i > 0) const SizedBox(height: AppDimens.paddingX16),
          PaymentLineRow(
            key: ValueKey<PaymentLineField>(lines[i]),
            line: lines[i],
            // Split: each line is its method's, fixed — one cash, one
            // online.
            locked: lines.length > 1,
            amountKey: lines.length == 1 ? amountKey : null,
            autovalidateMode: autovalidateMode,
            label: lines.length == 1
                ? amountLabel ?? StringConstants.amountReceivedNpr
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
            validator:
                amountValidator ??
                (String? v) {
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
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final List<Widget> quickFills = <Widget>[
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
                  if (share != shares.first)
                    const SizedBox(width: AppDimens.paddingX8),
                  Expanded(
                    child: CustomButton(
                      text: label,
                      isOutlined: true,
                      foregroundColor: _isChosen(share)
                          ? BookingsColors.green
                          : BookingsColors.ink,
                      borderColor: _isChosen(share)
                          ? BookingsColors.greenFill
                          : BookingsColors.fieldBorder,
                      borderRadius: 10,
                      minWidth: 0,
                      minHeight: 38,
                      verticalPadding: 0,
                      fontSize: AppDimens.fontBodyTextSmall,
                      onPressed: () {
                        payments.fillShare(total, share);
                        onChanged();
                      },
                    ),
                  ),
                ],
            ];
            // Part in cash, the rest online: the other method's line, for
            // what is still owed. Gone once both are there.
            final Widget? add = !allowSplit || !payments.canAdd
                ? null
                : AddPaymentButton(
                    label: StringConstants.addPaymentMethod(
                      ManualPaymentLines.methodLabel(
                        ManualPaymentLines.otherMethod(lines.first.method),
                      ).toLowerCase(),
                    ),
                    onPressed: () {
                      payments.add(total);
                      onChanged();
                    },
                  );
            // On a narrow phone "Add …" takes its own line, so the amounts
            // stay readable.
            final bool stacked =
                quickFills.isNotEmpty && add != null && box.maxWidth < 290;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (quickFills.isNotEmpty || add != null)
                  Row(
                    children: <Widget>[
                      if (quickFills.isEmpty) const Spacer(),
                      ...quickFills,
                      if (add != null && !stacked) ...<Widget>[
                        const SizedBox(width: AppDimens.paddingX8),
                        add,
                      ],
                    ],
                  ),
                if (stacked)
                  Align(alignment: AlignmentDirectional.centerEnd, child: add),
              ],
            );
          },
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

  /// The button whose amount is the one entered.
  bool _isChosen(double share) =>
      payments.received > 0 && (payments.received - total * share).abs() <= 0.5;
}

class PaymentMoneyBox extends StatelessWidget {
  const PaymentMoneyBox({super.key, required this.rows, this.footnote});

  final List<(String, String, bool)> rows;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    return BookingDetailCard(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (String label, String value, bool strong) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppDimens.paddingX4,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      label,
                      style: bookingsText(
                        context,
                        size: 14,
                        color: strong
                            ? BookingsColors.ink
                            : BookingsColors.muted,
                        weight: strong ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.paddingX8),
                  Text(
                    value,
                    style: bookingsText(
                      context,
                      size: strong ? 16 : 14,
                      color: BookingsColors.ink,
                      weight: strong ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          if (footnote != null) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX6),
            Text(
              footnote!,
              style: bookingsText(
                context,
                size: 12,
                color: BookingsColors.muted,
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
    this.amountKey,
    this.hintText = '0',
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  final Key? amountKey;
  final String hintText;
  final AutovalidateMode autovalidateMode;

  final PaymentLineField line;
  final String label;

  final bool locked;
  final ValueChanged<String> onMethodChanged;
  final VoidCallback onAmountChanged;
  final FormFieldValidator<String> validator;

  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final Widget row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: CustomTextField(
            key: amountKey,
            controller: line.amount,
            labelText: label,
            icon: line.method == 'cash'
                ? Icons.payments_outlined
                : Icons.qr_code_2_rounded,
            hintText: hintText,
            isRequired: false,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            autovalidateMode: autovalidateMode,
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
            height: 48,
            child: IconButton(
              tooltip: StringConstants.removeThisPayment,
              visualDensity: VisualDensity.compact,
              onPressed: onRemove,
              icon: Icon(
                Icons.close_rounded,
                size: 20,
                color: BookingsColors.muted,
              ),
            ),
          ),
      ],
    );
    // Split, the field's own label and icon say which method it is.
    if (locked) return row;
    const List<String> methods = <String>['cash', 'online'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BookingsSegmentedChoice(
          labels: <String>[
            for (final String m in methods) ManualPaymentLines.methodLabel(m),
          ],
          selectedIndex: methods.indexOf(line.method),
          onSelected: (int i) => onMethodChanged(methods[i]),
        ),
        const SizedBox(height: AppDimens.paddingX16),
        row,
      ],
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
        foregroundColor: BookingsColors.green,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        visualDensity: VisualDensity.compact,
      ),
      icon: const Icon(Icons.add_rounded, size: 18),
      label: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class PaymentStatusLine extends StatelessWidget {
  const PaymentStatusLine({super.key, required this.plan, this.methods});

  final OpsPaymentPlan plan;

  final String? methods;

  String get _text => methods == null ? plan.label : '${plan.label} · $methods';

  @override
  Widget build(BuildContext context) {
    final (Color dot, Color ink) = switch (plan) {
      OpsPaymentPlan.full => BookingsColors.status(BookingStatus.confirmed),
      OpsPaymentPlan.partial ||
      OpsPaymentPlan.pending => BookingsColors.status(BookingStatus.pending),
    };
    return Padding(
      // Clear of the floating label of the field below.
      padding: const EdgeInsets.only(bottom: AppDimens.paddingX6),
      child: Row(
        children: <Widget>[
          Text(
            StringConstants.paymentStatus,
            style: bookingsText(context, size: 14, color: BookingsColors.muted),
          ),
          const SizedBox(width: AppDimens.paddingX12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bookingsText(
                      context,
                      size: 14,
                      color: ink,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
