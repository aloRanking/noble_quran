import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/core/theme/app_theme.dart';


class ThemeController extends GetxController {
  var theme = AppThemes.levels[0].obs;

  @override
  void onInit() {
    super.onInit();
    updateThemeFromTime();
    Future.doWhile(() async {
      await Future.delayed(const Duration(minutes: 1));
      updateThemeFromTime();
      return true;
    });
  }

  void updateThemeFromTime() {
    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute;
    final totalMinutes = hour * 60 + minute;

    int index;

    if (totalMinutes >= 360 && totalMinutes < 1020) {
      // 6:00 AM – 5:59 PM
      index = 0;
    } else if (totalMinutes >= 1020 && totalMinutes < 1440) {
      // 5:00 PM – 11:59 PM → levels 1–6
      final eveningMinutes = totalMinutes - 1020; // 0–419
      index = 1 + ((eveningMinutes / 420) * 5).round(); // 1–6
    } else {
      // 12:00 AM – 5:59 AM → levels 7–11
      final nightMinutes = totalMinutes < 360 ? totalMinutes : 0; // 0–359
      index = 7 + ((nightMinutes / 360) * 4).round(); // 7–11
    }

    theme.value = AppThemes.levels[index];
    debugPrint("⏰ Time: $hour:$minute → Theme Level: $index");
  }
}