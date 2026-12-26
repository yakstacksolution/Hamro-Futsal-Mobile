import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/recent_search_store.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/search_bar_widget.dart';

void main() {
  setUpAll(() {
    if (!AppSettings().isInitialized) AppSettings().init(_MemoryPreferences());
  });
  setUp(RecentSearchStore.instance.clear);

  late List<String> searched;

  Future<void> pump(WidgetTester tester, {int filterCount = 0}) {
    searched = <String>[];
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[
              ExpandableFocusSearchBar(
                onSubmitted: searched.add,
                onFilterTap: () {},
                filterCount: filterCount,
              ),
              const SizedBox(height: 200, child: Text('outside')),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> search(WidgetTester tester, String term) async {
    await tester.enterText(find.byType(TextField), term);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  testWidgets('the clear button ends the search once', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    await search(tester, 'arena');
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();
    expect(searched, <String>['arena', '']);
  });

  testWidgets('deleting the text by hand ends the search too', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    await search(tester, 'arena');
    await tester.enterText(find.byType(TextField), '');
    expect(searched, <String>['arena', '']);
  });

  testWidgets('clearing text that was never searched does not refetch', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'are');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();
    expect(searched, isEmpty);
  });

  testWidgets('a recent search can be run again or removed', (
    WidgetTester tester,
  ) async {
    RecentSearchStore.instance
      ..add('arena')
      ..add('dhananjay');
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();
    expect(RecentSearchStore.instance.searches.value, <String>['arena']);

    await tester.tap(find.text('arena'));
    await tester.pumpAndSettle();
    expect(searched, <String>['arena']);
  });

  testWidgets('tapping outside closes the field', (WidgetTester tester) async {
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('outside'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('the filter button shows how many filters are on', (
    WidgetTester tester,
  ) async {
    await pump(tester);
    expect(find.text('0'), findsNothing);
    await pump(tester, filterCount: 3);
    expect(find.text('3'), findsOneWidget);
  });
}

final class _MemoryPreferences implements Preferences {
  final Map<String, Object> _values = <String, Object>{};

  @override
  String? getString(String key) => _values[key] as String?;
  @override
  Future<bool> setString(String key, String value) async {
    _values[key] = value;
    return true;
  }

  @override
  List<String> getStringList(String key) =>
      (_values[key] as List<String>?) ?? <String>[];
  @override
  Future<bool> setStringList(String key, List<String> value) async {
    _values[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _values[key] as bool?;
  @override
  Future<bool> setBool(String key, bool value) async {
    _values[key] = value;
    return true;
  }

  @override
  double? getDouble(String key) => _values[key] as double?;
  @override
  Future<bool> setDouble(String key, double value) async {
    _values[key] = value;
    return true;
  }

  @override
  int? getInt(String key) => _values[key] as int?;
  @override
  Future<bool> setInt(String key, int value) async {
    _values[key] = value;
    return true;
  }

  @override
  bool containsKey(String key) => _values.containsKey(key);

  @override
  Future<bool> remove(String key) async {
    _values.remove(key);
    return true;
  }
}
