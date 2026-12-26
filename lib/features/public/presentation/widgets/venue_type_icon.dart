import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hamro_futsal/core/utils/custom_image_view.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';

/// A venue type's icon: the server's own when it has one, otherwise a sport
/// icon matched on its slug.
class VenueTypeIcon extends StatelessWidget {
  const VenueTypeIcon({
    super.key,
    required this.type,
    required this.size,
    required this.color,
  });

  final PublicOptionModel type;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (type.hasImage) {
      return CustomImageView(
        url: type.image,
        width: size,
        height: size,
        fit: BoxFit.contain,
        color: color,
        isHidePlaceholderImage: true,
      );
    }
    final String? drawing = _drawingFor(type);
    if (drawing != null) {
      return SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"'
        ' fill="none" stroke="#000" stroke-width="1.8" stroke-linecap="round"'
        ' stroke-linejoin="round">$drawing</svg>',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    }
    return Icon(fallbackFor(type), size: size, color: color);
  }

  /// Line drawings of the most common sports.
  static String? _drawingFor(PublicOptionModel type) {
    final String key = '${type.slug} ${type.name}'.toLowerCase();
    const List<(List<String>, String)> drawings = <(List<String>, String)>[
      (
        <String>['futsal', 'football', 'soccer'],
        '<circle cx="12" cy="12" r="10"/>'
            '<path d="m12 8 3.8 2.8-1.4 4.4H9.6l-1.4-4.4z"/>'
            '<path d="M12 8 V2.2M15.8 10.8l5.6-1.9M14.4 15.2l3.4 4.7M9.6'
            ' 15.2l-3.4 4.7M8.2 10.8 2.6 8.9"/>',
      ),
      (
        <String>['cric'],
        '<path d="M2.6 5.6 5.1 3.1a.8.8 0 0 1 1.1 0l9.2 9.2a.8.8 0 0 1 0'
            ' 1.1l-2.5 2.5a.8.8 0 0 1-1.1 0L2.6 6.7a.8.8 0 0 1 0-1.1z"/>'
            '<path d="M14.2 14.6 21 21.4"/><circle cx="18.8" cy="5" r="2.8"/>',
      ),
      (
        <String>['basketball'],
        '<circle cx="12" cy="12" r="10"/><path d="M2 12h20M12 2v20"/>'
            '<path d="M5.4 4.5a11 11 0 0 1 0 15M18.6 4.5a11 11 0 0 0 0 15"/>',
      ),
      (
        <String>['volleyball'],
        '<circle cx="12" cy="12" r="10"/>'
            '<path d="M11.1 7.1a16.6 16.6 0 0 1 10.9 4M12 12a12.6 12.6 0 0'
            ' 1-8.7 5M16.8 13.6a16.6 16.6 0 0 1-9 7.5M20.7 17a12.8 12.8 0 0'
            ' 0-8.7-5 13.3 13.3 0 0 1 0-10M6.3 3.8a16.6 16.6 0 0 0 1.9'
            ' 11.5"/>',
      ),
      (
        <String>['badminton'],
        '<circle cx="14.5" cy="8.5" r="6.5"/>'
            '<path d="M12.3 2.4v12.2M16.7 2.4v12.2M8.4 6.3h12.2M8.4 10.7h12.2'
            'M9.9 13.1 2.5 20.5"/><circle cx="19" cy="20" r="2.2"/>',
      ),
    ];
    for (final (List<String> words, String drawing) in drawings) {
      if (words.any(key.contains)) return drawing;
    }
    return null;
  }

  static IconData fallbackFor(PublicOptionModel type) {
    final String key = '${type.slug} ${type.name}'.toLowerCase();
    // Order matters: "table tennis" before "tennis".
    const List<(List<String>, IconData)> icons = <(List<String>, IconData)>[
      (<String>['futsal', 'football', 'soccer'], Icons.sports_soccer_rounded),
      // Cricket, and cricksal/cricsal however it is spelled.
      (<String>['cric'], Icons.sports_cricket_rounded),
      (<String>['basketball'], Icons.sports_basketball_rounded),
      (<String>['volleyball'], Icons.sports_volleyball_rounded),
      (<String>['table'], Icons.table_restaurant_rounded),
      (
        <String>['badminton', 'tennis', 'padel', 'pickle', 'squash'],
        Icons.sports_tennis_rounded,
      ),
      (<String>['swim', 'pool'], Icons.pool_rounded),
      (<String>['gym', 'fitness'], Icons.fitness_center_rounded),
      (<String>['hockey'], Icons.sports_hockey_rounded),
      (<String>['golf'], Icons.sports_golf_rounded),
    ];
    for (final (List<String> words, IconData icon) in icons) {
      if (words.any(key.contains)) return icon;
    }
    return Icons.stadium_rounded;
  }
}
