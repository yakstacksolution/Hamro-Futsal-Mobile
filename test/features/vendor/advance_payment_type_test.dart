import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/vendor/data/vendor_draft_repository.dart';
import 'package:hamro_futsal/features/vendor/presentation/bloc/vendor_onboarding_cubit/vendor_onboarding_cubit.dart';
import 'package:hamro_futsal/features/vendor/presentation/bloc/vendor_onboarding_cubit/vendor_onboarding_state.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_drafts.dart';
import 'package:hamro_futsal/features/vendor/presentation/widgets/vendor_onboarding/sections/court_booking_payment_section.dart';

void main() {
  const AdvancePaymentType flat = AdvancePaymentType.flat;
  const AdvancePaymentType percentage = AdvancePaymentType.percentage;

  /// A court as it comes back saved: not typed on this device.
  VendorOnboardingCubit open({
    double? base = 1000,
    AdvancePaymentType type = percentage,
    double? advance = 30,
  }) {
    final VendorOnboardingCubit cubit = VendorOnboardingCubit(
      const EphemeralVendorDraftRepository(),
    )..addCourt();
    cubit.updateActiveCourt(
      cubit.state.activeCourt!.copyWith(
        basePrice: base,
        advancePaymentType: type,
        advancePrice: advance,
      ),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  double? price(VendorOnboardingCubit cubit) =>
      cubit.state.activeCourt!.advancePrice;

  test('switching keeps the saved advance, both ways', () {
    final VendorOnboardingCubit percent = open();
    for (int i = 0; i < 3; i++) {
      percent.setCourtAdvancePaymentType(flat);
      expect(price(percent), 300);
      percent.setCourtAdvancePaymentType(percentage);
      expect(price(percent), 30);
    }
    final VendorOnboardingCubit amount = open(type: flat, advance: 450);
    amount.setCourtAdvancePaymentType(percentage);
    expect(price(amount), 45);
    amount.setCourtAdvancePaymentType(flat);
    expect(price(amount), 450);
  });

  test('rounding never changes an amount on the way back', () {
    final VendorOnboardingCubit cubit = open(
      base: 1300,
      type: flat,
      advance: 500,
    )..setCourtAdvancePaymentType(percentage);
    expect(price(cubit), 38.46);
    cubit.setCourtAdvancePaymentType(flat);
    expect(price(cubit), 500);
  });

  test('what was typed last is what is kept', () {
    final VendorOnboardingCubit cubit = open()
      ..setCourtAdvancePaymentType(flat)
      ..setCourtAdvancePrice(500)
      ..setCourtAdvancePaymentType(percentage);
    expect(price(cubit), 50);
  });

  test('without a base price each type has its own value', () {
    final VendorOnboardingCubit cubit = open(base: null)
      ..setCourtAdvancePaymentType(flat);
    expect(price(cubit), isNull);
    cubit
      ..setCourtAdvancePrice(400)
      ..setCourtAdvancePaymentType(percentage);
    expect(price(cubit), 30);
  });

  test('with nothing to keep, the minimum is filled in', () {
    final VendorOnboardingCubit cubit = open()
      ..setCourtAdvancePrice(null)
      ..setCourtAdvancePaymentType(flat);
    expect(price(cubit), 200);
  });

  test('a new base price moves the minimum, not a saved amount', () {
    final VendorOnboardingCubit saved = open(type: flat, advance: 450)
      ..setCourtBasePrice(1500);
    expect(price(saved), 450);
    final VendorOnboardingCubit minimum = open(type: flat, advance: 200)
      ..setCourtBasePrice(1500);
    expect(price(minimum), 300);
  });

  testWidgets('the field shows the kept value and typing changes it', (
    WidgetTester tester,
  ) async {
    final VendorOnboardingCubit cubit = open();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocBuilder<VendorOnboardingCubit, VendorOnboardingState>(
              bloc: cubit,
              builder: (_, VendorOnboardingState state) =>
                  CourtBookingPaymentSection(
                    cubit: cubit,
                    court: state.activeCourt!,
                    subsectionIndex: 0,
                  ),
            ),
          ),
        ),
      ),
    );
    String shown() =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.text;
    expect(shown(), '30');
    await tester.tap(find.text('Flat'));
    await tester.pump();
    expect(shown(), '300');
    await tester.enterText(find.byType(EditableText), '600');
    await tester.pump();
    await tester.tap(find.text('Percentage'));
    await tester.pump();
    expect(shown(), '60');
    // Let the draft's delayed save finish.
    await tester.pump(const Duration(seconds: 5));
  });
}
