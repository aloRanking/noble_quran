import 'package:flutter/material.dart';
import 'package:noble_quran/data/theme_palette.dart';

class AppThemes {
  static final themeLevels = [
   ThemePalette ( background:  Colors.white,  text:  Colors.black,   accent: Colors.cyanAccent ),
   // Level 0 
ThemePalette(background: Color(0xFFF2F2F2), text: Colors.black, accent: Colors.cyanAccent),
       
ThemePalette(background: Color(0xFFE6E6E6), text: Colors.black, accent: Colors.cyanAccent),

ThemePalette(background: Color(0xFFD9D9D9), text: Colors.black, accent: Colors.cyanAccent),
     
ThemePalette(background: Color(0xFFCCCCCC), text: Colors.black, accent: Colors.cyanAccent),
     
ThemePalette(background: Color(0xFFBFBFBF), text: Colors.black, accent: Colors.cyanAccent),
 
ThemePalette(background: Color(0xFFA6A6A6), text: Colors.white, accent: Colors.purpleAccent), //
ThemePalette(background: Color(0xFF8C8C8C), text: Colors.white, accent: Colors.blueAccent.shade400),
ThemePalette(background: Color(0xFF737373), text: Colors.white, accent: Colors.blueAccent),
     
ThemePalette(background: Color(0xFF595959), text: Colors.white, accent: Colors.blueAccent[700]!),
    
ThemePalette(background: Color(0xFF404040), text: Colors.white, accent: Colors.blueAccent.shade100),

ThemePalette(background: Colors.black, text: Colors.white, accent: Colors.grey[400]!) // Level 11 (d
  ];


  static final List<ThemeData> levels = List.generate(12, (index) {
    final brightness = index < 6 ? Brightness.light : Brightness.dark;
    final bgColor = Color.lerp(Colors.white, Colors.black, index / 11)!;
    final textColor = index < 6 ? Colors.black : Colors.white;
    final primaryColor = index < 6 ? Colors.amber[200]: Colors.purple;

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: bgColor,
      primaryColor: primaryColor,
      
      
      textTheme: TextTheme(
        bodyMedium: TextStyle(color: textColor),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 14, fontWeight: FontWeight.w600)
        
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: bgColor,
      ),
      iconTheme: IconThemeData(color: textColor),
      listTileTheme: ListTileThemeData(textColor: textColor, iconColor: textColor
    ),
     
      dividerTheme: DividerThemeData(
        color: textColor.withValues(alpha: .3),
        thickness: 1,
      ),
     
     
      dialogTheme: DialogThemeData(
        backgroundColor: bgColor,
        titleTextStyle: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w600),
        contentTextStyle: TextStyle(color: textColor, fontSize: 12),
      ),
     
     bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: bgColor
     )
    
    );
  });



}