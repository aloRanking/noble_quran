import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/core/global_controllers/theme_controller.dart';
import 'package:noble_quran/core/utils/enums.dart';
import 'package:noble_quran/data/surah_model.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_screen.dart';
import 'package:noble_quran/presentation/modules/bookmark/bookmark_screen.dart';
import 'package:noble_quran/presentation/modules/home/widgets/drawer.dart';

import 'controller/surah_controller.dart';

class SurahScreen extends StatelessWidget {
  final QuranController quranController = Get.put(QuranController());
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
              icon: Icon(Icons.search)),

              IconButton(onPressed: (){
                Get.to(() => const BookmarkScreen());

              }, icon: Icon(Icons.bookmark_border))
        ],
      ),
      drawer: AppDrawer(),
      body: Obx(() {

        final juzMap = quranController.juzSurahs;
        final last5readSurahs =quranController.last5readSurahs;


        if (quranController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return CustomScrollView(
          slivers: [

            SliverToBoxAdapter(
              child: Column(
                children: [
                  SizedBox(
                height: 8,
              ),
              Row(
                children: [
                  SizedBox(
                    width: 16,
                  ),
                  Text(
                    'Last ${last5readSurahs.length} reads',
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
                      var surah = last5readSurahs[index];
                      final lastReadAyah =
                          quranController.getLastReadAyahForSurah(surah.id);

                      return GestureDetector(
                        onTap: () async {
                          Get.to(() => AyahScreen(), arguments: surah);

                          //quranController.addToLastRead(surah);
                        },
                        child: Container(
                          width: Get.width - 20,
                          margin: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          padding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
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
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Ayah ${lastReadAyah!['ayahNumber']}',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  Text(
                                    'Continue reading ▶︎',
                                    style: TextStyle(fontSize: 11),
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ...List.generate(last5readSurahs.length,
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
              ),
            ),

            SliverPersistentHeader(
              pinned: true,
              delegate: MyQuranHeaderDelegate()),

              if(quranController.selectedTab.value==HomePageTab.surahs)...[
                SliverList.separated(
                 itemCount: quranController.surahs.length,
                  itemBuilder: (context, index) {
                    final surah = quranController.surahs[index];
                    return InkWell(
                      onTap: () {
                        Get.to(
                          () => AyahScreen(),
                          arguments: surah,
                        );
                        
                      },
                      child: SurahTileWidget( surah: surah),
                    );
                  },
                  separatorBuilder: (context, index) => Divider(),)
              ]else...[
                SliverList.builder(
                  itemCount: juzMap.length,
                            itemBuilder: (context, index) {
                              final juzNumber = juzMap.keys.elementAt(index);
                              final surahs = juzMap[juzNumber]!;
                  
                              return ExpansionTile(
                                initiallyExpanded: true,
                  title: Text("Juz $juzNumber",
                  style: TextStyle(
                    fontSize: 11
                  ),),
                  children: surahs.map((surah) {
                    return InkWell(
                          onTap: () {
                            Get.to(
                              () => AyahScreen(),
                              arguments: surah,
                            );
                            
                          },
                          child: SurahTileWidget( surah: surah),
                          );
                  }).toList());})
                              

              ]


          ],

        );
      
      }),
    );
  }
}

class MyQuranHeaderDelegate extends SliverPersistentHeaderDelegate {
   final ThemeController themeController = Get.find();
    final QuranController quranController = Get.find();
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Column(
      children: [
        Container(
          color: themeController.theme.value.scaffoldBackgroundColor,
          child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                    
                        Text('Al-Quran',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600
                        ),),
                    
                        Container(
                          //height: 50,
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: themeController.theme.value.primaryColor.withValues(alpha: 0.3)
                          ),
                          child: Row(
                            children: [
                              InkWell(
                                onTap: (){
                                  quranController.selectedTab.value = HomePageTab.surahs;
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 2, horizontal: 3),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color:quranController.selectedTab.value==HomePageTab.surahs?
                                     themeController.theme.value.primaryColor:null 
                                  ),
                                  child: Text('Surahs',
                                  style: TextStyle(
                                    fontSize: 10
                                  ),)),
                              ),
                                SizedBox(width: 5,),
                                InkWell(
                                  onTap: (){
                                   
                                  quranController.selectedTab.value = HomePageTab.juz;
                              
                                  },
                                  child: Container(
                                  padding: EdgeInsets.symmetric(vertical: 2, horizontal: 3),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color:quranController.selectedTab.value==HomePageTab.juz?
                                     themeController.theme.value.primaryColor:null 
                                  ),
                                  child: Text(' Juz ',
                                  style: TextStyle(
                                    fontSize: 10
                                  ),)),
                                ),
                            ],
                          ),
                        )
                    
                      ],
                    ),
                  ),
        ),
      ],
    );
            
  }

  @override
  
  double get maxExtent => 50;

  @override
  
  double get minExtent => 50;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}

class SurahTileWidget extends StatelessWidget {
   SurahTileWidget({
    super.key,
    
    required this.surah,
  });

  final ThemeController themeController = Get.find();
  final Surah surah;

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}

class SurahSearchDelegate extends SearchDelegate {
  final QuranController quranController = Get.find<QuranController>();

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
            Get.to(
              () => AyahScreen(),
              arguments: surah,
            );
            //quranController.saveLastRead(surah:surah, ayahNumber: 0);
          },
        );
      },
      separatorBuilder: (context, index) => Divider(),
    );
  }
}
