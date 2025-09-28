import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_controller.dart';


class AyahScreen extends StatelessWidget {
  

 final AyahController ayahController = Get.put(AyahController());

 

  @override
  Widget build(BuildContext context) {
   

    return Scaffold(
      appBar: AppBar(title: Text("Surah ${ayahController.surahName}")),
      body: Obx(() {
        if (ayahController.isLoadingAyahs.value) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.builder(
          itemCount: ayahController.ayahs.length,
          itemBuilder: (context, index) {
            final ayah = ayahController.ayahs[index];
            return Card(
              child: ListTile(
                title: Text(ayah.fullArabic, textAlign: TextAlign.right, style: TextStyle(fontSize: 22)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ayah.fullTranslation, style: TextStyle(fontSize: 16)),
                    SizedBox(height: 4),
                    Text(ayah.fullTransliteration, style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}