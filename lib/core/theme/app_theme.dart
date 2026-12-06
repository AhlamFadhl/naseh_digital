import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:naseh_digital/core/theme/app_colors.dart';

ThemeData lightTheme = ThemeData(
  
  
primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
  iconTheme: const IconThemeData(color: Colors.white),
  scaffoldBackgroundColor: Colors.white,
  floatingActionButtonTheme:
      const FloatingActionButtonThemeData(backgroundColor: secondColor),
  colorScheme: ThemeData().colorScheme.copyWith(primary: primaryColor),
  progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: progressColor, linearMinHeight: 2),
 appBarTheme: const AppBarTheme(
    surfaceTintColor:Colors.white,
    //titleSpacing: 20.0,
  // backwardsCompatibility: false,
  systemOverlayStyle: SystemUiOverlayStyle.dark, 
    backgroundColor: Colors.white,
    elevation: 0.0,
    centerTitle: false,
    titleTextStyle: TextStyle(
        color: textColor,
        fontSize: 16.0,
        fontWeight: FontWeight.w900,
        fontFamily: 'Almarai'),
    iconTheme: IconThemeData(
      color: textColor,
    ),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    type: BottomNavigationBarType.fixed,
    selectedItemColor: textColor,
    unselectedItemColor: Colors.grey,
    elevation: 20.0,
    backgroundColor: Colors.white,
  ),
  tabBarTheme: const TabBarThemeData(
    labelColor: primaryColor,
    labelStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontFamily: 'Almarai'), // color for text
    indicatorColor: secondColor,
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(
      fontSize: 10.0,
      color: Colors.black,
    ),
  ),
  fontFamily: 'Almarai',
);
