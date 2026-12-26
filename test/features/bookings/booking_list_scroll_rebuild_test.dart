import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/domain/usecase/get_bookings_use_case.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_bloc/booking_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_list_card.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_status_page.dart';

/// Two pages of past bookings; the second waits until it is let through.
class _Pages implements BookingRepository {
  final Completer<bool> second = Completer<bool>();
  final List<int> asked = <int>[];

  @override
  Future<Either<AppException, PaginatedBookings>> getFutsalBookings(
    BookingListQuery query,
  ) async {
    asked.add(query.page);
    if (query.page == 2 && !await second.future) {
      return left(DefaultException(errorMessage: 'no', statusCode: 500));
    }
    return right(
      PaginatedBookings(
        currentPage: query.page,
        lastPage: 2,
        perPage: 15,
        total: 30,
        hasMorePages: query.page < 2,
        items: <BookingModel>[
          for (int i = 0; i < 15; i++)
            BookingModel.fromJson(<String, dynamic>{
              'id': query.page * 100 + i,
              'booking_date': '2020-0${3 - query.page}-${28 - i}',
              'start_time': '06:00',
              'end_time': '07:00',
              'total_amount': 1000,
              'booking_status': 'completed',
              'customer_name': 'Player ${query.page * 100 + i}',
            }),
        ],
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<(_Pages, BookingBloc)> pumpNearEnd(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 800);
    addTearDown(tester.view.reset);
    final _Pages pages = _Pages();
    final BookingBloc bloc = BookingBloc(GetBookingsUseCase(pages))
      ..add(const FetchFutsalBookingsEvent());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<BookingBloc>.value(
            value: bloc,
            child: const BookingStatusPage(
              kind: BookingListKind.futsal,
              filter: BookingStatusFilter.all,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    return (pages, bloc);
  }

  testWidgets('fetching the next page leaves the cards on screen alone', (
    WidgetTester tester,
  ) async {
    final (_Pages pages, BookingBloc bloc) = await pumpNearEnd(tester);
    await tester.pump();
    final List<Widget> before = tester
        .widgetList(find.byType(BookingListCard))
        .toList();
    expect(before, isNotEmpty);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(pages.asked, <int>[1, 2]);
    expect(bloc.state.futsalIsLoadingMore, isTrue);
    for (final Widget card in before) {
      final Finder now = find.byKey(card.key!);
      if (now.evaluate().isNotEmpty) {
        expect(tester.widget(now), same(card), reason: '${card.key} rebuilt');
      }
    }

    pages.second.complete(true);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.textContaining('Player 20'), findsWidgets);
    expect(pages.asked, <int>[1, 2]);
  });

  testWidgets('a failed next page offers a retry and does not ask again', (
    WidgetTester tester,
  ) async {
    final (_Pages pages, _) = await pumpNearEnd(tester);
    pages.second.complete(false);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
    expect(pages.asked, <int>[1, 2]);
  });
}
