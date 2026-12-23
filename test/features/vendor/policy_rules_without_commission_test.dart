import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/vendor/presentation/bloc/vendor_onboarding_cubit/vendor_onboarding_state.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_api_payload.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_drafts.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_flow.dart';
import 'package:hamro_futsal/features/vendor/presentation/validation/vendor_onboarding_validator.dart';

/// Policy & rules is refund/cancellation policy then futsal rules; the
/// commission plan step and its `package_id` are gone.
void main() {
  test('policy & rules has two sub-steps, then business', () {
    final List<VendorSectionDefinition> sections = futsalSectionDefinitions;
    expect(sections[1].substeps.map((s) => s.id), <String>[
      'cancellation_policy',
      'futsal_rules',
    ]);
    expect(FutsalPolicySubstep.values, hasLength(2));
    expect(sections[2].id, 'futsal_business');
  });

  test('no request carries package_id', () {
    final VendorOnboardingState state = VendorOnboardingState.initial()
        .copyWith(
          futsal: const FutsalDraft(
            cancellationPolicy: 'Full refund 24h before.',
            futsalRules: 'No studs.',
          ),
        );
    final Map<String, dynamic> rules = state.toFutsalBody(
      mainStep: 1,
      subStep: 1,
      currentSubstepOnly: true,
    );
    expect(rules, <String, dynamic>{
      'main_step': 1,
      'sub_step': 1,
      'futsal_rules': 'No studs.',
    });
    expect(state.toFutsalBody().containsKey('package_id'), isFalse);
  });

  test('futsal rules is the last policy step to validate', () {
    const FutsalDraft draft = FutsalDraft(
      cancellationPolicy: 'Policy',
      futsalRules: 'Rules',
    );
    expect(
      VendorOnboardingValidator.validateFutsalSubstep(draft, 1, 1).isValid,
      isTrue,
    );
  });
}
