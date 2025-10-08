import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:noble_quran/core/global_controllers/theme_controller.dart';
import 'package:noble_quran/data/ayah_model.dart';
import 'package:noble_quran/presentation/modules/ayah/ayah_controller.dart';

class AyahScreen extends StatelessWidget {
  final AyahController ayahController = Get.put(AyahController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Surah ${ayahController.surah.anglicised}"),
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

        return Scrollbar(
          thickness: 8,
          controller: ayahController.scrollController,
          child: ListView.separated(
            controller: ayahController.scrollController,
            itemCount: ayahController.ayahs.length,
            itemBuilder: (context, index) {
              final ayah = ayahController.ayahs[index];
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: ThemeController.instance.theme.value.primaryColor.withValues(alpha: 0.8)
                        ),
                        alignment: Alignment.center,
                        child: Text("${ayah.surah}:${ayah.ayah}",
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
                              style: TextStyle(fontSize: 16))),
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
                ]),
              );
            },
            separatorBuilder: (context, index) => Divider(),
          ),
        );
      }),
    );
  }
}
