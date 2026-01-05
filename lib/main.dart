import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'featuers/auth/controllers/auth_controller.dart';
import 'featuers/auth/views/role_selection_page.dart';
import 'featuers/auth/views/login_page.dart';
import 'featuers/auth/views/register_page.dart';
import 'package:get_storage/get_storage.dart';
import 'localization/app_translations.dart';

void main() async {
  await GetStorage.init();

  Get.put(AuthController());
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});
  final box = GetStorage();

  @override
  Widget build(BuildContext context) {
    ThemeMode initialTheme = box.read('theme') == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;

    return GetMaterialApp(
      title: 'Role-Based Auth',
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: initialTheme,
      locale: box.read('language') != null
          ? Locale(box.read('language'))
          : Get.deviceLocale,
      fallbackLocale: const Locale('en'),
      translations: AppTranslations(),
      initialRoute: '/role',
      getPages: [
        GetPage(name: '/role', page: () => RoleSelectionPage()),
        GetPage(name: '/login', page: () => LoginPage()),
        GetPage(name: '/register', page: () => RegisterPage()),
        GetPage(
          name: '/home',
          page: () => Scaffold(body: Center(child: Text("Home Page"))),
        ),
      ],
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true),
      // cardTheme: CardTheme(
      //   elevation: 2,
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      // ),
      buttonTheme: const ButtonThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true),
      // cardTheme: CardTheme(
      //   elevation: 0,
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      //   color: Colors.grey.shade900,
      // ),
      buttonTheme: const ButtonThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }
}
