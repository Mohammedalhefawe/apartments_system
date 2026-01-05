import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:untitled2/featuers/admin/views/admin_dashboard_page.dart';
import 'package:untitled2/featuers/owner/views/owner_dashboard_page.dart';
import 'package:untitled2/featuers/user/views/user_dashboard_page.dart';
import '../../../utils/constants.dart';
import '../../../models/user_role.dart';

class AuthController extends GetxController {
  var isLoading = false.obs;
  var role = UserRole.user.obs;
  var token = ''.obs;
  var box = GetStorage();

  @override
  onInit() async {
    token = box.read('token') ?? ''.obs;
    super.onInit();
  }

  void setRole(UserRole newRole) {
    role.value = newRole;
  }

  void toggleTheme() {
    final currentTheme = ThemeMode.light;
    ThemeMode newTheme;
    String themeName;

    if (currentTheme == ThemeMode.dark) {
      newTheme = ThemeMode.light;
      themeName = 'light';
    } else {
      newTheme = ThemeMode.dark;
      themeName = 'dark';
    }

    Get.changeThemeMode(newTheme);
    box.write('themeMode', themeName);
  }

  ThemeMode getSavedTheme() {
    final theme = box.read('themeMode');
    if (theme == 'light') return ThemeMode.light;
    if (theme == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  // ========== LOGIN ==========
  Future<void> login(String phoneNumber, String password) async {
    if (phoneNumber.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Please fill all fields");
      return;
    }

    try {
      isLoading(true);

      final String url = role.value == UserRole.user
          ? '${Constants.baseUrl}/user/login'
          : role.value == UserRole.admin
          ? '${Constants.baseUrl}/admin/login'
          : '${Constants.baseUrl}/owner/login';

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"phoneNumber": phoneNumber, "password": password}),
      );

      final Map<String, dynamic> data = jsonDecode(response.body);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        token.value = data['token'] ?? '';
        box.write('token', token.value);
        box.write('role', role.value.toString());
        Get.snackbar("Success", "Login successful!");
        if (role.value == UserRole.owner) {
          Get.offAll(() => OwnerDashboardPage());
        } else if (role.value == UserRole.admin) {
          Get.offAll(() => AdminDashboardPage());
        } else if (role.value == UserRole.user) {
          Get.offAll(() => UserDashboardPage());
        }
      } else {
        throw Exception(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      Get.snackbar("Error", e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading(false);
    }
  }

  // ========== REGISTER ==========
  Future<void> register({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String password,
    required String passwordConfirmation,
    required String birthDate,
    required String imagePath,
    required String identityImagePath,
  }) async {
    if (firstName.isEmpty ||
        lastName.isEmpty ||
        phoneNumber.isEmpty ||
        password.isEmpty ||
        imagePath.isEmpty ||
        identityImagePath.isEmpty) {
      Get.snackbar("Error", "Please fill all fields and select images");
      return;
    }

    try {
      isLoading(true);

      final String url = role.value == UserRole.user
          ? '${Constants.baseUrl}/user/register'
          : '${Constants.baseUrl}/owner/register';

      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Common fields
      request.fields['firstName'] = firstName;
      request.fields['lastName'] = lastName;
      request.fields['phoneNumber'] = phoneNumber;
      request.fields['password'] = password;
      request.fields['password_confirmation'] = passwordConfirmation;
      request.fields['birthDate'] = birthDate;

      // Files (both roles require image and identityImage)
      request.files.add(await http.MultipartFile.fromPath('image', imagePath));
      request.files.add(
        await http.MultipartFile.fromPath('identityImage', identityImagePath),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202) {
        Get.snackbar(
          "Success",
          "Registration successful! Waiting for admin approval.",
        );
        Get.offAllNamed('/role'); // or '/login'
      } else {
        throw Exception(data['message'] ?? 'Registration failed');
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading(false);
    }
  }
}
