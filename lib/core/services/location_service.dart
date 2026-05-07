import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  /// Requests permission and fetches the current GPS [Position].
  /// Throws a descriptive [Exception] if permission is denied or
  /// location services are disabled.
  static Future<Position> getCurrentPosition() async {
    // 1. Check / request permission FIRST
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'PERMISSION_DENIED';
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      throw 'PERMISSION_PERMANENTLY_DENIED';
    }

    // 2. Check if GPS is enabled
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'GPS_DISABLED';
    }

    // 3. Fetch position
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  /// Converts [latitude] + [longitude] into a human-readable address string.
  /// Falls back to raw coordinates if geocoding fails.
  static Future<String> getAddressFromLatLng(
      double latitude, double longitude) async {
    try {
      final placemarks =
          await placemarkFromCoordinates(latitude, longitude);

      if (placemarks.isEmpty) return '$latitude, $longitude';

      final place = placemarks.first;

      // Build a clean address string from available parts.
      final parts = [
        place.name,
        place.thoroughfare,
        place.subLocality,
        place.locality,
        place.administrativeArea,
        place.country,
      ].where((p) => p != null && p.trim().isNotEmpty).toList();

      return parts.isNotEmpty ? parts.join(', ') : '$latitude, $longitude';
    } catch (_) {
      return '$latitude, $longitude';
    }
  }
}
