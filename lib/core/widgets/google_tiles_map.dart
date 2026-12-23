import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hamro_futsal/core/config/app_environment.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

abstract final class GoogleMapTilesSession {
  static String? _token;
  static DateTime? _expiresAt;
  static Future<String?>? _pending;
  // After a refusal (API not enabled, billing off, key restricted) callers
  // go straight to OpenStreetMap for a while instead of waiting on Google.
  static DateTime? _retryAfter;

  static String get _key => AppEnvironment.read('GOOGLE_MAPS_API_KEY');

  static Future<String?> urlTemplate() async {
    final String? token = await _session();
    if (token == null) return null;
    return 'https://tile.googleapis.com/v1/2dtiles/{z}/{x}/{y}'
        '?session=$token&key=$_key';
  }

  static Future<String?> _session() {
    final DateTime? expiresAt = _expiresAt;
    if (_token != null &&
        expiresAt != null &&
        DateTime.now().isBefore(
          expiresAt.subtract(const Duration(minutes: 10)),
        )) {
      return Future<String?>.value(_token);
    }
    final DateTime? retryAfter = _retryAfter;
    if (retryAfter != null && DateTime.now().isBefore(retryAfter)) {
      return Future<String?>.value(null);
    }
    return _pending ??= _create().whenComplete(() => _pending = null);
  }

  static Future<String?> _create() async {
    if (_key.isEmpty) return null;
    try {
      final http.Response response = await http
          .post(
            Uri.https(
              'tile.googleapis.com',
              '/v1/createSession',
              <String, String>{'key': _key},
            ),
            headers: const <String, String>{'Content-Type': 'application/json'},
            body: jsonEncode(<String, Object>{
              'mapType': 'roadmap',
              'language': 'en-US',
              'region': 'NP',
              // 512px tiles drawn into 256px cells: sharp on Retina screens.
              'scale': 'scaleFactor2x',
              'highDpi': true,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        if (kDebugMode) {
          // Google's own reason — e.g. SERVICE_DISABLED when the Map Tiles
          // API is not enabled in the key's Cloud project. The picker falls
          // back to OpenStreetMap tiles meanwhile.
          debugPrint(
            '[GoogleMapTiles] createSession ${response.statusCode} '
            '(${AppEnvironment.name} key): ${response.body}',
          );
        }
        _retryAfter = DateTime.now().add(const Duration(minutes: 10));
        return null;
      }
      final Map<String, dynamic> body =
          jsonDecode(response.body) as Map<String, dynamic>;
      final String? token = body['session'] as String?;
      if (token == null || token.isEmpty) return null;
      final int? expiry = int.tryParse('${body['expiry'] ?? ''}');
      _token = token;
      _expiresAt = expiry == null
          ? DateTime.now().add(const Duration(days: 1))
          : DateTime.fromMillisecondsSinceEpoch(expiry * 1000);
      return token;
    } catch (_) {
      return null;
    }
  }
}

abstract final class OsmTiles {
  static const String urlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String attribution = '© OpenStreetMap contributors';

  static const int maxNativeZoom = 19;
}

/// The tile source a desktop map draws: Google's Map Tiles when the key is
/// allowed to use them, otherwise OpenStreetMap's, which need no key.
class DesktopTileSource {
  const DesktopTileSource._(this.urlTemplate, {required this.isOsm});

  final String urlTemplate;
  final bool isOsm;

  String get attribution => isOsm ? OsmTiles.attribution : 'Google';
  int get maxNativeZoom => isOsm ? OsmTiles.maxNativeZoom : 20;

  static Future<DesktopTileSource> resolve() async {
    final String? url = await GoogleMapTilesSession.urlTemplate();
    return url == null
        ? const DesktopTileSource._(OsmTiles.urlTemplate, isOsm: true)
        : DesktopTileSource._(url, isOsm: false);
  }
}

/// A non-interactive desktop map preview (for cards inside scrolling pages).
class DesktopMapPreview extends StatefulWidget {
  const DesktopMapPreview({
    super.key,
    required this.latitude,
    required this.longitude,
    this.zoom = 15,
    this.placeholderColor = const Color(0xFFE0E0E0),
  });

  final double latitude;
  final double longitude;
  final double zoom;
  final Color placeholderColor;

  @override
  State<DesktopMapPreview> createState() => _DesktopMapPreviewState();
}

class _DesktopMapPreviewState extends State<DesktopMapPreview> {
  final MapController _controller = MapController();
  DesktopTileSource? _source;

  @override
  void initState() {
    super.initState();
    DesktopTileSource.resolve().then((DesktopTileSource source) {
      if (mounted) setState(() => _source = source);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DesktopTileSource? source = _source;
    if (source == null) return ColoredBox(color: widget.placeholderColor);
    // The card's own tap opens the full map; the preview itself stays still
    // so it never steals the page's scroll.
    return IgnorePointer(
      child: GoogleTilesMap(
        urlTemplate: source.urlTemplate,
        latitude: widget.latitude,
        longitude: widget.longitude,
        controller: _controller,
        initialZoom: widget.zoom,
        attribution: source.attribution,
        maxNativeZoom: source.maxNativeZoom,
      ),
    );
  }
}

class GoogleTilesMap extends StatelessWidget {
  const GoogleTilesMap({
    super.key,
    required this.urlTemplate,
    required this.latitude,
    required this.longitude,
    required this.controller,
    this.initialZoom = 16,
    this.bottomPadding = 0,
    this.showMarker = true,
    this.onTap,
    this.onMapReady,
    this.attribution = 'Google',
    this.maxNativeZoom = 20,
  });

  final String urlTemplate;
  final double latitude;
  final double longitude;
  final MapController controller;
  final double initialZoom;

  final double bottomPadding;

  final bool showMarker;

  final void Function(double latitude, double longitude)? onTap;

  final VoidCallback? onMapReady;

  final String attribution;

  final int maxNativeZoom;

  static const double minZoom = 3;
  static const double maxZoom = 20;

  @override
  Widget build(BuildContext context) {
    final LatLng point = LatLng(latitude, longitude);
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: point,
        initialZoom: initialZoom,
        minZoom: minZoom,
        maxZoom: maxZoom,
        backgroundColor: LightColor.background,
        onMapReady: onMapReady,
        onTap: onTap == null
            ? null
            : (TapPosition _, LatLng at) => onTap!(at.latitude, at.longitude),
        interactionOptions: const InteractionOptions(
          // Pan, pinch, scroll-wheel and double-tap zoom; no rotation, to
          // match the phone map.
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: <Widget>[
        TileLayer(
          urlTemplate: urlTemplate,
          maxNativeZoom: maxNativeZoom,
          maxZoom: maxZoom,
          userAgentPackageName: 'com.hamrofutsal.app',
          tileDisplay: const TileDisplay.fadeIn(
            duration: Duration(milliseconds: 120),
          ),
        ),
        MarkerLayer(
          markers: <Marker>[
            if (showMarker)
              Marker(
                point: point,
                width: 44,
                height: 44,
                alignment: Alignment.topCenter,
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 44,
                  color: LightColor.secondaryColor,
                  shadows: <Shadow>[
                    Shadow(color: Color(0x55000000), blurRadius: 6),
                  ],
                ),
              ),
          ],
        ),
        // The tiles' provider must be credited on the map.
        Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: SimpleAttributionWidget(
            source: Text(attribution),
            alignment: Alignment.bottomLeft,
          ),
        ),
      ],
    );
  }
}
