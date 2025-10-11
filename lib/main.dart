import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:noble_quran/core/global_controllers/bookmark_controller.dart';
import 'package:noble_quran/core/global_controllers/theme_controller.dart';
import 'package:noble_quran/presentation/modules/home/surah_screen.dart';

Future<void> main() async{
  Get.put(ThemeController());
 
  await GetStorage.init();
   Get.put(BookmarkController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final ThemeController controller = Get.find();
    return Obx(() => GetMaterialApp(
          title: 'The Noble Quran',
          theme: controller.theme.value,
          // theme: ThemeData(
          //   // This is the theme of your application.
          //   //
          //   // TRY THIS: Try running your application with "flutter run". You'll see
          //   // the application has a purple toolbar. Then, without quitting the app,
          //   // try changing the seedColor in the colorScheme below to Colors.green
          //   // and then invoke "hot reload" (save your changes or press the "hot
          //   // reload" b)utton in a Flutter-supported IDE, or press "r" if you used
      //   // the command line to start the app).
      //   //
      //   // Notice that the counter didn't reset back to zero; the application
      //   // state is not lost during the reload. To reset the state, use hot
      //   // restart instead.
      //   //
      //   // This works for code too, not just values: Most code changes can be
      //   // tested with just a hot reload.
      //   colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      //   useMaterial3: true,
      // ),
      home: SurahScreen(),
    ));
  }
}

