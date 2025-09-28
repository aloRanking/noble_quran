import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/core/global_controllers/theme_controller.dart';
import 'package:noble_quran/core/theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
   SettingsScreen({super.key});

  final ThemeController _themeController = Get.find();
 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Setttings'),

      ),
      body: Obx(() => SafeArea(child:  Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          
                children: [
                  Row(
                    children: [
                      const Text('Auto Theme'),
                      Switch(
                        value: _themeController.isAutoTheme.value,
                        onChanged: _themeController.toggleAuto,
                      ),
                    ],
                  ),
                  Slider(
                    value: _themeController.sliderValue.value,
                    min: 0,
                    max: AppThemes.levels.length-1.0,
                    divisions: AppThemes.levels.length - 1,
                    
              onChanged: _themeController.isAutoTheme.value
                  ? null
                  : (v) {
                    _themeController.sliderValue.value = v;
                      _themeController.setManualLevel(v.round());
                    },
            ),
          ],
        ),
      ),),
    ));
  }
}