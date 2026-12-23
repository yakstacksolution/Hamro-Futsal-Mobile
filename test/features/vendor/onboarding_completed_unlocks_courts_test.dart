import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/vendor/data/model/vendor_onboarding_response_model.dart';
import 'package:hamro_futsal/features/vendor/data/vendor_draft_repository.dart';
import 'package:hamro_futsal/features/vendor/domain/repository/vendor_onboarding_repository.dart';
import 'package:hamro_futsal/features/vendor/domain/usecase/vendor_onboarding_usecase.dart';
import 'package:hamro_futsal/features/vendor/presentation/bloc/vendor_onboarding_cubit/vendor_onboarding_cubit.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_drafts.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_flow.dart';

/// `onboarding_completed: true` from `get-venue/{slug}` opens the Court
/// category, even when the venue's own steps are not all filled in locally.
void main() {
  Future<VendorOnboardingCubit> load(Map<String, dynamic> data) async {
    final VendorOnboardingCubit cubit = VendorOnboardingCubit(
      const EphemeralVendorDraftRepository(),
      onboardingUseCase: VendorOnboardingUseCase(_Repo(data)),
    );
    addTearDown(cubit.close);
    await cubit.fetchVendorOnboarding('dhanawantary-sports');
    return cubit;
  }

  test('onboarding_completed: true unlocks courts', () async {
    final VendorOnboardingCubit cubit = await load(<String, dynamic>{
      'id': 12,
      'name': 'Dhanawantary Sports',
      'slug': 'dhanawantary-sports',
      'main_step': 2,
      'sub_step': 2,
      'onboarding_completed': true,
    });
    expect(cubit.state.onboardingCompleted, isTrue);
    expect(cubit.canAccessCourtCategory, isTrue);
    // Shown as 100% done, though no venue steps are filled in locally.
    expect(cubit.overallCompletion, 1);

    cubit.selectCategory(VendorCategory.court);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.cursor.category, VendorCategory.court);
  });

  test('read from the nested onboarding record too', () async {
    final VendorOnboardingCubit cubit = await load(<String, dynamic>{
      'id': 12,
      'vendor_onboarding': <String, dynamic>{'onboarding_completed': 1},
    });
    expect(cubit.canAccessCourtCategory, isTrue);
  });

  test('the flag is found beside `data` or under vendor_onboarding_data', () {
    expect(
      hasOnboardingCompletedFlag(<String, dynamic>{
        'success': true,
        'onboarding_completed': true,
        'data': <String, dynamic>{'id': 12},
      }),
      isTrue,
    );
    expect(
      VendorOnboardingResponseModel.fromJson(<String, dynamic>{
        'data': <String, dynamic>{
          'id': 12,
          'vendor_onboarding_data': <String, dynamic>{
            'onboarding_completed': 'true',
          },
        },
      }).onboardingCompleted,
      isTrue,
    );
    expect(
      hasOnboardingCompletedFlag(<String, dynamic>{
        'data': <String, dynamic>{'onboarding_completed': false},
      }),
      isFalse,
    );
  });

  test('not completed keeps courts locked until the steps are done', () async {
    final VendorOnboardingCubit cubit = await load(<String, dynamic>{
      'id': 12,
      'name': 'Dhanawantary Sports',
      'onboarding_completed': false,
    });
    expect(cubit.state.onboardingCompleted, isFalse);
    expect(cubit.canAccessCourtCategory, isFalse);
    expect(cubit.overallCompletion, lessThan(1));
  });
}

final class _Repo implements VendorOnboardingRepository {
  _Repo(this.data);

  final Map<String, dynamic> data;

  @override
  Future<Either<AppException, VendorOnboardingResponseModel>>
  fetchVendorOnboardingFutsal(String venueSlug) async => right(
    VendorOnboardingResponseModel.fromJson(<String, dynamic>{'data': data}),
  );

  @override
  Future<Either<AppException, List<CourtDraft>>> fetchCourtsByVenueId(
    int venueId,
  ) async => right(const <CourtDraft>[]);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
