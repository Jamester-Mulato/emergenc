import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../widgets/ec_mapbox.dart';

class CareRoutePath {
  const CareRoutePath({
    required this.points,
    required this.distanceKm,
    required this.minutes,
    this.steps = const [],
  });

  final List<EcGeoPoint> points;
  final double distanceKm;
  final int minutes;

  /// Instructions exactly as the routing provider returned them. Empty when the
  /// provider did not supply any; the UI must say so rather than invent steps.
  final List<String> steps;
}

/// Mapbox Directions, used by the navigation tab. It never invents a route:
/// when the network or token fails the map keeps the straight-line fallback.
class CareRouteService {
  CareRouteService._();

  static Future<CareRoutePath?> fetch({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) async {
    final token = EcMapbox.token.trim();
    if (token.isEmpty) return null;
    final url = Uri.parse(
      'https://api.mapbox.com/directions/v5/mapbox/driving/'
      '$fromLng,$fromLat;$toLng,$toLat'
      '?geometries=geojson&overview=full&steps=true&access_token=$token',
    );
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final routes = data['routes'] as List<dynamic>?;
      if (routes == null || routes.isEmpty) return null;
      final route = routes.first as Map<String, dynamic>;
      final geometry = route['geometry'] as Map<String, dynamic>?;
      final coords = (geometry?['coordinates'] as List<dynamic>?) ?? const [];
      final points = <EcGeoPoint>[];
      for (final raw in coords) {
        final pair = raw as List<dynamic>;
        points.add(
          EcGeoPoint(
            (pair[1] as num).toDouble(),
            (pair[0] as num).toDouble(),
            const Color(0xFF0E7A3E),
          ),
        );
      }
      if (points.length < 2) return null;
      final distance = (route['distance'] as num?)?.toDouble() ?? 0;
      final duration = (route['duration'] as num?)?.toDouble() ?? 0;
      final steps = <String>[];
      final legs = route['legs'] as List<dynamic>? ?? const [];
      for (final leg in legs) {
        final rawSteps = (leg as Map<String, dynamic>)['steps'] as List<dynamic>?;
        for (final raw in rawSteps ?? const []) {
          final step = raw as Map<String, dynamic>;
          final maneuver = step['maneuver'] as Map<String, dynamic>?;
          final instruction = maneuver?['instruction'] as String?;
          if (instruction != null && instruction.trim().isNotEmpty) {
            steps.add(instruction.trim());
          }
        }
      }
      return CareRoutePath(
        points: points,
        distanceKm: distance / 1000,
        minutes: (duration / 60).round().clamp(1, 999),
        steps: steps,
      );
    } catch (_) {
      return null;
    }
  }
}
