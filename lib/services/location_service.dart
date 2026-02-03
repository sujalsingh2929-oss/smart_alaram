import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationService {
  /// Check and request location permissions
  static Future<bool> requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  /// Get current device location
  static Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  /// Calculate distance between two coordinates in meters
  static double calculateDistance(LatLng from, LatLng to) {
    return Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }

  /// Calculate estimated travel time based on distance
  /// Assumes average speed of 40 km/h in city traffic
  static int calculateTravelTimeMinutes(LatLng from, LatLng to, {double speedKmh = 40}) {
    final distanceMeters = calculateDistance(from, to);
    final distanceKm = distanceMeters / 1000;
    final timeHours = distanceKm / speedKmh;
    final timeMinutes = (timeHours * 60).ceil();
    return timeMinutes;
  }

  /// Calculate estimated travel time with traffic multiplier
  /// Traffic multiplier: 1.0 = no traffic, 1.5 = medium traffic, 2.0 = heavy traffic
  static int calculateTravelTimeWithTraffic(
    LatLng from,
    LatLng to, {
    double speedKmh = 40,
    double trafficMultiplier = 1.3,
  }) {
    final baseTime = calculateTravelTimeMinutes(from, to, speedKmh: speedKmh);
    return (baseTime * trafficMultiplier).ceil();
  }

  /// Format distance for display
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    }
    final km = meters / 1000;
    return '${km.toStringAsFixed(1)} km';
  }

  /// Check if location services are enabled
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Open location settings
  static Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}
