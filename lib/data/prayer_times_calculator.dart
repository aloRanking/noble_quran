import 'dart:math';

import 'dart:math';

class PrayerTimesCalculator {
  final double latitude;
  final double longitude;
  final double timezoneOffset; // hours, e.g. 1.0

  final double fajrAngle;
  final double ishaAngle;
  final int asrShadowFactor; // 1 = Shafi, 2 = Hanafi

  PrayerTimesCalculator({
    required this.latitude,
    required this.longitude,
    required this.timezoneOffset,
    this.fajrAngle = 18.0,
    this.ishaAngle = 17.0,
    this.asrShadowFactor = 1,
  });

  /// Returns prayer times for the given date (local date)
  Map<String, DateTime> getPrayerTimes(DateTime date) {
    final jd = _julianDay(date.year, date.month, date.day);
    final sun = _sunPosition(jd);

    // Solar noon (in fractional hours)
    final noon =
        12.0 + timezoneOffset - (longitude / 15.0) - (sun.equation / 15.0);

    // Sunrise / Sunset (sun altitude = -0.833°)
    final haSun = _hourAngle(latitude, sun.declination, -0.833);
    final sunrise = noon - _toDegrees(haSun) / 15.0;
    final sunset = noon + _toDegrees(haSun) / 15.0;

    // Fajr / Isha (angles configurable)
    final haFajr = _hourAngle(latitude, sun.declination, -fajrAngle);
    final fajr = noon - _toDegrees(haFajr) / 15.0;

    final haIsha = _hourAngle(latitude, sun.declination, -ishaAngle);
    final isha = noon + _toDegrees(haIsha) / 15.0;

    // Asr:
    // angleAsr = atan(1 / (asrShadowFactor + tan(|phi - decl|)))
    final latRad = _toRadians(latitude);
    final angleAsrRad = atan(1.0 /
        (asrShadowFactor + tan((latRad - sun.declination).abs())));
    final angleAsrDeg = _toDegrees(angleAsrRad);
    final haAsr = _hourAngle(latitude, sun.declination, angleAsrDeg);
    final asr = noon + _toDegrees(haAsr) / 15.0;

    return {
      'Fajr': _time(date, fajr),
      //'Sunrise': _time(date, sunrise),
      'Dhuhr': _time(date, noon),
      'Asr': _time(date, asr),
      'Maghrib': _time(date, sunset),
      'Isha': _time(date, isha),
    };
  }

  // ----------------- Helpers -----------------

  double _julianDay(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        b -
        1524.5;
  }

  SunPosition _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _toRadians((357.529 + 0.98560028 * d) % 360);
    final q = (280.459 + 0.98564736 * d) % 360;
    final L = _toRadians((q + 1.915 * sin(g) + 0.020 * sin(2 * g)) % 360);

    final e = _toRadians(23.439 - 0.00000036 * d);
    final decl = asin(sin(e) * sin(L));

    double RA = atan2(cos(e) * sin(L), cos(L)) / pi * 180.0;
    RA = (RA + 360.0) % 360.0;

    double eqt = q - RA;
    if (eqt > 180) eqt -= 360;
    if (eqt < -180) eqt += 360;

    return SunPosition(decl, eqt); // decl in radians, eqt in degrees
  }

  /// CORRECTED hour angle function:
  /// Uses sin(angle) (angle = sun altitude in degrees)
  double _hourAngle(double latDeg, double declRad, double angleDeg) {
    final sinAlt = sin(_toRadians(angleDeg));
    final sinLat = sin(_toRadians(latDeg));
    final cosLat = cos(_toRadians(latDeg));
    final cosDecl = cos(declRad);

    // formula: cos(H) = (sin(h) - sin(phi)*sin(delta)) / (cos(phi)*cos(delta))
    double h = (sinAlt - sinLat * sin(declRad)) / (cosLat * cosDecl);

    // numeric safety
    h = h.clamp(-1.0, 1.0);
    return acos(h); // radians
  }

  /// convert fractional hours (e.g. 5.416) to DateTime relative to [date].
  DateTime _time(DateTime date, double fractionalHours) {
    final base = DateTime(date.year, date.month, date.day);
    final hours = fractionalHours.truncate();
    final minutes = ((fractionalHours - hours) * 60).round();
    return base.add(Duration(hours: hours, minutes: minutes));
  }

  double _toRadians(double d) => d * pi / 180.0;
  double _toDegrees(double r) => r * 180.0 / pi;
}

class SunPosition {
  final double declination; // radians
  final double equation; // degrees
  SunPosition(this.declination, this.equation);
}
  