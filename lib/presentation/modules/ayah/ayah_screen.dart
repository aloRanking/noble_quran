import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_controller.dart';

class AyahScreen extends StatelessWidget {
  final AyahController ayahController = Get.put(AyahController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Surah ${ayahController.surahName}"),
        actions: [
          IconButton(
              onPressed: () {
                ayahController.isTranslated.value =
                    !ayahController.isTranslated.value;
              },
              icon: Icon(Icons.translate))
        ],
      ),
      body: Obx(() {
        if (ayahController.isLoadingAyahs.value) {
          return Center(child: CircularProgressIndicator());
        }

        return ListView.separated(
          itemCount: ayahController.ayahs.length,
          itemBuilder: (context, index) {
            final ayah = ayahController.ayahs[index];
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(children: [
                Row(
                  children: [
                    Container(
                      alignment: Alignment.center,
                      child: Text("${ayah.surah}:${ayah.ayah}",
                          style: TextStyle(
                            fontSize: 12,
                          )),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                        child: Text(ayah.fullArabic,
                            textAlign: TextAlign.right,
                            style: TextStyle(fontSize: 16))),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Expanded(
                        child: Text(ayah.fullTransliteration,
                            style: TextStyle(
                                fontSize: 12, fontStyle: FontStyle.italic))),
                  ],
                ),
                SizedBox(height: 8),
                
                  Obx(() {
                    if (ayahController.isTranslated.value){
                    return Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                              child: Text(ayah.fullTranslation,
                                  style: TextStyle(fontSize: 12))),
                        ],
                      );
                    }
                      else{
                       return SizedBox.shrink();
                      }

                  }),
              ]),
            );

            // Card(
            //   child: ListTile(
            //     title: Text(ayah.fullArabic, textAlign: TextAlign.right, style: TextStyle(fontSize: 22)),
            //     subtitle: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Text(ayah.fullTranslation, style: TextStyle(fontSize: 16)),
            //         SizedBox(height: 4),
            //         Text(ayah.fullTransliteration, style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic)),
            //       ],
            //     ),
            //   ),
            // );
          },
          separatorBuilder: (context, index) => Divider(),
        );
      }),
    );
  }
}
