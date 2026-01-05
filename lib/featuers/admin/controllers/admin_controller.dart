import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:untitled2/featuers/auth/controllers/auth_controller.dart';
import 'package:untitled2/utils/constants.dart';

class AdminUser {
  final int id;
  final String firstName;
  final String lastName;
  final String? image;
  final String? identityImage;
  final String phoneNumber;
  final String status; // "مقبول", "مرفوض", "معلق"
  final DateTime createdAt;

  AdminUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.image,
    this.identityImage,
    required this.phoneNumber,
    required this.status,
    required this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      image: json['image'],
      identityImage: json['identityImage'],
      phoneNumber: json['phoneNumber'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
  AdminUser copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? image,
    String? identityImage,
    String? phoneNumber,
    String? status,
    DateTime? createdAt,
  }) {
    return AdminUser(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      image: image ?? this.image,
      identityImage: identityImage ?? this.identityImage,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AdminController extends GetxController {
  var isLoading = false.obs;
  var users = <AdminUser>[].obs;
  var owners = <AdminUser>[].obs;
  var currentTab = 0.obs; // 0: Users, 1: Owners

  String get token => Get.find<AuthController>()
      .token
      .value; // assuming you have AuthController with token

  // Fetch Users
  Future<void> fetchUsers() async {
    try {
      isLoading(true);
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}/admin/users'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> list = data['users']['data'];
          users.value = list.map((json) => AdminUser.fromJson(json)).toList();
        }
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل تحميل المستخدمين");
    } finally {
      isLoading(false);
    }
  }

  // Fetch Owners
  Future<void> fetchOwners() async {
    try {
      isLoading(true);
      final response = await http.get(
        Uri.parse('${Constants.baseUrl}/admin/owners'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> list = data['owners']['data'];
          owners.value = list.map((json) => AdminUser.fromJson(json)).toList();
        }
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل تحميل المالكين");
    } finally {
      isLoading(false);
    }
  }

  // Update Status (User or Owner)
  Future<void> updateStatus(int id, String type, String newStatus) async {
    final endpoint = type == 'user'
        ? '${Constants.baseUrl}/admin/users/$id/status'
        : '${Constants.baseUrl}/admin/owners/$id/status';

    try {
      final response = await http.put(
        Uri.parse(endpoint),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({"status": newStatus}),
      );

      if (response.statusCode == 200) {
        Get.snackbar("تم", "تم تحديث الحالة إلى $newStatus");

        // Refresh list
        if (type == 'user') {
          final index = users.indexWhere((u) => u.id == id);
          if (index != -1) users[index].copyWith(status: newStatus);
          users.refresh();
        } else {
          final index = owners.indexWhere((o) => o.id == id);
          if (index != -1) users[index].copyWith(status: newStatus);
          owners.refresh();
        }
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل تحديث الحالة");
    }
  }

  // Delete User or Owner
  Future<void> delete(int id, String type) async {
    final endpoint = type == 'user'
        ? '${Constants.baseUrl}/admin/users/$id'
        : '${Constants.baseUrl}/admin/owners/$id';

    await Get.dialog(
      AlertDialog(
        title: Text("تأكيد الحذف"),
        content: Text(
          "هل أنت متأكد من حذف هذا ${type == 'user' ? 'المستخدم' : 'المالك'}؟",
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text("إلغاء"),
          ),
          TextButton(
            onPressed: () async {
              print('sssssss');
              Get.back();
              try {
                final response = await http.delete(
                  Uri.parse(endpoint),
                  headers: {'Authorization': 'Bearer $token'},
                );
                print(response.body);
                if (response.statusCode == 200 || response.statusCode == 204) {
                  Get.snackbar("تم", "تم الحذف بنجاح");
                  if (type == 'user') {
                    users.removeWhere((u) => u.id == id);
                  } else {
                    owners.removeWhere((o) => o.id == id);
                  }
                }
              } catch (e) {
                Get.snackbar("خطأ", "فشل الحذف");
              }
            },

            child: Text("حذف", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Add Balance to User Wallet
  Future<void> addBalance(int userId, double amount) async {
    if (amount <= 0) {
      Get.snackbar("خطأ", "المبلغ يجب أن يكون أكبر من صفر");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${Constants.baseUrl}/admin/users/$userId/wallet/add'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({"amount": amount}),
      );

      if (response.statusCode == 200) {
        Get.snackbar("تم", "تم إضافة $amount إلى رصيد المستخدم");
      } else {
        throw Exception();
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل إضافة الرصيد");
    }
  }

  @override
  void onInit() {
    fetchUsers();
    super.onInit();
  }
}
