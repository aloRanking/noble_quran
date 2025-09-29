import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/data/surah_model.dart';


class SurahController extends GetxController {
  var surahs = <Surah>[].obs;
  var isLoading = true.obs;

  var ayahs = <Ayah>[].obs;
  var isLoadingAyahs = false.obs;
  var last5readSurahs = <Surah>[].obs;
  
  final box = GetStorage();

  static  SurahController  get instance => Get.find();

  @override
  void onInit() {
    super.onInit();
    loadSurahs();
  }

  Future<void> loadSurahs() async {
    try {
      isLoading.value = true;
      final String response = await rootBundle.loadString('assets/surahs.json');
      final data = jsonDecode(response);
      surahs.value = (data['surahs'] as List)
          .map((s) => Surah.fromJson(s))
          .toList();
    } catch (e) {
      debugPrint("Error loading Surahs: $e");
    } finally {
      isLoading.value = false;
    }
  }

   void addToLastRead(Surah surah) {
     if (last5readSurahs.contains(surah)) {
      last5readSurahs.remove(surah);
    }
    last5readSurahs.insert(0, surah);
    if (last5readSurahs.length > 5) {
      last5readSurahs.removeLast();
    }
    box.write(
        'last5read',
        last5readSurahs
            .map((s) => s.toJson())
            .toList());
  }

}