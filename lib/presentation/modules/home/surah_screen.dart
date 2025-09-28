import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_screen.dart';

import 'controller/surah_controller.dart';

class SurahScreen extends StatelessWidget {
  
final SurahController quranController = Get.put(SurahController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Quran Surahs")),
      body: Obx(() {
        if (quranController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: quranController.surahs.length,
          itemBuilder: (context, index) {
            final surah = quranController.surahs[index];
            return ListTile(
              title: Text("${surah.id}. ${surah.anglicised} (${surah.arabic})"),
              subtitle: Text(surah.english),
              trailing: Text("${surah.ayahCount} Ayahs"),
              onTap: () {
               Get.to(() => AyahScreen(), arguments: {
                 'surahId': surah.id,
                 'surahName': surah.anglicised,
               });
              },
            );
          },
        );
      }),
    );
  }
}