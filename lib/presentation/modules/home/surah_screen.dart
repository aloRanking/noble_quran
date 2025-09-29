import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/core/global_controllers/theme_controller.dart';
import 'package:noble_quran/data/surah_model.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_screen.dart';
import 'package:noble_quran/presentation/modules/home/widgets/drawer.dart';

import 'controller/surah_controller.dart';

class SurahScreen extends StatelessWidget {
  final SurahController quranController = Get.put(SurahController());
  final ThemeController themeController = Get.find();
  var currentIndex = 0.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Surahs"),
        actions: [
          IconButton(
              onPressed: () {
                showSearch(context: context, delegate: SurahSearchDelegate());
              },
              icon: Icon(Icons.search))
        ],
      ),
      drawer: AppDrawer(),
      body: Obx(() {
        if (quranController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            if (quranController.last5readSurahs.isNotEmpty) ...[
              SizedBox(
                height: 8,
              ),
              Row(
                children: [
                  SizedBox(
                    width: 16,
                  ),
                  Text(
                    'Last ${quranController.last5readSurahs.length} reads',
                    style: TextStyle(fontSize: 10),
                  ),
                ],
              ),
              SizedBox(
                height: 110,
                child: PageView.builder(
                    scrollDirection: Axis.horizontal,
                    onPageChanged: (val) {
                      currentIndex.value = val;
                    },
                    itemCount: quranController.last5readSurahs.length,
                    itemBuilder: (context, index) {
                      var surah = quranController.last5readSurahs[index];

                      return GestureDetector(
                        onTap:() async{
                          Get.to(() => AyahScreen(), arguments: {
                        'surahId': surah.id,
                        'surahName': surah.anglicised,
                      });

                      quranController.addToLastRead(surah);
                      
                        },
                        child: Container(
                          width: Get.width - 20,
                          margin:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          padding:
                              EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: themeController.theme.value.primaryColor,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                surah.anglicised,
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700),
                              ),
                              SizedBox(
                                height: 4,
                              ),
                              Text(
                                'Ayah No 1',
                                style: TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ...List.generate(quranController.last5readSurahs.length,
                    (index) {
                  return Container(
                    height: 8,
                    width: 8,
                    margin: EdgeInsets.only(right: 5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: currentIndex.value == index
                          ? themeController.theme.value.primaryColor
                          : Colors.grey,
                    ),
                  );
                }),
              ])
            ],
            Expanded(
              child: ListView.separated(
                itemCount: quranController.surahs.length,
                itemBuilder: (context, index) {
                  final surah = quranController.surahs[index];
                  return InkWell(
                    onTap: () {
                      Get.to(() => AyahScreen(), arguments: {
                        'surahId': surah.id,
                        'surahName': surah.anglicised,
                      });
                      quranController.addToLastRead(surah);
                    },
                    child: Container(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            height: 25,
                            width: 25,
                            padding: EdgeInsets.all(2),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: themeController.theme.value.primaryColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "${surah.id}",
                              style: TextStyle(
                                fontSize: 10,
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  surah.anglicised,
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600),
                                ),
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        surah.english,
                                        style: TextStyle(
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      "(${surah.ayahCount} Ayahs)",
                                      style: TextStyle(fontSize: 9),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                          Text(
                            surah.arabic,
                            style: TextStyle(
                                fontSize: 14, fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) => Divider(),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class SurahSearchDelegate extends SearchDelegate {
  final SurahController quranController = Get.find<SurahController>();

  @override
  String get searchFieldLabel => "Search Surah...";

  // @override
  // ThemeData appBarTheme(BuildContext context) {
  //   return Theme.of(context).copyWith(
  //     appBarTheme: AppBarTheme(
  //       backgroundColor: Colors.indigo,
  //       iconTheme: IconThemeData(color: Colors.white),
  //     ),
  //     textTheme: TextTheme(
  //       titleLarge: TextStyle(color: Colors.white, fontSize: 18),
  //     ),
  //     inputDecorationTheme: InputDecorationTheme(
  //       hintStyle: TextStyle(color: Colors.white70),
  //     ),
  //   );
  // }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchList();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchList();
  }

  Widget _buildSearchList() {
    final results = quranController.surahs.where((surah) =>
        surah.anglicised.toLowerCase().contains(query.toLowerCase()) ||
        surah.english.toLowerCase().contains(query.toLowerCase()) ||
        surah.arabic.contains(query));

    if (results.isEmpty) {
      return Center(child: Text("No Surah found"));
    }

    return ListView.separated(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final surah = results.elementAt(index);
        return ListTile(
          title: Text(
            surah.anglicised,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            "${surah.english} (${surah.ayahCount} Ayahs)",
            style: TextStyle(
              fontSize: 10,
            ),
          ),
          trailing:
              Text(surah.arabic, style: TextStyle(fontStyle: FontStyle.italic)),
          onTap: () {
            Get.to(() => AyahScreen(), arguments: {
              'surahId': surah.id,
              'surahName': surah.anglicised,
            });
            quranController.addToLastRead(surah);
          },
        );
      },
      separatorBuilder: (context, index) => Divider(),
    );
  }
}
