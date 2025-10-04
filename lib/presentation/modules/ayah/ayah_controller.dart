import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/data/surah_model.dart';
import 'package:noble_quran/presentation/modules/home/controller/surah_controller.dart';

class AyahController extends GetxController {

  final ScrollController scrollController = ScrollController();
  int _lastVisibleAyah = 0;
  late final Surah surah;
  late final String surahName;

  
  var ayahs = <Ayah>[].obs;
  var isLoadingAyahs = false.obs;
  var isTranslated = false.obs;
  int? lastReadAyahNumber;
  final quranController = Get.find<SurahController>();



  void _onScroll() {
    // Find the current visible ayah index (rough approximation)
    final currentAyahIndex = (scrollController.offset / 200).floor();
    if (currentAyahIndex != _lastVisibleAyah) {
      _lastVisibleAyah = currentAyahIndex;

      // Ensure index within range
      if (_lastVisibleAyah >= 0 && _lastVisibleAyah < ayahs.length) {
        final ayah = ayahs[_lastVisibleAyah];
        quranController.saveLastRead(
          surah: surah,
          ayahNumber: ayah.ayah,
        );
      }
    }
  }

  @override
  void onInit() {
   var args = Get.arguments;
   if (args != null) {
     surah = args;
     
      loadAyahs(surah.id);
     }
    scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLastReadAyah();
    });
    super.onInit();
  }
 void _scrollToLastReadAyah() {

  final saved = quranController.getLastReadAyahForSurah(surah.id);
    if (saved != null) {
      lastReadAyahNumber = saved['ayahNumber'];
    }

    if (lastReadAyahNumber == null) return;

    // assuming your list shows ayahs by index (0-based)
    final targetIndex = lastReadAyahNumber! - 1;

    // delay slightly to ensure list has built
    Future.delayed(const Duration(milliseconds: 300), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          targetIndex * 200.0, // approx. height of each ayah tile
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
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


@override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }

}