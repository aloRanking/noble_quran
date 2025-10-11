import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:noble_quran/core/utils/enums.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/data/juz_mapping.dart';
import 'package:noble_quran/data/surah_model.dart';


class QuranController extends GetxController {
  final box = GetStorage();
  var surahs = <Surah>[].obs;
  var isLoading = true.obs;
  var selectedTab = HomePageTab.surahs.obs;
  var ayahs = <Ayah>[].obs;
  var isLoadingAyahs = false.obs;
  var last5readSurahs = <Surah>[].obs;
  final lastReadAyah = <String, dynamic>{}.obs;
  final lastReadAyahs = <int, Map<String, dynamic>>{}.obs;
  final juzSurahs = <int, List<Surah>>{}.obs;
  final bookmarks = <String, dynamic>{}.obs;
  final highlights = <String, String>{}.obs; // key = "surahId:ayahId", value = color hex
  final tags = <String, List<String>>{}.obs; // key = "surahId:ayahId"


  static  QuranController  get instance => Get.find();

  @override
  void onInit() {
    super.onInit();
    init();
  }

 Future<void> init() async{
    _loadLastReads();
    await loadSurahs();
    loadJuzData(surahs);
  }

  Future<void> loadSurahs() async {
    try {
      isLoading.value = true;
      final String response = await rootBundle.loadString('assets/surahs.json');
      final data = jsonDecode(response);
      surahs.value = (data['surahs'] as List)
          .map((json) {
            final surahId = json['id'] as int;
    return Surah(
      id: surahId,
      english: json['english'],
      anglicised: json['anglicised'],
      arabic: json['arabic'],
      ayahCount: json['ayahCount'],
      juzNumber: surahToJuz[surahId] ?? 1, 
    );
          })
          .toList();
    } catch (e) {
      debugPrint("Error loading Surahs: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Map<int, List<Surah>> groupSurahsByJuz(List<Surah> allSurahs) {
  final Map<int, List<Surah>> grouped = {};
  for (final surah in allSurahs) {
    grouped.putIfAbsent(surah.juzNumber, () => []).add(surah);
  }
  return grouped;
}

void loadJuzData(List<Surah> allSurahs) {
  juzSurahs.value = groupSurahsByJuz(allSurahs);

  debugPrint('juz surahs: ${juzSurahs}');
}

   void saveLastRead({
    required Surah surah,
    required int ayahNumber,
  }) {
    
    final data = {
      'surahId': surah.id,
      'surahName': surah.anglicised,
      'ayahNumber': ayahNumber,
      'timestamp': DateTime.now().toIso8601String(),
    };

    lastReadAyahs[surah.id] = data;
    
   final plainMap = lastReadAyahs.map((key, value) => MapEntry(key.toString(), value));
  box.write('lastReadAyahs', plainMap);
    
    lastReadAyah.value = data;
    box.write('lastReadAyah', data);

    last5readSurahs.removeWhere((s) => s.id == surah.id);

    final updatedSurah = surah.copyWith(lastAyahRead: ayahNumber);
    last5readSurahs.insert(0, updatedSurah);

    if (last5readSurahs.length > 5) {
      last5readSurahs.removeLast();
    }

    box.write('last5read', last5readSurahs.map((s) => s.toJson()).toList());
  }

  
  void _loadLastReads() {
    // Load last 5 read surahs
    final savedSurahs = box.read('last5read');
    if (savedSurahs != null) {
      last5readSurahs.value =
          (savedSurahs as List).map((json) {
            final surahId = json['id'] as int;
    return Surah(
      id: surahId,
      english: json['english'],
      anglicised: json['anglicised'],
      arabic: json['arabic'],
      ayahCount: json['ayahCount'],
      juzNumber: surahToJuz[surahId] ?? 1, 
    );
          }).toList();
    }

    // Load per-surah last ayahs
    final savedAyahs = box.read('lastReadAyahs');
    if (savedAyahs != null) {
      lastReadAyahs.value = Map<int, Map<String, dynamic>>.from(
        (savedAyahs as Map).map((key, value) => MapEntry(int.parse(key), Map<String, dynamic>.from(value))),
      );
    }

    // Load most recent ayah
    final savedAyah = box.read('lastReadAyah');
    if (savedAyah != null) {
      lastReadAyah.value = Map<String, dynamic>.from(savedAyah);
    }
  }

  // Get the last read ayah for a specific surah
  Map<String, dynamic>? getLastReadAyahForSurah(int surahId) {
    return lastReadAyahs[surahId];
  }


  void addTag(int surahId, int ayahNumber, String tag) {
  final key = "$surahId:$ayahNumber";
  final list = tags[key] ?? [];
  if (!list.contains(tag)) list.add(tag);
  tags[key] = list;
  box.write('tags', tags);
}

void toggleHighlight(int surahId, int ayahNumber, String color) {
  final key = "$surahId:$ayahNumber";
  if (highlights.containsKey(key)) {
    highlights.remove(key);
  } else {
    highlights[key] = color;
  }
  box.write('highlights', highlights);
}

void toggleBookmark(int surahId, int ayahNumber) {
  final key = "$surahId:$ayahNumber";
  if (bookmarks.containsKey(key)) {
    bookmarks.remove(key);
  } else {
    bookmarks[key] = {
      'surahId': surahId,
      'ayahNumber': ayahNumber,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
  box.write('bookmarks', bookmarks);
}
 


}