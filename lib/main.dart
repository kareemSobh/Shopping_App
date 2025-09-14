// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:shopping_app/pages/Product_details.dart';
import 'package:shopping_app/pages/cart_screen.dart';
import 'package:shopping_app/pages/categoriesScreen.dart';
import 'package:shopping_app/pages/home.dart';
import 'package:shopping_app/pages/splash.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:shopping_app/widgets/custom_appbar.dart' show themeMode;
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _initTheme() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString('theme_mode'); // 'light' or 'dark'
    if (saved == 'dark') {
      themeMode.value = ThemeMode.dark;
    } else if (saved == 'light') {
      themeMode.value = ThemeMode.light;
    }
  } catch (e) {
    debugPrint('initTheme failed: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initTheme();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (_, mode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            brightness: Brightness.light,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            colorScheme: ColorScheme.dark(
              primary: Colors.white,
              onPrimary: Colors.black,
              surface: Colors.grey[900]!,
              onSurface: Colors.white,
            ),
            scaffoldBackgroundColor: Colors.grey[900],
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey[900],
              foregroundColor: Colors.white,
            ),
          ),
          home: Splash(),
        );
      },
    );
  }
}
