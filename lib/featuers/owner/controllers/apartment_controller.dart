import 'dart:convert';
import 'dart:math';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:untitled2/featuers/auth/controllers/auth_controller.dart';
import 'package:untitled2/models/apartment.dart';
import 'package:untitled2/utils/constants.dart';

class ApartmentController extends GetxController {
  var isLoading = false.obs;
  var apartments = <Apartment>[].obs;
  var selectedImages = <String>[].obs; // paths of selected images

  // Assume token is stored in AuthController or GetStorage
  // For this example, we'll pass token or use a getter
  String get token => Get.find<AuthController>().token.value;

  // Fetch Owner's Apartments
  Future<void> fetchApartments() async {
    try {
      isLoading(true);

      final response = await http.get(
        Uri.parse('${Constants.baseUrl}/owner/apartments'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> aptList = data['apartments'];
          apartments.value = aptList
              .map((json) => Apartment.fromJson(json))
              .toList();
        }
      } else {
        Get.snackbar("Error", "Failed to load apartments");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading(false);
    }
  }

  // Add New Apartment
  Future<void> addApartment({
    required String number,
    required String location,
    required int price,
    required int area,
    required String description,
    required int rooms,
    required int bathrooms,
  }) async {
    if (selectedImages.isEmpty) {
      Get.snackbar("Error", "Please select at least one image");
      return;
    }

    try {
      isLoading(true);

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${Constants.baseUrl}/owner/apartments/add'),
      );

      request.headers.addAll({'Authorization': 'Bearer $token'});

      // Text fields
      request.fields['number'] = Random().nextInt(200000).toString();
      request.fields['location'] = location;
      request.fields['price'] = price.toString();
      request.fields['area'] = area.toString();
      request.fields['description'] = description;
      request.fields['rooms'] = rooms.toString();
      request.fields['bathrooms'] = bathrooms.toString();

      // Multiple images as images[]
      for (String path in selectedImages) {
        request.files.add(await http.MultipartFile.fromPath('images[]', path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "Apartment added successfully!");
        selectedImages.clear();
        Get.back(); // go back to list
        fetchApartments(); // refresh list
      } else {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Failed to add apartment');
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading(false);
    }
  }

  @override
  void onInit() {
    fetchApartments();
    super.onInit();
  }
}
