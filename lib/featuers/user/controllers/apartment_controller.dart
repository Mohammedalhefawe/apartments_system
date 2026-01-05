import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:untitled2/featuers/auth/controllers/auth_controller.dart';
import '../../../models/apartment.dart';
import '../../../utils/constants.dart';

class ApartmentController extends GetxController {
  // State variables
  final RxBool isLoading = false.obs;
  final RxBool isLoadingFavorites = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString favoritesErrorMessage = ''.obs;

  // Data lists
  final RxList<Apartment> availableApartments = <Apartment>[].obs;
  final RxList<Apartment> favoriteApartments = <Apartment>[].obs;
  final RxSet<int> favoriteIds = <int>{}.obs;

  // Filtering and sorting
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'newest'.obs;
  final RxString filterBy = 'all'.obs; // 'all' or 'favorites'

  String get token => Get.find<AuthController>().token.value;

  @override
  void onInit() {
    super.onInit();
    fetchAvailableApartments();
    fetchFavorites();
  }

  // Fetch Available Apartments
  Future<void> fetchAvailableApartments() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await http.get(
        Uri.parse('${Constants.baseUrl}/user/apartments/available'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          final List<dynamic> list = data['apartments'] ?? data['data'] ?? [];

          availableApartments.value = list.map((json) {
            final apartment = Apartment.fromJson(json);
            // Set favorite status based on favoriteIds
            return apartment.copyWith(
              isFavorite: favoriteIds.contains(apartment.id),
            );
          }).toList();

          errorMessage.value = '';
        } else {
          errorMessage.value = data['message'] ?? 'Failed to load apartments';
          throw Exception(errorMessage.value);
        }
      } else if (response.statusCode == 401) {
        errorMessage.value = 'sessionExpired'.tr;
        Get.offAllNamed('/login');
      } else {
        errorMessage.value = 'serverError'.tr;
        throw Exception('Failed to load apartments: ${response.statusCode}');
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      _showErrorSnackbar('errorLoadingApartments'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  // Add to Favorites
  Future<bool> addToFavorite(int apartmentId) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.baseUrl}/user/favorites/add'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({"apartment_id": apartmentId}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          favoriteIds.add(apartmentId);

          // Update apartment favorite status
          _updateApartmentFavoriteStatus(apartmentId, true);

          // Add to favorite apartments list
          final apartment = availableApartments.firstWhere(
            (apt) => apt.id == apartmentId,
            orElse: () => Apartment(
              id: apartmentId,
              number: 0,
              location: '',
              price: 0,
              description: '',
              rooms: 0,
              bathrooms: 0,
              area: 0,
              images: [],
              isAvailable: true,
            ),
          );

          if (!favoriteApartments.any((apt) => apt.id == apartmentId)) {
            favoriteApartments.add(apartment.copyWith(isFavorite: true));
          }

          _showSuccessSnackbar('addedToFavorites'.tr);
          return true;
        } else {
          throw Exception(data['message'] ?? 'Failed to add to favorites');
        }
      } else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
        return false;
      } else {
        throw Exception('Failed to add to favorites: ${response.statusCode}');
      }
    } catch (e) {
      _showErrorSnackbar('failedToAddFavorite'.tr);
      return false;
    }
  }

  // Remove from Favorites
  Future<bool> removeFromFavorite(int apartmentId) async {
    try {
      final response = await http.delete(
        Uri.parse('${Constants.baseUrl}/user/favorites/$apartmentId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          favoriteIds.remove(apartmentId);

          // Update apartment favorite status
          _updateApartmentFavoriteStatus(apartmentId, false);

          // Remove from favorite apartments list
          favoriteApartments.removeWhere((apt) => apt.id == apartmentId);

          _showSuccessSnackbar('removedFromFavorites'.tr);
          return true;
        } else {
          throw Exception(data['message'] ?? 'Failed to remove from favorites');
        }
      } else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
        return false;
      } else {
        throw Exception(
          'Failed to remove from favorites: ${response.statusCode}',
        );
      }
    } catch (e) {
      _showErrorSnackbar('failedToRemoveFavorite'.tr);
      return false;
    }
  }

  // Toggle favorite status
  void toggleFavorite(int apartmentId) {
    if (favoriteIds.contains(apartmentId)) {
      removeFromFavorite(apartmentId);
    } else {
      addToFavorite(apartmentId);
    }
  }

  // Fetch Favorite Apartments
  Future<void> fetchFavorites() async {
    try {
      isLoadingFavorites.value = true;
      favoritesErrorMessage.value = '';

      final response = await http.get(
        Uri.parse('${Constants.baseUrl}/user/favorites'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          final List<dynamic> list =
              data['favorites'] ?? data['apartments'] ?? data['data'] ?? [];

          favoriteApartments.value = list.map((json) {
            final apartment = Apartment.fromJson(json);
            return apartment.copyWith(isFavorite: true);
          }).toList();

          // Update favoriteIds set
          favoriteIds.value = favoriteApartments.map((apt) => apt.id).toSet();

          // Update favorite status in available apartments
          for (var apartment in availableApartments) {
            _updateApartmentFavoriteStatus(
              apartment.id,
              favoriteIds.contains(apartment.id),
            );
          }

          favoritesErrorMessage.value = '';
        } else {
          favoritesErrorMessage.value =
              data['message'] ?? 'Failed to load favorites';
          throw Exception(favoritesErrorMessage.value);
        }
      } else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
      } else {
        throw Exception('Failed to load favorites: ${response.statusCode}');
      }
    } catch (e) {
      favoritesErrorMessage.value = e.toString().replaceAll('Exception: ', '');
      if (availableApartments.isNotEmpty) {
        _showErrorSnackbar('failedToLoadFavorites'.tr);
      }
    } finally {
      isLoadingFavorites.value = false;
    }
  }

  // Update apartment favorite status in available list
  void _updateApartmentFavoriteStatus(int apartmentId, bool isFavorite) {
    final index = availableApartments.indexWhere(
      (apt) => apt.id == apartmentId,
    );
    if (index != -1) {
      final apartment = availableApartments[index];
      availableApartments[index] = apartment.copyWith(isFavorite: isFavorite);
    }
  }

  // Get filtered apartments based on search and filters
  List<Apartment> get filteredApartments {
    var filtered = availableApartments.where((apartment) {
      // Apply favorites filter
      if (filterBy.value == 'favorites' && !apartment.isFavorite) return false;

      // Apply search filter
      if (searchQuery.value.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        return apartment.number.toString().contains(query) ||
            apartment.location.toLowerCase().contains(query) ||
            apartment.description.toLowerCase().contains(query);
      }

      return true;
    }).toList();

    // Apply sorting
    switch (sortBy.value) {
      case 'price_low':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'area_large':
        filtered.sort((a, b) => b.area.compareTo(a.area));
        break;
      case 'rooms':
        filtered.sort((a, b) => b.rooms.compareTo(a.rooms));
        break;
      case 'newest':
      default:
        filtered.sort((a, b) => b.id.compareTo(a.id));
    }

    return filtered;
  }

  // Clear all filters
  void clearFilters() {
    searchQuery.value = '';
    sortBy.value = 'newest';
    filterBy.value = 'all';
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

  // Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([fetchAvailableApartments(), fetchFavorites()]);
  }

  // Check if apartment is favorite
  bool isFavorite(int apartmentId) {
    return favoriteIds.contains(apartmentId);
  }

  // Get apartment by ID
  Apartment? getApartmentById(int id) {
    try {
      return availableApartments.firstWhere((apt) => apt.id == id);
    } catch (e) {
      return null;
    }
  }

  // Book Apartment
  Future<bool> bookApartment({
    required int apartmentId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (endDate.isBefore(startDate)) {
      _showErrorSnackbar('endDateBeforeStart'.tr);
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('${Constants.baseUrl}/user/reservations/book'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          "apartment_id": apartmentId,
          "startTime": startDate
              .toIso8601String()
              .split('T')
              .first, // YYYY-MM-DD
          "endTime": endDate.toIso8601String().split('T').first,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          _showSuccessSnackbar('bookingSuccess'.tr);
          return true;
        } else {
          _showErrorSnackbar(data['message'] ?? 'bookingFailed'.tr);
          return false;
        }
      } else if (response.statusCode == 401) {
        Get.offAllNamed('/login');
        return false;
      } else {
        final data = jsonDecode(response.body);
        _showErrorSnackbar(data['message'] ?? 'serverError'.tr);
        return false;
      }
    } catch (e) {
      _showErrorSnackbar('networkError'.tr);
      return false;
    }
  }
}
