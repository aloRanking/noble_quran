import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/data/surah_model.dart';
import 'package:noble_quran/presentation/modules/home/controller/surah_controller.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

/// Controller responsible for managing Ayahs in a Surah screen
/// - Loads Ayahs from assets
/// - Handles scrolling, saving last read, and highlighting visible Ayah
class AyahController extends GetxController {
 
  final quranController = Get.find<QuranController>();

  final ScrollController scrollController = ScrollController();
  final ItemScrollController itemScrollController = ItemScrollController();
  final ItemPositionsListener itemPositionsListener =
      ItemPositionsListener.create();

  Timer? _debounceTimer;
  int? _lastVisibleAyah;

  late  Surah surah;
  late final String surahName;
  late final int surahId;

  final ayahs = <Ayah>[].obs;
  final isLoadingAyahs = false.obs;
  final isTranslated = false.obs;
  final highlightedAyah = (-1).obs;
  int? lastReadAyahNumber;

 
  @override
  void onInit() {
    super.onInit();
    _initializeController();
    itemPositionsListener.itemPositions.addListener(_onScroll);
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    itemPositionsListener.itemPositions.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }

 
  void _initializeController() async {
    final args = Get.arguments;

    if (args is Surah) {
      surah = args;
      surahName = surah.anglicised;
      await loadAyahs(surah.id);
      _scrollAfterBuild(_scrollToLastReadAyah);
    } else {
       surahId = args['surahId'];
      surahName = args['surahName'];
      await loadAyahs(surahId);

      _scrollAfterBuild(() {
        if (args['scrollToAyah'] != null) {
          scrollToAyahAfterLoad(args['scrollToAyah']);
        }
      });
    }
  }

  void _scrollAfterBuild(VoidCallback callback) {
    WidgetsBinding.instance.addPostFrameCallback((_) => callback());
  }

  
  Future<void> loadAyahs(int surahId) async {
    try {
      isLoadingAyahs.value = true;
      ayahs.clear();

      final surahData = quranController.surahs.firstWhere((s) => s.id == surahId);
     

      for (int i = 1; i <= surahData.ayahCount; i++) {
        final String response =
            await rootBundle.loadString('assets/ayahs/$surahId-$i.json');
        final data = jsonDecode(response);
        ayahs.add(Ayah.fromJson(data));
      }

surah = surahData;
     
    } catch (e) {
      debugPrint("❌ Error loading Ayahs: $e");
    } finally {
      isLoadingAyahs.value = false;
    }
  }


  void _onScroll() {
    final positions = itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    // Find topmost visible ayah index
    final minIndex = positions
        .where((p) => p.itemTrailingEdge > 0)
        .reduce((a, b) => a.itemLeadingEdge < b.itemLeadingEdge ? a : b)
        .index;

    if (_lastVisibleAyah == minIndex) return;
    _lastVisibleAyah = minIndex;

    _handleHighlight(minIndex);
    _debounceSaveLastRead(minIndex);
  }

  void _handleHighlight(int index) {
    highlightedAyah.value = index;

    // Fade out highlight after 1 second
    Future.delayed(const Duration(seconds: 1), () {
      if (highlightedAyah.value == index) {
        highlightedAyah.value = -1;
      }
    });
  }

  void _debounceSaveLastRead(int index) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 2), () {
      if (index >= 0 && index < ayahs.length) {
        final ayah = ayahs[index];
        quranController.saveLastRead(
          surah: surah,
          ayahNumber: ayah.ayahNumber,
        );
        debugPrint("💾 Saved last read: Surah ${surah.id}, Ayah ${ayah.ayahNumber}");
      }
    });
  }

 
  void _scrollToLastReadAyah() {
    final saved = quranController.getLastReadAyahForSurah(surah.id);
    if (saved == null) return;

    lastReadAyahNumber = saved['ayahNumber'];
    if (lastReadAyahNumber == null) return;

    _scrollToIndex(lastReadAyahNumber! - 1);
  }

  void scrollToAyahAfterLoad(int ayahNumber) =>
      _scrollToIndex(ayahNumber - 1);

  void _scrollToIndex(int index) {
    if (index < 0 || index >= ayahs.length) return;

    itemScrollController.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }
}