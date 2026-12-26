import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/app_theme_controller.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';

/// Colours of the bookings page on phones: the home page's, plus the few that
/// only bookings need.
abstract final class BookingsColors {
  static bool get _isDark => AppThemeController.instance.isDark;

  static Color _pick(int light, Color dark) => _isDark ? dark : Color(light);

  static Color get page => HomeHeaderColors.page;
  static Color get surface => HomeHeaderColors.surface;
  static Color get ink => HomeHeaderColors.ink;
  static Color get muted => HomeHeaderColors.hint;
  static Color get green => HomeHeaderColors.green;

  /// Behind white text, so it stays deep in dark mode.
  static Color get greenFill => HomeHeaderColors.greenFill;

  static Color get segment => _pick(0xFFEBF0ED, LightColor.background);
  static Color get segmentMuted => HomeHeaderColors.inkMuted;
  static Color get fieldBorder => _pick(0xFFD3DCD7, LightColor.greyBorderColor);
  static Color get cardBorder => HomeHeaderColors.border;
  static Color get divider => _pick(0xFFE9EEEB, LightColor.dividerColor);

  /// The dot and the word of a status.
  static (Color, Color) status(BookingStatus status) => switch (status) {
    BookingStatus.pending => (
      const Color(0xFFCE8E31),
      _pick(0xFF82551A, const Color(0xFFE0A95A)),
    ),
    BookingStatus.confirmed => (
      const Color(0xFF498869),
      _pick(0xFF305344, LightColor.brandTextColor),
    ),
    BookingStatus.completed => (
      const Color(0xFF6B7F9C),
      _pick(0xFF44536A, const Color(0xFFA9B8CF)),
    ),
    BookingStatus.cancelled || BookingStatus.rejected => (
      const Color(0xFFC9574E),
      _pick(0xFF8F3A33, const Color(0xFFE58C85)),
    ),
  };
}

/// The page's text styles. The typeface comes from the [HomeHeaderTheme] the
/// page sits in, so [context] must be below it.
///
/// Reads the one style it needs: a card asks for several of these while it
/// scrolls in, and the app's whole text theme is a dozen styles each time.
TextStyle bookingsText(
  BuildContext context, {
  required double size,
  required Color color,
  FontWeight weight = FontWeight.w400,
  double height = 1.4,
  double spacing = 0,
}) => (Theme.of(context).textTheme.bodyMedium ?? const TextStyle()).copyWith(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: height,
  letterSpacing: spacing,
);

enum BookingsGlyph {
  plus('<path d="M12 4.5v15M4.5 12h15"/>'),
  chevronDown('<path d="m6 9.5 6 6 6-6"/>'),
  chevronLeft('<path d="m14.5 6-6 6 6 6"/>'),
  chevronRight('<path d="m9.5 6 6 6-6 6"/>'),
  home(
    '<path d="M3.5 10.9c0-1 .45-1.9 1.2-2.5L10 4.1a3.2 3.2 0 0 1 4 0l5.3 4.3'
    'c.75.6 1.2 1.5 1.2 2.5V17a3.5 3.5 0 0 1-3.5 3.5H7A3.5 3.5 0 0 1 3.5 17z'
    'M9 16.2h6"/>',
  ),
  bell(
    '<path d="M12 3a6 6 0 0 0-6 6v3.1c0 .7-.2 1.3-.6 1.9l-.9 1.4'
    'c-.6.95.05 2.1 1.2 2.1h12.6c1.15 0 1.8-1.15 1.2-2.1l-.9-1.4'
    'c-.4-.6-.6-1.2-.6-1.9V9a6 6 0 0 0-6-6z'
    'M9.8 20.6c.6.5 1.4.8 2.2.8s1.6-.3 2.2-.8"/>',
  ),
  dashboard(
    '<rect x="3.6" y="3.6" width="7" height="7" rx="2.2"/>'
    '<rect x="13.4" y="3.6" width="7" height="7" rx="2.2"/>'
    '<rect x="3.6" y="13.4" width="7" height="7" rx="2.2"/>'
    '<rect x="13.4" y="13.4" width="7" height="7" rx="2.2"/>',
  );

  const BookingsGlyph(this.paths);

  final String paths;
}

/// Thin line icons drawn to match the page.
class BookingsIcon extends StatelessWidget {
  const BookingsIcon(
    this.glyph, {
    super.key,
    required this.size,
    required this.color,
    this.strokeWidth = 1.9,
  });

  final BookingsGlyph glyph;
  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none"'
    ' stroke="#000" stroke-width="$strokeWidth" stroke-linecap="round"'
    ' stroke-linejoin="round">${glyph.paths}</svg>',
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

/// The white pill of the bookings page's switch.
class BookingsSegmentedChoice extends StatelessWidget {
  const BookingsSegmentedChoice({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BookingsColors.segment,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selectedIndex,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOut,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == selectedIndex
                          ? BookingsColors.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bookingsText(
                        context,
                        size: 14,
                        color: i == selectedIndex
                            ? BookingsColors.ink
                            : BookingsColors.segmentMuted,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
