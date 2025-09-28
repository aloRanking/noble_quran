import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/data/surah_model.dart';


class SurahController extends GetxController {
  var surahs = <Surah>[].obs;
  var isLoading = true.obs;

  var ayahs = <Ayah>[].obs;
  var isLoadingAyahs = false.obs;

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

  

}