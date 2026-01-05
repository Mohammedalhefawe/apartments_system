import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/apartment_controller.dart';

class AddApartmentOwnerPage extends StatelessWidget {
  final ApartmentController aptCtrl = Get.find();
  final picker = ImagePicker();

  final numberCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final roomsCtrl = TextEditingController();
  final bathroomsCtrl = TextEditingController();

  AddApartmentOwnerPage({super.key});

  Future<void> pickImages() async {
    final pickedFiles = await picker.pickMultiImage(
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (pickedFiles.isNotEmpty) {
      final currentCount = aptCtrl.selectedImages.length;
      final newCount = currentCount + pickedFiles.length;

      if (newCount > 10) {
        Get.snackbar(
          'warning'.tr,
          'maxImages'.tr,
          backgroundColor: Colors.orange.shade50,
          colorText: Colors.orange,
        );
        // Take only first few images to reach max 10
        final remaining = 10 - currentCount;
        if (remaining > 0) {
          aptCtrl.selectedImages.addAll(
            pickedFiles.take(remaining).map((e) => e.path),
          );
        }
      } else {
        aptCtrl.selectedImages.addAll(pickedFiles.map((e) => e.path));
      }
    }
  }

  void removeImage(int index) {
    aptCtrl.selectedImages.removeAt(index);
  }

  bool validateForm() {
    if (locationCtrl.text.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'Please enter location',
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    if (priceCtrl.text.isEmpty || int.tryParse(priceCtrl.text) == null) {
      Get.snackbar(
        'error'.tr,
        'Please enter valid price',
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    if (aptCtrl.selectedImages.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'Please select at least one image',
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    return true;
  }

  void submitForm() {
    if (!validateForm()) return;

    aptCtrl.addApartment(
      number: numberCtrl.text,
      location: locationCtrl.text,
      price: int.tryParse(priceCtrl.text) ?? 0,
      area: int.tryParse(areaCtrl.text) ?? 0,
      rooms: int.tryParse(roomsCtrl.text) ?? 1,
      bathrooms: int.tryParse(bathroomsCtrl.text) ?? 1,
      description: descCtrl.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Get.isDarkMode;
    final theme = Theme.of(context);
    final bool isRTL = Get.locale?.languageCode == 'ar';

    return Scaffold(
      backgroundColor: isDarkMode
          ? theme.colorScheme.surface
          : Colors.grey.shade50,
      body: Column(
        children: [
          // Custom App Bar
          _buildAppBar(theme, isRTL),

          // Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                      'addApartment'.tr,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),

                  // Form Fields
                  _buildFormFields(theme),

                  const SizedBox(height: 30),

                  // Images Section
                  _buildImagesSection(theme),

                  const SizedBox(height: 40),

                  // Submit Button
                  _buildSubmitButton(theme),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(ThemeData theme, bool isRTL) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  isRTL ? Iconsax.arrow_right_3 : Iconsax.arrow_left_2,
                  color: theme.colorScheme.onPrimary,
                  size: 24,
                ),
                onPressed: () => Get.back(),
              ),
              Text(
                'addApartment'.tr,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 48), // For balance
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormFields(ThemeData theme) {
    return Column(
      children: [
        // Location
        TextFormField(
          controller: locationCtrl,
          decoration: InputDecoration(
            labelText: 'location'.tr,
            hintText: 'locationHint'.tr,
            prefixIcon: Icon(
              Iconsax.location,
              color: theme.colorScheme.primary.withOpacity(0.7),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.dividerColor.withOpacity(0.3),
              ),
            ),
            filled: true,
            fillColor: theme.cardColor,
          ),
        ),

        const SizedBox(height: 16),
        // Row: Area & Rooms
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: areaCtrl,
                decoration: InputDecoration(
                  labelText: 'area'.tr,
                  hintText: 'areaHint'.tr,
                  prefixIcon: Icon(
                    Iconsax.rulerpen,
                    color: theme.colorScheme.primary.withOpacity(0.7),
                  ),
                  suffixText: 'm²',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: theme.dividerColor.withOpacity(0.3),
                    ),
                  ),
                  filled: true,
                  fillColor: theme.cardColor,
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: roomsCtrl,
                decoration: InputDecoration(
                  labelText: 'rooms'.tr,
                  hintText: 'roomsHint'.tr,
                  prefixIcon: Icon(
                    Iconsax.home_2,
                    color: theme.colorScheme.primary.withOpacity(0.7),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: theme.dividerColor.withOpacity(0.3),
                    ),
                  ),
                  filled: true,
                  fillColor: theme.cardColor,
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Row: Apartment Number & Price
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: bathroomsCtrl,
                decoration: InputDecoration(
                  labelText: 'bathrooms'.tr,
                  hintText: 'bathroomsHint'.tr,
                  prefixIcon: Icon(
                    Iconsax.home1,
                    color: theme.colorScheme.primary.withOpacity(0.7),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: theme.dividerColor.withOpacity(0.3),
                    ),
                  ),
                  filled: true,
                  fillColor: theme.cardColor,
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: priceCtrl,
                decoration: InputDecoration(
                  labelText: 'price'.tr,
                  hintText: 'priceHint'.tr,
                  prefixIcon: Icon(
                    Iconsax.dollar_circle,
                    color: theme.colorScheme.primary.withOpacity(0.7),
                  ),
                  suffixText: '\$',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: theme.dividerColor.withOpacity(0.3),
                    ),
                  ),
                  filled: true,
                  fillColor: theme.cardColor,
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Description
        TextFormField(
          controller: descCtrl,
          decoration: InputDecoration(
            labelText: 'description'.tr,
            hintText: 'descriptionHint'.tr,
            prefixIcon: Icon(
              Iconsax.note_text,
              color: theme.colorScheme.primary.withOpacity(0.7),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.dividerColor.withOpacity(0.3),
              ),
            ),
            filled: true,
            fillColor: theme.cardColor,
          ),
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildImagesSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'selectImages'.tr,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
            Obx(
              () => Text(
                '${aptCtrl.selectedImages.length}/10',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Images Grid
        Obx(
          () => aptCtrl.selectedImages.isEmpty
              ? _buildEmptyImagesState(theme)
              : _buildImagesGrid(theme),
        ),

        const SizedBox(height: 16),

        // Add Images Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: pickImages,
            icon: const Icon(Iconsax.gallery_add),
            label: Text('addImages'.tr),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              foregroundColor: theme.colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyImagesState(ThemeData theme) {
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Iconsax.gallery,
            size: 48,
            color: theme.colorScheme.primary.withOpacity(0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'noImagesSelected'.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'maxImages'.tr,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagesGrid(ThemeData theme) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: aptCtrl.selectedImages.length,
      itemBuilder: (context, index) {
        return _buildImageItem(theme, index);
      },
    );
  }

  Widget _buildImageItem(ThemeData theme, int index) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(aptCtrl.selectedImages[index]),
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: theme.colorScheme.surface,
                child: Center(
                  child: Icon(
                    Iconsax.gallery_remove,
                    color: theme.colorScheme.onSurface.withOpacity(0.3),
                  ),
                ),
              );
            },
          ),
        ),

        // Remove Button
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => removeImage(index),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(Iconsax.close_circle, size: 20, color: Colors.white),
            ),
          ),
        ),

        // Image Number
        Positioned(
          bottom: 4,
          left: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(ThemeData theme) {
    return Obx(
      () => aptCtrl.isLoading.value
          ? Column(
              children: [
                CircularProgressIndicator(color: theme.colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  'uploading'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            )
          : SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                  shadowColor: theme.colorScheme.primary.withOpacity(0.3),
                ),
                child: Text(
                  'addApartmentButton'.tr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
    );
  }
}
