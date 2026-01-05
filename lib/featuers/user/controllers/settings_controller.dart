import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants.dart';
import '../../auth/controllers/auth_controller.dart';

class SettingsController extends GetxController {
  final AuthController authCtrl = Get.find<AuthController>();

  var isLoading = true.obs;
  var user = Rxn<Map<String, dynamic>>();
  var walletBalance = 0.0.obs;

  final box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    fetchUserInfo();
    fetchWalletBalance();
  }

  Future<void> fetchUserInfo() async {
    try {
      isLoading(true);
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}/user/me'),
        headers: {'Authorization': 'Bearer ${authCtrl.token.value}'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          user.value = data['user'];
        }
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'failedToLoadProfile'.tr);
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchWalletBalance() async {
    try {
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}/user/wallet'),
        headers: {'Authorization': 'Bearer ${authCtrl.token.value}'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'].isNotEmpty) {
          walletBalance.value = data['data'][0]['amount'].toDouble();
        }
      }
    } catch (e) {
      // Silent fail or show message
    }
  }

  void toggleTheme(bool isDark) {
    Get.changeThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
    box.write('theme', isDark ? 'dark' : 'light');
  }

  void changeLanguage(String langCode) {
    Get.updateLocale(Locale(langCode));
    box.write('language', langCode);
  }

  void logout() {
    Get.dialog(
      AlertDialog(
        title: Text('logout'.tr),
        content: Text('areYouSureLogout'.tr),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          TextButton(
            onPressed: () {
              authCtrl.token.value = '';
              Get.offAllNamed('/login');
            },
            child: Text('logout'.tr, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
