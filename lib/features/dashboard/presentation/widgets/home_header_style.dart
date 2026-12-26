import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/app_theme_controller.dart';

/// Colours of the home page. The green is the app's own, as on the bottom bar;
/// dark mode uses the app's palette throughout.
abstract final class HomeHeaderColors {
  static bool get _isDark => AppThemeController.instance.isDark;

  static Color get page =>
      _isDark ? LightColor.background : const Color(0xFFF6F8F7);
  static Color get ink =>
      _isDark ? LightColor.primaryTextColor : const Color(0xFF17211B);
  static Color get inkMuted =>
      _isDark ? LightColor.secondaryTextColor : const Color(0xFF404A44);
  static Color get hint =>
      _isDark ? LightColor.hintTextColor : const Color(0xFF5E6963);
  static Color get surface => _isDark ? LightColor.cardColor : Colors.white;
  static Color get border =>
      _isDark ? LightColor.greyBorderColor : const Color(0xFFE0E6E2);
  static Color get green => LightColor.brandTextColor;
  static Color get filterIcon =>
      _isDark ? LightColor.brandTextColor : const Color(0xFF32674C);
  static Color get greenSoft =>
      _isDark ? LightColor.secondarySoft : const Color(0xFFE8F1EB);

  /// Fill behind white content, so it stays deep in dark mode.
  static const Color greenFill = LightColor.secondaryColor;
}

/// Sets the home page's typeface for everything below it.
class HomeHeaderTheme extends StatelessWidget {
  const HomeHeaderTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? appFont = theme.textTheme.bodyMedium?.fontFamily;
    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(
          fontFamily: 'Figtree',
          // Figtree has no Devanagari, for Nepali and Hindi.
          fontFamilyFallback: <String>[?appFont],
          letterSpacingFactor: 0,
        ),
      ),
      child: child,
    );
  }
}
