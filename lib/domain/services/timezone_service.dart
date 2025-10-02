import 'package:flutter/widgets.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class TimezoneService {
  static Future<double> getCurrentTimezoneOffset() async {
    
    tzdata.initializeTimeZones();

    // Get device timezone (e.g. "Africa/Lagos")
    final TimezoneInfo currentTimeZone = await FlutterTimezone.getLocalTimezone();
    debugPrint("Current Timezone: ${currentTimeZone.identifier}");

    final location = tz.getLocation(currentTimeZone.identifier);


    // Get current offset in hours
    final now = tz.TZDateTime.now(location);
    final offsetMinutes = now.timeZoneOffset.inMinutes;
    return offsetMinutes / 60.0; // convert to hours
  }
}