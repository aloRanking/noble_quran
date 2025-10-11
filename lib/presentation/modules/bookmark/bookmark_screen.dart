import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:noble_quran/core/global_controllers/theme_controller.dart';
import 'package:noble_quran/data/bookmark_model.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_screen.dart';
import '../../../core/global_controllers/bookmark_controller.dart';


class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  final BookmarkController bookmarkController = Get.find<BookmarkController>();

  String searchQuery = '';
  bool highlightedOnly = false;
  String? selectedTag;

  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                searchQuery = '';
                highlightedOnly = false;
                selectedTag = null;
                _searchController.clear();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search Field
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              style: TextStyle(fontSize: 11),
              decoration: InputDecoration(
                
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search Surah...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (val) => setState(() => searchQuery = val),
            ),
          ),

         
          Obx(() {
            final allTags = bookmarkController.bookmarks.values
                .expand((b) => b.tags)
                .toSet()
                .toList();

            if (allTags.isEmpty) return const SizedBox();

            return SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  ChoiceChip(
                    selectedColor: ThemeController.instance.theme.value.primaryColor,
                    label: const Text('All', style: TextStyle(fontSize: 12),),
                    selected: selectedTag == null,
                    onSelected: (_) => setState(() => selectedTag = null),
                  ),
                  ...allTags.map((tag) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ChoiceChip(
                        selectedColor: ThemeController.instance.theme.value.primaryColor,
                        label: Text(tag,style: TextStyle(fontSize: 12)),
                        selected: selectedTag == tag,
                        onSelected: (_) =>
                            setState(() => selectedTag = tag == selectedTag ? null : tag),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),

          
          SwitchListTile(
            title: const Text("Show highlighted only",style: TextStyle(fontSize: 12),),
            value: highlightedOnly,
            onChanged: (val) => setState(() => highlightedOnly = val),
          ),

          const SizedBox(height: 8),

          // 📜 Bookmarks List
          Expanded(
            child: Obx(() {
              final filtered = bookmarkController.filterBookmarks(
                query: searchQuery,
                highlightedOnly: highlightedOnly,
                tag: selectedTag,
              );

              if (filtered.isEmpty) {
                return const Center(
                  child: Text('No bookmarks found'),
                );
              }

              return Scrollbar(
                thumbVisibility: true,
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final b = filtered[index];
                    return _buildBookmarkTile(b);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarkTile(BookmarkModel b) {
    return Card(
      //shape: Border.all(color: ThemeController.instance.theme.value.primaryColor,),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      child: ListTile(
        onTap: () async{
          
          await Get.to(() => AyahScreen(), arguments: {
                  'surahId': b.surahId,
                  'surahName': b.surahName,
                  'scrollToAyah': b.ayahNumber, 
                });
        },
        leading: b.isHighlighted
            ? CircleAvatar(
                backgroundColor: Color(int.parse(b.highlightColor!)),
                radius: 8,
              )
            : const Icon(Icons.bookmark_border, size: 18),
        title: Text(
          '${b.surahName} — Ayah ${b.ayahNumber}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEE, d MMM y – hh:mm a').format(b.timestamp),
              style: const TextStyle(fontSize: 10),
            ),
            if (b.tags.isNotEmpty)
              Wrap(
                spacing: 4,
                runSpacing: -4,
                children: b.tags
                    .map((tag) => Chip(
                      side: BorderSide(color: ThemeController.instance.theme.value.primaryColor,),
                          label: Text(tag, style: const TextStyle(fontSize: 10)),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'remove') {
              final key = "${b.surahId}:${b.ayahNumber}";
              bookmarkController.bookmarks.remove(key);
            } else if (value == 'highlight') {
              bookmarkController.toggleHighlight(
                b.surahId,
                b.surahName,
                b.ayahNumber,
                color: '0xFFFFFF99',
              );
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'remove', child: Text('Remove')),
            const PopupMenuItem(value: 'highlight', child: Text('Toggle Highlight')),
          ],
        ),
      ),
    );
  }
}