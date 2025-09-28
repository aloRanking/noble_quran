import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_screen.dart';
import 'package:noble_quran/presentation/modules/home/widgets/drawer.dart';

import 'controller/surah_controller.dart';

class SurahScreen extends StatelessWidget {
  final SurahController quranController = Get.put(SurahController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Surahs")),
      drawer: AppDrawer(),
      body: Obx(() {
        if (quranController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.separated(
          itemCount: quranController.surahs.length,
          itemBuilder: (context, index) {
            final surah = quranController.surahs[index];
            return InkWell(
              onTap: () {
                Get.to(() => AyahScreen(), arguments: {
                  'surahId': surah.id,
                  'surahName': surah.anglicised,
                });
              },
              child: Container(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      height: 30,
                            width: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(10),),
                      child: Text(
                        "${surah.id}",
                        style:
                            TextStyle(fontSize: 12, ),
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
                                fontSize: 14,),
                          ),
                          Row(
                            children: [
                              Text(
                                surah.english,
                                style: TextStyle(
                                    fontSize: 12, ),
                              ),
                              SizedBox(width: 4),
                              Text(
                                "(${surah.ayahCount} Ayahs)",
                                style: TextStyle(fontSize: 11),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    Text(
                      surah.arabic,
                      style:
                          TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            );
          },
          separatorBuilder: (context, index) => Divider(),
        );
      }),
    );
  }
}
