import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/features/vendor_operations/data/demo/vendor_ops_demo.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/pages/vendor_operations_home.dart';

Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump(VendorOpsDemoStore.latency ~/ 2);
  }
}

/// The Week table keeps its dates over its slots while either scrolls, and on
/// wide screens its controls sit in the pinned Availability bar.
void main() {
  setUpAll(() async => AppSettings().init(_MemoryPreferences()));
  setUp(() {
    // Saturday 26 Sep 2026, 10:00 in Kathmandu.
    KathmanduClock.debugSetUtcNow(() => DateTime.utc(2026, 9, 26, 4, 15));
  });
  tearDown(() => KathmanduClock.debugSetUtcNow(null));

  testWidgets('the week day header sticks while the page scrolls', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: FutsalTheme.lightTheme,
        home: const Scaffold(body: VendorOperationsHome(demo: true)),
      ),
    );
    await _settle(tester);
    final Finder page = find.byType(CustomScrollView);
    await tester.scrollUntilVisible(
      find.text('Week'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Week'));
    await _settle(tester);

    // At rest the corner names its column.
    expect(find.text('Time slot'), findsOneWidget);

    // Well past the table's top.
    await tester.drag(page, const Offset(0, -900));
    await tester.pumpAndSettle();

    // Stuck: the corner now carries the week, sitting right under the
    // pinned Availability bar (52 px) at the top of the page.
    expect(find.text('Time slot'), findsNothing);
    final Finder week = find.text('Sep 26 – Oct 2');
    expect(week, findsOneWidget);
    final double pageTop = tester.getTopLeft(page).dy;
    final double headerTop = tester
        .getTopLeft(
          find.ancestor(of: week, matching: find.byType(Container)).first,
        )
        .dy;
    expect(headerTop - pageTop, closeTo(52, 2));

    // Back up: the header returns to its place and names its column again.
    await tester.drag(page, const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(find.text('Time slot'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the days scroll sideways under their own dates', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: FutsalTheme.lightTheme,
        home: const Scaffold(body: VendorOperationsHome(demo: true)),
      ),
    );
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.text('Week'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Week'));
    await _settle(tester);

    // Seven days are wider than a phone: it opens on today, the first.
    final Finder mon = find.bySemanticsLabel(RegExp(r'^Mon 28, ')).first;
    final Finder sun = find.bySemanticsLabel(RegExp(r'^Sun 27, ')).first;
    final double before = tester.getCenter(mon).dx;
    await tester.drag(sun, const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(tester.getCenter(mon).dx, lessThan(before - 100));

    // Monday's header moved with its cells and sits right over them.
    expect(
      tester.getCenter(find.text('28').first).dx,
      closeTo(tester.getCenter(mon).dx, 2),
    );
    semantics.dispose();
  });

  testWidgets('desktop: the week controls sit in the pinned bar, once', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: FutsalTheme.lightTheme,
        home: const Scaffold(body: VendorOperationsHome(demo: true)),
      ),
    );
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.text('Week'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Week'));
    await _settle(tester);

    // One set of controls, level with the Day / Week tabs in the bar, and
    // above the table's own header.
    final Finder weekStart = find.byKey(const Key('ops-week-start'));
    expect(weekStart, findsOneWidget);
    expect(find.byTooltip('Next week'), findsOneWidget);
    final double tabsY = tester.getCenter(find.text('Week')).dy;
    expect(tester.getCenter(weekStart).dy, closeTo(tabsY, 6));
    expect(
      tester.getTopLeft(weekStart).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('ops-week-table'))).dy),
    );
    expect(tester.takeException(), isNull);
  });
}

final class _MemoryPreferences implements Preferences {
  final Map<String, Object> values = <String, Object>{};
  int writes = 0;

  @override
  bool containsKey(String key) => values.containsKey(key);

  @override
  bool? getBool(String key) => values[key] as bool?;

  @override
  double? getDouble(String key) => values[key] as double?;

  @override
  int? getInt(String key) => values[key] as int?;

  @override
  String? getString(String key) => values[key] as String?;

  @override
  List<String> getStringList(String key) =>
      (values[key] as List<String>?) ?? <String>[];

  @override
  Future<bool> remove(String key) async {
    writes++;
    return values.remove(key) != null;
  }

  @override
  Future<bool> setBool(String key, bool value) async {
    writes++;
    values[key] = value;
    return true;
  }

  @override
  Future<bool> setDouble(String key, double value) async {
    writes++;
    values[key] = value;
    return true;
  }

  @override
  Future<bool> setInt(String key, int value) async {
    writes++;
    values[key] = value;
    return true;
  }

  @override
  Future<bool> setString(String key, String value) async {
    writes++;
    values[key] = value;
    return true;
  }

  @override
  Future<bool> setStringList(String key, List<String> permissions) async {
    writes++;
    values[key] = List<String>.from(permissions);
    return true;
  }
}
