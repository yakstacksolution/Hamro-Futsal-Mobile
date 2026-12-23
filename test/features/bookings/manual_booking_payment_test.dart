import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/create_booking_request.dart';
import 'package:hamro_futsal/features/vendor_operations/data/manual_group_booking_service.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_payment_section.dart';

CreateBookingRequest _request(Map<String, double> amounts) =>
    CreateBookingRequest(
      venueId: 1,
      courtId: 2,
      bookingDate: '2026-09-10',
      startTime: '18:00',
      paymentMethod: 'cash',
      bookingType: 'manual',
      paymentAmounts: amounts,
    );

void main() {
  group('payment lines on the booking request', () {
    test('a split goes out as the payment list, cash and online', () {
      final Map<String, dynamic> fields = _request(<String, double>{
        'cash': 500,
        'online': 700.5,
      }).toFields();
      expect(fields['payment'], <Map<String, dynamic>>[
        <String, dynamic>{'payment_type': 'cash', 'value': 500},
        <String, dynamic>{'payment_type': 'online', 'value': 700.5},
      ]);
    });

    test('nothing received sends no payment list', () {
      expect(
        _request(const <String, double>{}).toFields(),
        isNot(contains('payment')),
      );
    });
  });

  group('ManualPaymentLines', () {
    late ManualPaymentLines lines;
    setUp(() => lines = ManualPaymentLines());
    tearDown(() => lines.dispose());

    test('starts as one empty cash line, pending', () {
      expect(lines.lines.single.method, 'cash');
      expect(lines.planFor(1200), OpsPaymentPlan.pending);
      expect(lines.paidLines, isEmpty);
      expect(lines.primaryMethod, 'cash');
    });

    test('full, then partial, from the amounts', () {
      lines.fillShare(1200, 1);
      expect(lines.received, 1200);
      expect(lines.planFor(1200), OpsPaymentPlan.full);
      lines.fillShare(1200, 0.5);
      expect(lines.planFor(1200), OpsPaymentPlan.partial);
    });

    test('70% of the total fills the last line', () {
      lines.fillShare(1000, 0.7);
      expect(lines.received, 700);
      expect(lines.planFor(1000), OpsPaymentPlan.partial);
    });

    test('without a known total it is never paid in full', () {
      lines.lines.first.amount.text = '1200';
      expect(lines.planFor(0, unpriced: true), OpsPaymentPlan.partial);
    });

    test('adding the other method fills what is still owed', () {
      lines.lines.first.method = 'online';
      lines.fillShare(1000, 0.5);
      lines.add(1000);
      expect(lines.lines.map((PaymentLineField l) => l.method), <String>[
        'online',
        'cash',
      ]);
      expect(lines.lines.last.value, 500);
      expect(lines.canAdd, isFalse);
      expect(lines.planFor(1000), OpsPaymentPlan.full);
      expect(lines.paidLines, const <OpsPaymentLine>[
        OpsPaymentLine(method: 'online', amount: 500),
        OpsPaymentLine(method: 'cash', amount: 500),
      ]);
      expect(lines.methodsLabel, contains('+'));
    });

    test('flags an empty split line and an amount over the total', () {
      lines.add(1000);
      lines.lines.last.amount.clear();
      expect(lines.problem(1000), isNotNull);
      lines.lines.first.amount.text = '900';
      lines.lines.last.amount.text = '200';
      expect(lines.problem(1000), isNotNull);
      lines.lines.last.amount.text = '100';
      expect(lines.problem(1000), isNull);
    });
  });
}
