import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:hamro_futsal/core/theme/app_theme_controller.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/pages/vendor_operations_home.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppSettings().init(
      SharedPreferencesWrapper(await SharedPreferences.getInstance()),
    );
  });

  testWidgets('the bar behind "Availability" follows the theme', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(384, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final AppThemeController theme = AppThemeController.instance;
    addTearDown(() => theme.setDarkMode(false));
    theme.setDarkMode(true);
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: theme,
        builder: (_, _) => MaterialApp(
          theme: FutsalTheme.lightTheme,
          darkTheme: FutsalTheme.darkTheme,
          themeMode: theme.isDark ? ThemeMode.dark : ThemeMode.light,
          home: const Scaffold(body: VendorOperationsHome(demo: true)),
        ),
      ),
    );
    Future<void> settle() async {
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Color? bar() => tester
        .widget<Material>(
          find
              .ancestor(
                of: find.text('Availability'),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;

    await settle();
    final Color dark = BookingsColors.page;
    expect(bar(), dark);
    theme.setDarkMode(false);
    await settle();
    expect(BookingsColors.page, isNot(dark));
    expect(bar(), BookingsColors.page);
    theme.setDarkMode(true);
    await settle();
    expect(bar(), dark);
    await tester.pumpWidget(const SizedBox());
  });
}
