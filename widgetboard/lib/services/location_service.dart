import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  static const String _latKey = 'user_latitude';
  static const String _lonKey = 'user_longitude';
  static const String _cityKey = 'user_city';
  static const String _countryKey = 'user_country';

  /// Check if location services are enabled and permissions are granted
  Future<bool> checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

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

  /// Request location permission
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkLocationPermission();
      if (!hasPermission) {
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_latKey, position.latitude);
      await prefs.setDouble(_lonKey, position.longitude);

      // Try to get city name
      await _updateLocationName(position.latitude, position.longitude);

      return position;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }

  /// Get saved location coordinates
  Future<Map<String, double>?> getSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(_latKey);
    final lon = prefs.getDouble(_lonKey);

    if (lat != null && lon != null) {
      return {'latitude': lat, 'longitude': lon};
    }
    return null;
  }

  /// Get saved location name
  Future<String> getSavedLocationName() async {
    final prefs = await SharedPreferences.getInstance();
    final city = prefs.getString(_cityKey);
    final country = prefs.getString(_countryKey);

    if (city != null && country != null) {
      return '$city, $country';
    } else if (city != null) {
      return city;
    }
    return 'Unknown Location';
  }

  /// Update location name from coordinates
  Future<void> _updateLocationName(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final prefs = await SharedPreferences.getInstance();
        
        String city = place.locality ?? place.subAdministrativeArea ?? place.administrativeArea ?? '';
        String country = place.country ?? '';
        
        if (city.isNotEmpty) {
          await prefs.setString(_cityKey, city);
        }
        if (country.isNotEmpty) {
          await prefs.setString(_countryKey, country);
        }
      }
    } catch (e) {
      print('Error getting location name: $e');
    }
  }

  /// Get default location (Andhra Pradesh, India)
  Map<String, double> getDefaultLocation() {
    return {
      'latitude': 16.51,
      'longitude': 80.52,
    };
  }

  /// Get location for weather API (either user's location or default)
  Future<Map<String, dynamic>> getWeatherLocation() async {
    final savedLocation = await getSavedLocation();
    
    if (savedLocation != null) {
      final locationName = await getSavedLocationName();
      return {
        'latitude': savedLocation['latitude'],
        'longitude': savedLocation['longitude'],
        'name': locationName,
        'isUserLocation': true,
      };
    }

    // Return default location
    return {
      'latitude': 16.51,
      'longitude': 80.52,
      'name': 'Andhra Pradesh, India',
      'isUserLocation': false,
    };
  }

  /// Clear saved location
  Future<void> clearSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_latKey);
    await prefs.remove(_lonKey);
    await prefs.remove(_cityKey);
    await prefs.remove(_countryKey);
  }
}
