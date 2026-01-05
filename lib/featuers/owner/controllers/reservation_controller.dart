import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:untitled2/featuers/auth/controllers/auth_controller.dart';
import 'package:untitled2/models/reservation.dart';
import 'package:untitled2/utils/constants.dart';

class ReservationController extends GetxController {
  var isLoading = false.obs;
  var reservations = <Reservation>[].obs;

  // Get token from AuthController
  String get token => Get.find<AuthController>().token.value;

  // Fetch all reservations for owner
  Future<void> fetchReservations() async {
    try {
      isLoading(true);

      final response = await http.get(
        Uri.parse('${Constants.baseUrl}/owner/reservations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> list = data['reservations'];
          reservations.value = list
              .map((json) => Reservation.fromJson(json))
              .toList();
        } else {
          Get.snackbar("Error", "Failed to load reservations");
        }
      } else {
        Get.snackbar("Error", "Server error: ${response.statusCode}");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading(false);
    }
  }

  // Update reservation status (accept or reject)
  Future<void> updateStatus(int reservationId, String newStatus) async {
    try {
      isLoading(true);

      final response = await http.put(
        Uri.parse(
          '${Constants.baseUrl}/owner/reservations/$reservationId/status',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "status": newStatus, // "مقبول" or "مرفوض"
        }),
      );
      print(response.body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          await fetchReservations();
          Get.snackbar(
            "تم",
            newStatus == "مقبول" ? "تم قبول الطلب" : "تم رفض الطلب",
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } else {
        throw Exception("Failed to update status");
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل تحديث الحالة: ${e.toString()}");
    } finally {
      isLoading(false);
    }
  }

  @override
  void onInit() {
    fetchReservations();
    super.onInit();
  }
}
