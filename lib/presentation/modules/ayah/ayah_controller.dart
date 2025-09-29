import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/presentation/modules/home/controller/surah_controller.dart';

class AyahController extends GetxController {

  late int surahId;
  late String surahName;
  var ayahs = <Ayah>[].obs;
  var isLoadingAyahs = false.obs;
  var isTranslated = false.obs;

  @override
  void onInit() {
   var args = Get.arguments;
   if (args != null && args is Map<String, dynamic>) {
     surahId = args['surahId'];
     surahName = args['surahName'];
      loadAyahs(surahId);
     }
    super.onInit();
  }


  Future<void> loadAyahs(int surahId) async {
    try {
      isLoadingAyahs.value = true;
      ayahs.clear();

      // Example: loop through ayahCount to load each file
      final surah = SurahController.instance.surahs.firstWhere((s) => s.id == surahId);
      for (int i = 1; i <= surah.ayahCount; i++) {
        final String response =
            await rootBundle.loadString('assets/ayahs/$surahId-$i.json');
        final data = jsonDecode(response);
        ayahs.add(Ayah.fromJson(data));
      }
    } catch (e) {
      debugPrint("Error loading Ayahs: $e");
    } finally {
      isLoadingAyahs.value = false;
    }
  }


}