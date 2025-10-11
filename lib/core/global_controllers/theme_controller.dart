import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/core/theme/app_theme.dart';

class ThemeController extends GetxController {
  var theme = AppThemes.levels[0].obs;

  var isAutoTheme = true.obs;
  final sliderValue = 0.0.obs;
  Timer? _timer;

  static ThemeController get instance => Get.find();
  @override
  void onInit() {
    super.onInit();
    _initAutoTheme();

    // Reactively toggle auto theme
    ever(isAutoTheme, (bool enabled) {
      if (enabled) {
        _initAutoTheme();
      } else {
        _cancelTimer();
      }
    });
  }

  @override
  void onClose() {
    _cancelTimer();
    super.onClose();
  }

  void _initAutoTheme() {
    updateThemeFromTime();
    _timer = Timer.periodic(Duration(seconds: 30), (t) {
      updateThemeFromTime();
    });

    //}
  }
  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void toggleAuto(bool status) {
    isAutoTheme.value = status;
  }

  /// Manually set theme level
  void setManualLevel(int index) {
    if (index >= 0 && index < AppThemes.levels.length) {
      theme.value = AppThemes.levels[index];
      sliderValue.value = index.toDouble();
      debugPrint('Theme Level $index');
      debugPrint(' Theme: ${theme.value}');
    
    }
  }

void updateThemeFromTime() {
  final now = DateTime.now();
  final hour = now.hour;
  final minute = now.minute;
  final totalMinutes = hour * 60 + minute; // minutes since midnight

  int index;

  if (totalMinutes >= 360 && totalMinutes < 900) {
    // 6:00 AM – 2:59 PM
    index = 0;
  } else if (totalMinutes >= 900 && totalMinutes < 1110) {
    // 3:00 PM – 6:29 PM (210 minutes range)
    final afternoonMinutes = totalMinutes - 900; // 0–209
    index = 1 + ((afternoonMinutes / 210) * 7).round(); // levels 1–8
  } else {
    // 6:30 PM – 5:59 AM (evening to dawn)
    // handle overnight wrap: 1110–1439 + 0–359 = 690 minutes total
    final nightMinutes =
        totalMinutes >= 1110 ? totalMinutes - 1110 : totalMinutes + 330; // 0–689
    index = 9 + ((nightMinutes / 690) * 2).round(); // levels 9–11
  }

  theme.value = AppThemes.levels[index];
  sliderValue.value = index.toDouble();
  debugPrint("⏰ Time: $hour:$minute → Theme Level: $index");
}
//   void updateThemeFromTime() {
//     final now = DateTime.now();
//     final hour = now.hour;
//     final minute = now.minute;
//     final totalMinutes = hour * 60 + minute;

//     int index;

//     if (totalMinutes >= 360 && totalMinutes < 1020) {
//       // 6:00 AM – 5:59 PM
//       index = 0;
//     } else if (totalMinutes >= 1020 && totalMinutes < 1440) {
//       // 5:00 PM – 11:59 PM → levels 1–6
//       final eveningMinutes = totalMinutes - 1020; // 0–419
//       index = 1 + ((eveningMinutes / 420) * 5).round(); // 1–6
//     } else {
//       // 12:00 AM – 5:59 AM → levels 7–11
//       final nightMinutes = totalMinutes < 360 ? totalMinutes : 0; // 0–359
//       index = 7 + ((nightMinutes / 360) * 4).round(); // 7–11
//     }

//     theme.value = AppThemes.levels[index];
//     sliderValue.value = index.toDouble();
//     debugPrint("⏰ Time: $hour:$minute → Theme Level: $index");
//   }
// }


}