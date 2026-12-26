import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_review_model.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/bookings_page.dart';
import 'package:hamro_futsal/features/profile/data/model/profile_model.dart';
import 'package:hamro_futsal/features/profile/domain/repository/profile_repository.dart';
import 'package:hamro_futsal/features/profile/domain/usecase/profile_usecase.dart';
import 'package:hamro_futsal/features/profile/presentation/profile_bloc/profile_bloc.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';

/// Tablet and desktop move "Futsal Bookings / My Bookings" and the statuses
/// into a panel on the left; the phone keeps them across the top.
void main() {
  Future<_SpyRepository> pump(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final _SpyRepository bookings = _SpyRepository();
    final ProfileBloc profile = ProfileBloc(
      ProfileUseCase(_VendorProfileRepository()),
    )..add(const FetchProfileEvent());
    addTearDown(profile.close);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? _) => MaterialApp(
          home: Scaffold(
            body: BlocProvider<ProfileBloc>.value(
              value: profile,
              child: BookingsPage(
                repository: bookings,
                optionsRepository: _NoVenueTypes(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return bookings;
  }

  for (final Size size in const <Size>[
    Size(600, 960),
    Size(820, 1180),
    Size(1440, 1000),
  ]) {
    testWidgets('${size.width.toInt()} px: lists and statuses on the left', (
      tester,
    ) async {
      final _SpyRepository bookings = await pump(tester, size);
      expect(tester.takeException(), isNull);

      final Finder panel = find.byKey(const Key('bookings-side-panel'));
      expect(panel, findsOneWidget);
      // No top tab bar on wide layouts.
      expect(find.byType(TabBar), findsNothing);

      // The panel sits left of the search field, both starting near the top.
      final Rect panelRect = tester.getRect(panel);
      final Rect searchRect = tester.getRect(
        find.byKey(const Key('booking-search-field')),
      );
      expect(panelRect.right, lessThanOrEqualTo(searchRect.left));
      expect(panelRect.top, lessThan(searchRect.bottom));

      // Every status is a row in the panel, not a chip across the top.
      for (final String status in <String>[
        'all',
        'pending',
        'confirmed',
        'completed',
        'cancelled',
      ]) {
        expect(
          find.byKey(Key('bookings-panel-status-$status')),
          findsOneWidget,
        );
      }

      // Switching to My Bookings from the panel fetches that list.
      expect(bookings.myCalls, 0);
      await tester.tap(find.byKey(const Key('bookings-panel-mine')));
      await tester.pumpAndSettle();
      expect(bookings.myCalls, greaterThan(0));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('phone switches lists at the top', (tester) async {
    await pump(tester, const Size(390, 844));
    expect(find.byKey(const Key('bookings-side-panel')), findsNothing);
    expect(find.text(StringConstants.venueBookings), findsOneWidget);
    expect(find.byKey(const Key('booking-status-tabs')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

final class _NoVenueTypes implements PublicRepository {
  @override
  Future<Either<AppException, List<PublicOptionModel>>>
  getMyVenueTypes() async => right(const <PublicOptionModel>[]);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _VendorProfileRepository implements ProfileRepository {
  @override
  Future<Either<AppException, ProfileModel>> getProfile() async => right(
    ProfileModel(
      status: 'success',
      message: 'OK',
      data: UserData(
        id: 1,
        fullName: 'Ram Vendor',
        email: 'vendor@example.com',
        role: 'vendor',
        requiresVendorOnboarding: false,
      ),
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _SpyRepository implements BookingRepository {
  int myCalls = 0;

  final BookingModel _booking = BookingModel(
    id: 1,
    bookingRef: 'HF-1',
    courtName: 'Court A',
    futsalName: 'Goal Arena',
    date: DateTime(2026, 9, 10),
    startTime: '18:00',
    endTime: '19:00',
    status: BookingStatus.confirmed,
    amount: 1800,
  );

  PaginatedBookings _page(BookingListQuery query) => PaginatedBookings(
    items: <BookingModel>[_booking],
    currentPage: 1,
    lastPage: 1,
    perPage: query.perPage,
    total: 1,
    hasMorePages: false,
  );

  @override
  Future<Either<AppException, PaginatedBookings>> getFutsalBookings(
    BookingListQuery query,
  ) async => right(_page(query));

  @override
  Future<Either<AppException, PaginatedBookings>> getMyBookings(
    BookingListQuery query,
  ) async {
    myCalls++;
    return right(_page(query));
  }

  @override
  Future<Either<AppException, BookingModel>> getBookingDetails(int id) async =>
      right(_booking);

  @override
  Future<Either<AppException, BookingReviewModel?>> getBookingReview(
    int bookingId,
  ) async => right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
