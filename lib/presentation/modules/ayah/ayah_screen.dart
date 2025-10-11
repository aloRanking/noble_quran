import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:noble_quran/core/global_controllers/bookmark_controller.dart';
import 'package:noble_quran/core/global_controllers/theme_controller.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/data/surah_model.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_controller.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'dart:math' as math;

class AyahScreen extends StatefulWidget {
  const AyahScreen({super.key});

  @override
  State<AyahScreen> createState() => _AyahScreenState();
}

class _AyahScreenState extends State<AyahScreen> {
  final AyahController ayahController = Get.put(AyahController());
  final BookmarkController bookmarkController = Get.find();

  

  int? _currentIndex;
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Surah ${ayahController.surahName}"),
        actions: [
          Obx(() => IconButton(
                onPressed: () {
                  ayahController.isTranslated.value =
                      !ayahController.isTranslated.value;
                },
                icon: Icon(ayahController.isTranslated.value
                    ? Icons.translate
                    : Icons.translate_outlined),
              )),
        ],
      ),
      body: Obx(() {
        if (ayahController.isLoadingAyahs.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final ayahs = ayahController.ayahs;
        final height = MediaQuery.of(context).size.height;

        return Stack(
          children: [
            // Main Ayah List
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: ScrollablePositionedList.builder(
                          itemScrollController:ayahController.itemScrollController,
                          itemPositionsListener: ayahController.itemPositionsListener,
                          itemCount: ayahs.length,
                          itemBuilder: (context, index) {
                            final ayah = ayahs[index];
                            return Obx(() {
      final isHighlighted = ayahController.highlightedAyah.value == index;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: isHighlighted
            ? Theme.of(context).colorScheme.primary.withValues(alpha: .15)
            : Colors.transparent,
        child: Column(
          children: [
            AyahTile(ayah: ayah, surah: ayahController.surah),
            const Divider(height: 1),
          ],
        ),
      );
    });
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Fast Scroll Bar
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onVerticalDragStart: (_) =>
                        setState(() => _isDragging = true),
                    onVerticalDragUpdate: (details) {
                      final box = context.findRenderObject() as RenderBox?;
                      if (box == null) return;

                      final localOffset =
                          box.globalToLocal(details.globalPosition);
                      final relativeY = localOffset.dy / height;

                      final total = ayahs.length;
                      final targetIndex =
                          (relativeY * total).clamp(0, total - 1).toInt();

                      _scrollTo(targetIndex);
                      setState(() => _currentIndex = targetIndex);
                      HapticFeedback.selectionClick();
                    },
                    onVerticalDragEnd: (_) =>
                        setState(() => _isDragging = false),

                    // Index bar UI
                    child: Container(
                      width: 10,
                      height: MediaQuery.of(context).size.height - 30,
                      color: Colors.transparent,
                      margin: const EdgeInsets.only(right: 4, left: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _buildDots(context, ayahs.length),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Floating indicator bubble
            if (_isDragging && _currentIndex != null)
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Ayah ${_currentIndex! + 1}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  void _scrollTo(int index) {
    ayahController. itemScrollController.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 40),
      curve: Curves.easeOut,
    );
  }

  List<Widget> _buildIndexNumbers(BuildContext context, int total) {
    // Create step markers based on ayah count
    final step = math.max(1, total ~/ 20); // roughly 20 markers
    final List<int> indexes = [for (int i = 0; i < total; i += step) i];
    if (indexes.last != total - 1) indexes.add(total - 1);

    return indexes.map((i) {
      final isActive = _currentIndex != null &&
          (_currentIndex! >= i && _currentIndex! < i + step);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Text(
          "${i + 1}",
          style: TextStyle(
            fontSize: isActive ? 10 : 8,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : Colors.grey[600],
          ),
        ),
      );
    }).toList();
  }

  List<Widget> _buildDots(BuildContext context, int total) {
    final step = math.max(1, total ~/ 25); // around 25 dots vertically
    final List<int> indexes = [for (int i = 0; i < total; i += step) i];
    if (indexes.last != total - 1) indexes.add(total - 1);

    return indexes.map((i) {
      final isActive = _currentIndex != null &&
          (_currentIndex! >= i && _currentIndex! < i + step);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: isActive ? 10 : 6,
          height: isActive ? 10 : 6,
          decoration: BoxDecoration(
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade400,
            shape: BoxShape.circle,
          ),
        ),
      );
    }).toList();
  }
}

class AyahTile extends StatelessWidget {
  AyahTile({
    super.key,
    required this.ayah,
    required this.surah,
  });

  final Ayah ayah;
  final Surah surah;

  final AyahController ayahController = Get.find();
  final BookmarkController bookmarkController = Get.find();

  @override
  Widget build(BuildContext context) {
    var primaryColor = ThemeController.instance.theme.value.primaryColor;
    return Obx(() {
      final tags = bookmarkController.getTagsForAyah(surah.id, ayah.ayahNumber);
      final hasTags = tags.isNotEmpty;
      final key = "${ayahController.surah.id}:${ayah.ayahNumber}";
      final bookmark = bookmarkController.bookmarks[key];

      final isBookmarked = (bookmark != null);
      final isHighlighted = (bookmark?.isHighlighted ?? false);
      final color = bookmark?.highlightColor;
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: ThemeController.instance.theme.value.primaryColor
                        .withValues(alpha: 0.8)),
                alignment: Alignment.center,
                child: Text("${ayah.surah}:${ayah.ayahNumber}",
                    style: TextStyle(
                      fontSize: 9,
                    )),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                  child: SelectableText(ayah.fullArabic,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 16,
                        color: isHighlighted ? Color(int.parse(color!)) : null,
                      ))),
            ],
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                  child: SelectableText(ayah.fullTransliteration,
                      style: TextStyle(
                          fontSize: 12, fontStyle: FontStyle.italic))),
            ],
          ),
          SizedBox(height: 8),
          Obx(() {
            debugPrint('observable 2');
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              child: ayahController.isTranslated.value
                  ? Row(
                      key: ValueKey(true),
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SelectableText(
                            ayah.fullTranslation,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(key: ValueKey(false)),
            );
          }),
          Row(
            spacing: 8,
            children: [
              Icon(Icons.share_outlined),
              InkWell(
                  onTap: () {
                    bookmarkController.toggleBookmark(
                      surah.id,
                      surah.anglicised,
                      ayah.ayahNumber,
                    );
                    //isBookmarked.value = (bookmark != null);
                  },
                  child: isBookmarked
                      ? Icon(
                          Icons.bookmark,
                          color:
                              ThemeController.instance.theme.value.primaryColor,
                        )
                      : Icon(Icons.bookmark_outline)),

              InkWell(
                onTap: () {
                  bookmarkController.toggleHighlight(
                    surah.id,
                    surah.anglicised,
                    ayah.ayahNumber,
                    color: '0xFFFFFF99',
                  );
                },
                child: isHighlighted
                    ? Icon(
                        Icons.edit,
                        color: primaryColor,
                      )
                    : Icon(Icons.edit),
              ),

              IconButton(
                  icon: Icon(
                    hasTags ? Icons.label : Icons.label_outline,
                    color: hasTags ? Colors.teal : Colors.grey,
                    size: 20,
                  ),
                  onPressed: () {
                    _showTagBottomSheet(context);
                  })

              // ...tags.map((t) => Chip(
              //       label: Text(t, style: const TextStyle(fontSize: 10)),
              //       backgroundColor: Colors.teal.withOpacity(0.15),
              //       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              //       visualDensity: VisualDensity.compact,
              //     )),
            ],
          )
        ]),
      );
    });
  }

  void _showTagBottomSheet(BuildContext context) {
    final TextEditingController tagController = TextEditingController();
    int surahId = surah.id;
    int ayahNumber = ayah.ayahNumber;
    String surahName = surah.anglicised;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ThemeController.instance.theme.value.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                "Manage Tags",
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // 🔹 Current tags for this Ayah
              Obx(() {
                final tags =
                    bookmarkController.getTagsForAyah(surahId, ayahNumber);
                if (tags.isEmpty) {
                  return const Text(
                    "No tags yet. Add one below.",
                    style: TextStyle(fontSize: 12),
                  );
                }
                return Wrap(
                  spacing: 6,
                  runSpacing: 5,
                  children: tags
                      .map((tag) => Chip(
                            label: Text(tag),
                            deleteIcon: const Icon(Icons.close, size: 14),
                            onDeleted: () {
                              bookmarkController.deleteTag(
                                  surahId, ayahNumber, tag);
                            },
                          ))
                      .toList(),
                );
              }),

              const SizedBox(height: 20),

              // 🔹 Existing Global Tags
              Obx(() {
                final allTags = bookmarkController.getAllTags();
                if (allTags.isEmpty) return const SizedBox();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Choose from existing tags:",
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: allTags
                          .map((tag) => ActionChip(
                                label: Text(tag),
                                onPressed: () {
                                  bookmarkController.addTag(
                                      surahId, ayahNumber, surahName, tag);
                                },
                              ))
                          .toList(),
                    ),
                  ],
                );
              }),

              const SizedBox(height: 20),

              // 🔹 Add new tag input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: tagController,
                      decoration: InputDecoration(
                        hintText: 'Enter new tag',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      final tag = tagController.text.trim();
                      if (tag.isNotEmpty) {
                        bookmarkController.addTag(
                            surahId, ayahNumber, surahName, tag);
                        tagController.clear();
                      }
                    },
                    child: const Text("Add"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}
