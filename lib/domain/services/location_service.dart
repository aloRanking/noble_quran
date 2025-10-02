import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import 'package:noble_quran/domain/services/timezone_service.dart';

class LocationAndTimezone {
  final double latitude;
  final double longitude;
  final double timezoneOffset;

  LocationAndTimezone(this.latitude, this.longitude, this.timezoneOffset);
}

class LocationService {
  static Future<LocationAndTimezone?> getUserLocation(BuildContext context) async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showDialog(context, "Location Disabled",
          "Please enable location services in settings.");
      return null;
    }

    // Permission check
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showDialog(context, "Permission Denied",
            "We need location permission to calculate prayer times.");
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showDialog(context, "Permission Denied Forever",
          "Location permissions are permanently denied. Please enable them in settings.");
      return null;
    }

    // Get location
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
       ),
     
    );

    // Get timezone offset
    final offset = await TimezoneService.getCurrentTimezoneOffset();

    return LocationAndTimezone(pos.latitude, pos.longitude, offset);
  }

  static void _showDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(ctx),
          )
        ],
      ),
    );
  }
}