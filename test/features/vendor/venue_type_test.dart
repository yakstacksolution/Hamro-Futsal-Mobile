import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_court_options_use_case.dart';
import 'package:hamro_futsal/features/vendor/data/model/vendor_onboarding_response_model.dart';
import 'package:hamro_futsal/features/vendor/data/vendor_draft_repository.dart';
import 'package:hamro_futsal/features/vendor/domain/repository/vendor_onboarding_repository.dart';
import 'package:hamro_futsal/features/vendor/domain/usecase/vendor_onboarding_usecase.dart';
import 'package:hamro_futsal/features/vendor/presentation/bloc/vendor_onboarding_cubit/vendor_onboarding_cubit.dart';
import 'package:hamro_futsal/features/vendor/presentation/bloc/vendor_onboarding_cubit/vendor_onboarding_state.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_api_payload.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_drafts.dart';
import 'package:hamro_futsal/features/vendor/presentation/validation/vendor_onboarding_validator.dart';
import 'package:hamro_futsal/features/vendor/presentation/widgets/vendor_onboarding/venue_type_dropdown.dart';

void main() {
  final VendorOnboardingState state = VendorOnboardingState.initial().copyWith(
    futsal: const FutsalDraft(title: 'Arena', venueTypeId: 3),
  );

  test('create and update both send venue_type_id', () {
    expect(state.toFutsalBody()['venue_type_id'], 3);
    final Map<String, dynamic> update = state.toFutsalBody(
      mainStep: 0,
      subStep: 0,
      futsalId: 12,
      currentSubstepOnly: true,
    );
    expect(update['venue_type_id'], 3);
    expect(update['venue_id'], 12);
  });

  test('venue_type_id is left out when nothing is selected', () {
    expect(
      VendorOnboardingState.initial().toFutsalBody().containsKey(
        'venue_type_id',
      ),
      isFalse,
    );
  });

  test('the saved type is read back, flat or nested', () {
    int? read(Map<String, dynamic> json) =>
        VendorOnboardingResponseModel.fromJson(json).toDraft().venueTypeId;
    expect(read(<String, dynamic>{'venue_type_id': '3'}), 3);
    expect(
      read(<String, dynamic>{
        'venue_type': <String, dynamic>{'id': 4, 'name': 'Futsal'},
      }),
      4,
    );
    expect(FutsalDraft.fromJson(state.futsal.toJson()).venueTypeId, 3);
  });

  test('the get-venue payload fills the venue steps', () {
    final VendorOnboardingResponseModel venue =
        VendorOnboardingResponseModel.fromJson(<String, dynamic>{
          'status': 'success',
          'data': <String, dynamic>{
            'main_step': 2,
            'sub_step': 2,
            'id': 1,
            'vendor_onboarding_id': null,
            'futsal_name': 'Dhananjay sport',
            'venue_type_id': 1,
            'venue_type': <String, dynamic>{
              'id': 1,
              'name': 'Futsal',
              'slug': 'futsal',
              'icon': null,
            },
            'slug': 'dhananjay-sport',
            'registration_number': 'Reg1',
            'phone': '9800000000',
            'email': 'futsal@example.com',
            'social_link': null,
            'description': '<p>About</p>',
            'futsal_address': 'Nagarjun',
            'exact_address': 'Raj Kulo Marg',
            'latitude': '27.73306600',
            'longitude': '85.28400990',
            'cancelled_policy': '<ul><li>Policy</li></ul>',
            'futsal_rules': '<ul><li>Rules</li></ul>',
            'onboarding_completed': true,
            'cover_image_media': <String, dynamic>{
              'id': 562,
              'name': 'cover',
              'full_url': 'https://example.com/cover.jpg',
            },
            'gallery_media': <dynamic>[
              <String, dynamic>{
                'id': 560,
                'name': 'photo',
                'full_url': 'https://example.com/photo.jpg',
              },
            ],
            'company_document_media': <dynamic>[
              <String, dynamic>{
                'id': 561,
                'name': 'doc',
                'full_url': 'https://example.com/doc.jpg',
                'verification_status': 'pending',
              },
            ],
          },
        });
    final FutsalDraft draft = venue.toDraft();
    expect(venue.id, 1);
    expect(venue.onboardingCompleted, isTrue);
    expect(draft.venueTypeId, 1);
    expect(draft.venueTypeName, 'Futsal');
    expect(draft.websiteOrSocialLink, isEmpty);

    final Map<String, dynamic> body = VendorOnboardingState.initial()
        .copyWith(futsal: draft)
        .toFutsalBody(futsalId: venue.id);
    expect(body['venue_type_id'], 1);
    expect(body['latitude'], '27.7330660');
    expect(body['cover_image_id'], 562);
    expect(body['gallery_image_ids'], <int>[560]);
    expect(body['company_document_ids'], <int>[561]);

    for (final (int section, int step) in <(int, int)>[
      (0, 0), (0, 1), (0, 2), (1, 0), (1, 1), (2, 0), (2, 1), (2, 2), //
    ]) {
      expect(
        VendorOnboardingValidator.validateFutsalSubstep(
          draft,
          section,
          step,
        ).isValid,
        isTrue,
        reason: 'step $section/$step',
      );
    }
  });

  testWidgets('the saved type shows even when the list fails to load', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VenueTypeDropdown(
            selectedId: 9,
            selectedName: 'Retired type',
            onChanged: (_, _) {},
            useCase: GetCourtOptionsUseCase(_Repo()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Retired type'), findsOneWidget);

    // Loaded, but this type is not in the list.
    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Retired type'), findsOneWidget);
  });

  test('only active and approved venues lock the type', () {
    bool approved(String? status) => VendorOnboardingResponseModel.fromJson(
      <String, dynamic>{'id': 1, 'status': status},
    ).isApproved;
    expect(approved('active'), isTrue);
    expect(approved('Approved'), isTrue);
    for (final String? status in <String?>[
      'pending', 'inactive', 'rejected', null, //
    ]) {
      expect(approved(status), isFalse, reason: '$status');
    }
  });

  test('an approved venue never sends venue_type_id', () {
    final VendorOnboardingState approved = state.copyWith(venueApproved: true);
    for (final bool currentSubstepOnly in <bool>[true, false]) {
      final Map<String, dynamic> body = approved.toFutsalBody(
        mainStep: 0,
        subStep: 0,
        futsalId: 12,
        currentSubstepOnly: currentSubstepOnly,
      );
      expect(body.containsKey('venue_type_id'), isFalse);
      expect(body['futsal_name'], 'Arena');
    }
  });

  test('approval follows fetch and save responses', () async {
    final _VendorRepo repo = _VendorRepo();
    final VendorOnboardingCubit cubit = VendorOnboardingCubit(
      const EphemeralVendorDraftRepository(),
      onboardingUseCase: VendorOnboardingUseCase(repo),
    );
    addTearDown(cubit.close);
    await cubit.fetchVendorOnboarding('arena');
    expect(cubit.state.venueApproved, isFalse);

    Future<void> save(String? status) async {
      repo.status = status;
      cubit.selectSection(0);
      expect(await cubit.next(), isNull);
    }

    await save('active');
    expect(repo.lastBody!['venue_type_id'], 3);
    expect(cubit.state.venueApproved, isTrue);

    // No status in the response: still approved, and the type is not sent.
    await save(null);
    expect(repo.lastBody!.containsKey('venue_type_id'), isFalse);
    expect(cubit.state.venueApproved, isTrue);
  });

  testWidgets('read-only shows the type but does not open', (
    WidgetTester tester,
  ) async {
    final _Repo repo = _Repo();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VenueTypeDropdown(
            selectedId: 1,
            selectedName: 'Futsal',
            readOnly: true,
            onChanged: (_, _) => fail('must not change'),
            useCase: GetCourtOptionsUseCase(repo),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Futsal'));
    await tester.pumpAndSettle();
    expect(find.text('Futsal'), findsOneWidget);
    expect(
      find.text(StringConstants.venueTypeLockedAfterApproval),
      findsOneWidget,
    );
    expect(repo._calls, 0);
  });

  testWidgets('retries after a failed load, then picks a type', (
    WidgetTester tester,
  ) async {
    int? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VenueTypeDropdown(
            selectedId: null,
            onChanged: (int id, String name) => picked = id,
            useCase: GetCourtOptionsUseCase(_Repo()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.refresh_rounded), findsNothing);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cricket'));
    await tester.pumpAndSettle();
    expect(picked, 2);
    expect(find.text('Cricket'), findsOneWidget);
  });
}

final class _Repo implements PublicRepository {
  int _calls = 0;

  @override
  Future<Either<AppException, List<PublicOptionModel>>> getVenueTypes() async {
    if (_calls++ == 0) {
      return left(DefaultException(errorMessage: 'offline', statusCode: 0));
    }
    return right(<PublicOptionModel>[
      PublicOptionModel.fromJson(const <String, dynamic>{
        'id': 1,
        'name': 'Futsal',
      }),
      PublicOptionModel.fromJson(const <String, dynamic>{
        'id': 2,
        'name': 'Cricket',
      }),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _VendorRepo implements VendorOnboardingRepository {
  String? status = 'pending';
  Map<String, dynamic>? lastBody;

  VendorOnboardingResponseModel get _venue =>
      VendorOnboardingResponseModel.fromJson(<String, dynamic>{
        'id': 12,
        'futsal_name': 'Arena',
        'slug': 'arena',
        'phone': '9800000000',
        'email': 'futsal@example.com',
        'venue_type_id': 3,
        'status': status,
      });

  @override
  Future<Either<AppException, VendorOnboardingResponseModel>>
  fetchVendorOnboardingFutsal(String venueSlug) async => right(_venue);

  @override
  Future<Either<AppException, VendorOnboardingResponseModel>> updateFutsal(
    Map<String, dynamic> body,
  ) async {
    lastBody = body;
    return right(_venue);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
