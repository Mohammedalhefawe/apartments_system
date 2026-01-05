import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:untitled2/featuers/auth/controllers/auth_controller.dart';
import '../../../utils/constants.dart';
import '../../../models/reservation.dart';

class ReservationController extends GetxController {
  // State variables
  final RxBool isLoading = false.obs;
  final RxBool isLoadingIndividual = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString tabErrorMessage = ''.obs;

  // Reservation lists by status
  final RxList<Reservation> pendingReservations = <Reservation>[].obs;
  final RxList<Reservation> acceptedReservations = <Reservation>[].obs;
  final RxList<Reservation> pastReservations = <Reservation>[].obs;
  final RxList<Reservation> cancelledReservations = <Reservation>[].obs;

  // Current tab index
  final RxInt currentTabIndex = 0.obs;

  // API endpoints by tab index
  final Map<int, String> endpoints = {
    0: '/user/reservations/pending',
    1: '/user/reservations/accepted',
    2: '/user/reservations/past',
    3: '/user/reservations/cancelled',
  };

  // Getters for statistics
  int get totalReservations =>
      pendingReservations.length +
      acceptedReservations.length +
      pastReservations.length +
      cancelledReservations.length;

  String get token => Get.find<AuthController>().token.value;

  @override
  void onInit() {
    super.onInit();
    fetchAllReservations();
  }

  // Fetch all reservation types
  Future<void> fetchAllReservations() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await Future.wait([
        _fetchReservations(0),
        _fetchReservations(1),
        _fetchReservations(2),
        _fetchReservations(3),
      ]);

      errorMessage.value = '';
    } catch (e) {
      errorMessage.value = 'failedToLoadReservations'.tr;
      _showErrorSnackbar('failedToLoadReservations'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch reservations for a specific tab
  Future<void> _fetchReservations(int tabIndex) async {
    try {
      isLoadingIndividual.value = true;
      final String endpoint = endpoints[tabIndex]!;

      final response = await http.get(
        Uri.parse('${Constants.baseUrl}$endpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          final List<dynamic> list = data['reservations'] ?? data['data'] ?? [];
          final List<Reservation> reservations = list
              .map((json) => Reservation.fromJson(json))
              .toList();

          _updateReservationList(tabIndex, reservations);
        } else {
          throw Exception(data['message'] ?? 'Failed to load reservations');
        }
      } else if (response.statusCode == 401) {
        _handleUnauthorized();
        throw Exception('sessionExpired'.tr);
      } else {
        throw Exception('Failed to load: ${response.statusCode}');
      }
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      if (tabIndex == currentTabIndex.value) {
        tabErrorMessage.value = error;
      }
      // Only show error for current tab
      if (tabIndex == currentTabIndex.value && _getCurrentList().isEmpty) {
        _showErrorSnackbar(error);
      }
    } finally {
      isLoadingIndividual.value = false;
    }
  }

  // Update specific reservation list
  void _updateReservationList(int tabIndex, List<Reservation> reservations) {
    switch (tabIndex) {
      case 0:
        pendingReservations.value = reservations;
        break;
      case 1:
        acceptedReservations.value = reservations;
        break;
      case 2:
        pastReservations.value = reservations;
        break;
      case 3:
        cancelledReservations.value = reservations;
        break;
    }
  }

  // Get current reservations based on active tab
  List<Reservation> get currentReservations {
    return _getListByIndex(currentTabIndex.value);
  }

  // Get list by index
  List<Reservation> _getListByIndex(int index) {
    switch (index) {
      case 0:
        return pendingReservations;
      case 1:
        return acceptedReservations;
      case 2:
        return pastReservations;
      case 3:
        return cancelledReservations;
      default:
        return [];
    }
  }

  // Get current list
  List<Reservation> _getCurrentList() {
    return _getListByIndex(currentTabIndex.value);
  }

  // Cancel Reservation (only if pending)
  Future<bool> cancelReservation(int reservationId) async {
    try {
      final response = await http.put(
        Uri.parse(
          '${Constants.baseUrl}/user/reservations/$reservationId/cancel',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          // Move reservation from pending to cancelled
          final reservation = pendingReservations.firstWhere(
            (r) => r.id == reservationId,
          );

          if (reservation.id != 0) {
            // Check if found
            pendingReservations.remove(reservation);
            cancelledReservations.add(reservation);

            _showSuccessSnackbar('reservationCancelled'.tr);
            return true;
          }
        }
        throw Exception(data['message'] ?? 'Failed to cancel reservation');
      } else if (response.statusCode == 401) {
        _handleUnauthorized();
        return false;
      } else {
        throw Exception('Failed to cancel: ${response.statusCode}');
      }
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      _showErrorSnackbar(error.isNotEmpty ? error : 'cancelFailed'.tr);
      return false;
    }
  }

  // Rate Apartment
  Future<bool> rateApartment({
    required int apartmentId,
    required int rating, // 1-5
    required String comment,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.baseUrl}/user/ratings'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          "apartment_id": apartmentId,
          "rating": rating,
          "comment": comment,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          _showSuccessSnackbar('ratingSubmitted'.tr);
          return true;
        }
        throw Exception(data['message'] ?? 'Failed to submit rating');
      } else if (response.statusCode == 401) {
        _handleUnauthorized();
        return false;
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'ratingFailed'.tr);
      }
    } catch (e) {
      final error = e.toString().replaceAll('Exception: ', '');
      _showErrorSnackbar(error.isNotEmpty ? error : 'ratingFailed'.tr);
      return false;
    }
  }

  // Fetch single tab reservations (for refresh)
  Future<void> fetchCurrentTabReservations() async {
    await _fetchReservations(currentTabIndex.value);
  }

  // Refresh all data
  Future<void> refreshAll() async {
    await fetchAllReservations();
  }

  // Change tab
  void changeTab(int index) {
    currentTabIndex.value = index;
    tabErrorMessage.value = '';

    // Load data for the new tab if empty
    if (_getListByIndex(index).isEmpty) {
      _fetchReservations(index);
    }
  }

  // Handle unauthorized access
  void _handleUnauthorized() {
    _showErrorSnackbar('sessionExpired'.tr);
    Future.delayed(const Duration(seconds: 1), () {
      Get.offAllNamed('/login');
    });
  }

  // Helper methods for showing snackbars
  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'success'.tr,
      message,
      backgroundColor: Colors.green.shade50,
      colorText: Colors.green,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'error'.tr,
      message,
      backgroundColor: Colors.red.shade50,
      colorText: Colors.red,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.error, color: Colors.red),
    );
  }

  // Check if reservation can be cancelled
  bool canCancelReservation(int reservationId) {
    try {
      final reservation = pendingReservations.firstWhere(
        (r) => r.id == reservationId,
      );
      return reservation.isPending;
    } catch (e) {
      return false;
    }
  }

  // Check if reservation can be rated
  bool canRateReservation(int reservationId) {
    try {
      final reservation = acceptedReservations.firstWhere(
        (r) => r.id == reservationId,
      );
      return reservation.isPast;
    } catch (e) {
      return false;
    }
  }

  // Get reservation by ID
  Reservation? getReservationById(int id) {
    // Search in all lists
    final allReservations = [
      ...pendingReservations,
      ...acceptedReservations,
      ...pastReservations,
      ...cancelledReservations,
    ];

    try {
      return allReservations.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  // Clear all data (for logout)
  void clearAllData() {
    pendingReservations.clear();
    acceptedReservations.clear();
    pastReservations.clear();
    cancelledReservations.clear();
    errorMessage.value = '';
    tabErrorMessage.value = '';
    currentTabIndex.value = 0;
  }
}
