import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:noble_quran/data/bookmark_model.dart';


class BookmarkController extends GetxController {
  final box = GetStorage();

 
  final bookmarks = <String, BookmarkModel>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadBookmarks();
  }

  /// Helper: create ayah key
  String _ayahKey(int surahId, int ayahNumber) => "$surahId:$ayahNumber";

 
  void _loadBookmarks() {
    final saved = box.read('bookmarks');
    if (saved != null) {
      final Map<String, dynamic> raw = Map<String, dynamic>.from(saved);
      bookmarks.assignAll(raw.map((key, value) =>
          MapEntry(key, BookmarkModel.fromJson(Map<String, dynamic>.from(value)))));
    }
  }

  
  void _save() {
    final data =
        bookmarks.map((key, value) => MapEntry(key, value.toJson()));
    box.write('bookmarks', data);
  }

  
  void toggleBookmark(int surahId, String surahName, int ayahNumber) {
    final key = _ayahKey(surahId, ayahNumber);
    if (bookmarks.containsKey(key)) {
      bookmarks.remove(key);
    } else {
      bookmarks[key] = BookmarkModel(
        surahId: surahId,
        surahName: surahName,
        ayahNumber: ayahNumber,
      );
    }
    _save();
  }

  /// Toggle highlight (adds bookmark if needed)
  void toggleHighlight(int surahId, String surahName, int ayahNumber,
      {String color = '0xFFFFFF99'}) {
    final key = _ayahKey(surahId, ayahNumber);
    final current = bookmarks[key];

    if (current != null && current.isHighlighted) {
      // remove highlight
      bookmarks[key] = current.copyWith(
        isHighlighted: false,
        highlightColor: null,
      );
    } else {
      // add or update
      bookmarks[key] = BookmarkModel(
        surahId: surahId,
        surahName: surahName,
        ayahNumber: ayahNumber,
        isHighlighted: true,
        highlightColor: color,
      );
    }
    _save();
  }

  /// Add a tag to an ayah
  void addTag(int surahId, int ayahNumber, String surahName, String tag) {
    final key = _ayahKey(surahId, ayahNumber);
    final current = bookmarks[key];

    final newTags = [...(current?.tags ?? []), tag];
    bookmarks[key] = BookmarkModel(
      surahId: surahId,
      surahName: surahName,
      ayahNumber: ayahNumber,
      isHighlighted: current?.isHighlighted ?? false,
      highlightColor: current?.highlightColor,
      tags: newTags.toSet().toList().cast<String>(),
    );
    _save();
  }

  /// Remove a tag
  void removeTag(int surahId, int ayahNumber, String tag) {
    final key = _ayahKey(surahId, ayahNumber);
    final current = bookmarks[key];
    if (current == null) return;

    final newTags = [...current.tags]..remove(tag);
    bookmarks[key] = current.copyWith(tags: newTags);
    _save();
  }

  List<String> getTagsForAyah(int surahId, int ayahNumber) {
  final key = "$surahId:$ayahNumber";
  return bookmarks[key]?.tags ?? [];
}
  List<String> getAllTags() {
  final allTags = bookmarks.values
      .expand((b) => b.tags)
      .toSet()
      .toList();
  allTags.sort((a, b) => a.compareTo(b));
  return allTags;
}



void deleteTag(int surahId, int ayahNumber, String tag) {
  removeTag(surahId, ayahNumber, tag);
  _save();
}


  List<BookmarkModel> filterBookmarks({
    String? query,
    bool highlightedOnly = false,
    String? tag,
  }) {
    return bookmarks.values.where((b) {
      final matchesQuery = query == null ||
          b.surahName.toLowerCase().contains(query.toLowerCase());
      final matchesHighlight =
          !highlightedOnly || (b.isHighlighted == true);
      final matchesTag = tag == null || b.tags.contains(tag);
      return matchesQuery && matchesHighlight && matchesTag;
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
}