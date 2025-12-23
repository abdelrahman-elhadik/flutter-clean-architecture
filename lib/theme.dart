import 'package:flutter/material.dart';

import 'constants.dart';

ThemeData theme() {
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white,
    fontFamily: "Muli",
    appBarTheme: appBarTheme(Brightness.light),
    textTheme: textTheme(Brightness.light),
    inputDecorationTheme: inputDecorationTheme(Brightness.light),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    useMaterial3: true,
  );
}

ThemeData darkTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212), // Deeper dark for premium look
    fontFamily: "Muli",
    appBarTheme: appBarTheme(Brightness.dark),
    textTheme: textTheme(Brightness.dark),
    inputDecorationTheme: inputDecorationTheme(Brightness.dark),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kPrimaryColor,
      brightness: Brightness.dark,
      surface: const Color(0xFF1E1E1E),
    ),
  );
}

InputDecorationTheme inputDecorationTheme(Brightness brightness) {
  Color borderColor = brightness == Brightness.light ? kTextColor : Colors.white54;
  OutlineInputBorder outlineInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(28),
    borderSide: BorderSide(color: borderColor),
    gapPadding: 10,
  );
  return InputDecorationTheme(
    floatingLabelBehavior: FloatingLabelBehavior.always,
    contentPadding: const EdgeInsets.symmetric(horizontal: 42, vertical: 20),
    errorMaxLines: 5,
    enabledBorder: outlineInputBorder,
    focusedBorder: outlineInputBorder.copyWith(borderSide: const BorderSide(color: kPrimaryColor)),
    border: outlineInputBorder,
    labelStyle: TextStyle(color: brightness == Brightness.light ? kTextColor : Colors.white70),
    hintStyle: TextStyle(color: brightness == Brightness.light ? kTextColor : Colors.white38),
  );
}

TextTheme textTheme(Brightness brightness) {
  Color textColor = brightness == Brightness.light ? kTextColor : const Color(0xFFE1E1E1);
  Color titleColor = brightness == Brightness.light ? Colors.black : Colors.white;
  
  return TextTheme(
    displayLarge: TextStyle(color: titleColor, fontWeight: FontWeight.bold),
    displayMedium: TextStyle(color: titleColor, fontWeight: FontWeight.bold),
    displaySmall: TextStyle(color: titleColor, fontWeight: FontWeight.bold),
    headlineMedium: TextStyle(color: titleColor, fontWeight: FontWeight.bold),
    titleLarge: TextStyle(color: titleColor, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(color: textColor),
    bodyMedium: TextStyle(color: textColor),
    bodySmall: TextStyle(color: textColor.withOpacity(0.8)),
  );
}

AppBarTheme appBarTheme(Brightness brightness) {
  return AppBarTheme(
    backgroundColor: brightness == Brightness.light ? Colors.white : const Color(0xFF121212),
    elevation: 0,
    iconTheme: IconThemeData(color: brightness == Brightness.light ? Colors.black : Colors.white),
    titleTextStyle: TextStyle(
      color: brightness == Brightness.light ? const Color(0XFF8B8B8B) : Colors.white,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
  );
}
