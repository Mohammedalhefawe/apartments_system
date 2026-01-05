import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/auth_controller.dart';

class RegisterPage extends StatelessWidget {
  final AuthController authCtrl = Get.find();
  final picker = ImagePicker();

  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  final birthDateCtrl = TextEditingController();

  final RxString imagePath = ''.obs;
  final RxString identityPath = ''.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirm = true.obs;
  final RxBool acceptTerms = false.obs;
  final RxBool isPhoneAvailable = true.obs;
  final RxBool checkingPhone = false.obs;
  final RxString passwordStrength = ''.obs;

  RegisterPage({super.key});

  Future<void> pickImage(bool isIdentity) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: Get.context!,
      backgroundColor: Get.theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'chooseSource'.tr,
                style: Get.theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ListTile(
              leading: Icon(
                Iconsax.camera,
                color: Get.theme.colorScheme.primary,
              ),
              title: Text('camera'.tr),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
            ListTile(
              leading: Icon(
                Iconsax.gallery,
                color: Get.theme.colorScheme.primary,
              ),
              title: Text('gallery'.tr),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
            const Divider(),
            TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ],
        ),
      ),
    );

    if (source != null) {
      final picked = await picker.pickImage(source: source);
      if (picked != null) {
        if (isIdentity) {
          identityPath.value = picked.path;
          Get.snackbar(
            'success'.tr,
            'documentSelected'.tr,
            backgroundColor: Colors.green.shade50,
            colorText: Colors.green,
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          imagePath.value = picked.path;
          Get.snackbar(
            'success'.tr,
            'imageSelected'.tr,
            backgroundColor: Colors.green.shade50,
            colorText: Colors.green,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    }
  }

  void updatePasswordStrength(String password) {
    if (password.length < 6) {
      passwordStrength.value = 'weak';
    } else if (password.length < 10) {
      passwordStrength.value = 'medium';
    } else {
      passwordStrength.value = 'strong';
    }
  }

  Color getPasswordStrengthColor() {
    switch (passwordStrength.value) {
      case 'weak':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'strong':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  bool validateForm() {
    if (firstNameCtrl.text.isEmpty ||
        lastNameCtrl.text.isEmpty ||
        phoneCtrl.text.isEmpty ||
        birthDateCtrl.text.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'Please fill all required fields',
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    if (!isPhoneAvailable.value) {
      Get.snackbar(
        'error'.tr,
        'phoneTaken'.tr,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    if (passCtrl.text.length < 8) {
      Get.snackbar(
        'error'.tr,
        'passwordRequirements'.tr,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    if (passCtrl.text != confirmCtrl.text) {
      Get.snackbar(
        'error'.tr,
        'passwordMatchError'.tr,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    if (imagePath.value.isEmpty || identityPath.value.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'selectImages'.tr,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    if (!acceptTerms.value) {
      Get.snackbar(
        'error'.tr,
        'Please accept terms and conditions',
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
      );
      return false;
    }

    return true;
  }

  void submitRegistration() {
    if (!validateForm()) return;

    authCtrl.register(
      firstName: firstNameCtrl.text,
      lastName: lastNameCtrl.text,
      phoneNumber: phoneCtrl.text,
      password: passCtrl.text,
      passwordConfirmation: confirmCtrl.text,
      birthDate: birthDateCtrl.text,
      imagePath: imagePath.value,
      identityImagePath: identityPath.value,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Get.isDarkMode;
    final theme = Theme.of(context);
    final bool isRTL = Get.locale?.languageCode == 'ar';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [
                    theme.colorScheme.primary.withOpacity(0.05),
                    theme.colorScheme.surface,
                  ]
                : [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Back and Theme
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          isRTL ? Iconsax.arrow_right_3 : Iconsax.arrow_left_2,
                          color: theme.colorScheme.onSurface,
                        ),
                        onPressed: () => Get.back(),
                      ),
                      IconButton(
                        icon: Icon(
                          isDarkMode ? Iconsax.sun_1 : Iconsax.moon,
                          color: theme.colorScheme.primary,
                        ),
                        onPressed: () => authCtrl.toggleTheme(),
                      ),
                    ],
                  ),
                ),

                // Title Section
                Hero(
                  tag: 'register-hero',
                  child: Material(
                    color: Colors.transparent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'register'.tr,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'registerSubtitle'.tr,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.textTheme.bodyLarge?.color
                                ?.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Profile Image Section
                Center(
                  child: Column(
                    children: [
                      Obx(
                        () => GestureDetector(
                          onTap: () => pickImage(false),
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: imagePath.value.isNotEmpty
                                    ? Colors.green
                                    : theme.colorScheme.primary.withOpacity(
                                        0.3,
                                      ),
                                width: 2,
                              ),
                            ),
                            child: imagePath.value.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(50),
                                    child: Image.file(
                                      File(imagePath.value),
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Iconsax.camera,
                                        size: 32,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'add'.tr,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                            ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () => pickImage(false),
                        icon: Icon(
                          Iconsax.camera,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        label: Text(
                          'pickProfileImage'.tr,
                          style: TextStyle(color: theme.colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Personal Information Section
                _buildSectionHeader(
                  theme,
                  Iconsax.profile_circle,
                  'personalInfo'.tr,
                ),
                const SizedBox(height: 16),

                // First & Last Name Row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: firstNameCtrl,
                        decoration: InputDecoration(
                          labelText: 'firstName'.tr,
                          prefixIcon: Icon(
                            Iconsax.user,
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
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: lastNameCtrl,
                        decoration: InputDecoration(
                          labelText: 'lastName'.tr,
                          prefixIcon: Icon(
                            Iconsax.user,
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
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Phone Number
                TextFormField(
                  controller: phoneCtrl,
                  decoration: InputDecoration(
                    labelText: 'phoneNumber'.tr,
                    hintText: 'phoneHint'.tr,
                    prefixIcon: Icon(
                      Iconsax.call,
                      color: theme.colorScheme.primary.withOpacity(0.7),
                    ),
                    suffixIcon: Obx(() {
                      if (checkingPhone.value) {
                        return SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.primary,
                          ),
                        );
                      }
                      if (phoneCtrl.text.isNotEmpty) {
                        return Icon(
                          isPhoneAvailable.value
                              ? Iconsax.tick_circle
                              : Iconsax.close_circle,
                          color: isPhoneAvailable.value
                              ? Colors.green
                              : Colors.red,
                        );
                      }
                      return const SizedBox();
                    }),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: theme.dividerColor.withOpacity(0.3),
                      ),
                    ),
                    filled: true,
                    fillColor: theme.cardColor,
                  ),
                  keyboardType: TextInputType.phone,
                ),

                const SizedBox(height: 16),

                // Birth Date
                TextFormField(
                  controller: birthDateCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'birthDate'.tr,
                    hintText: 'dateFormat'.tr,
                    prefixIcon: Icon(
                      Iconsax.calendar,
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
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().subtract(
                        const Duration(days: 365 * 18),
                      ),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now().subtract(
                        const Duration(days: 365 * 18),
                      ),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: theme.colorScheme.primary,
                              onPrimary: theme.colorScheme.onPrimary,
                              surface: theme.colorScheme.surface,
                              onSurface: theme.colorScheme.onSurface,
                            ),
                            dialogTheme: DialogThemeData(
                              backgroundColor: theme.colorScheme.surface,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (date != null) {
                      birthDateCtrl.text =
                          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                    }
                  },
                ),

                const SizedBox(height: 16),

                // Security Section
                _buildSectionHeader(
                  theme,
                  Iconsax.security_safe,
                  'security'.tr,
                ),
                const SizedBox(height: 16),

                // Password with Strength
                Obx(() {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: passCtrl,
                        onChanged: (value) => updatePasswordStrength(value),
                        decoration: InputDecoration(
                          labelText: 'password'.tr,
                          prefixIcon: Icon(
                            Iconsax.lock,
                            color: theme.colorScheme.primary.withOpacity(0.7),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscurePassword.value
                                  ? Iconsax.eye_slash
                                  : Iconsax.eye,
                              color: theme.colorScheme.primary.withOpacity(0.5),
                            ),
                            onPressed: () => obscurePassword.toggle(),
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
                        obscureText: obscurePassword.value,
                      ),
                      if (passCtrl.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '${'passwordStrength'.tr}: ',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              passwordStrength.value.isNotEmpty
                                  ? passwordStrength.value.tr
                                  : '',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: getPasswordStrengthColor(),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: passCtrl.text.isEmpty
                              ? 0
                              : passCtrl.text.length / 12,
                          backgroundColor: theme.dividerColor.withOpacity(0.3),
                          color: getPasswordStrengthColor(),
                          minHeight: 4,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                    ],
                  );
                }),

                const SizedBox(height: 16),

                // Confirm Password
                Obx(
                  () => TextFormField(
                    controller: confirmCtrl,
                    decoration: InputDecoration(
                      labelText: 'confirmPassword'.tr,
                      prefixIcon: Icon(
                        Iconsax.lock_1,
                        color: theme.colorScheme.primary.withOpacity(0.7),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureConfirm.value
                              ? Iconsax.eye_slash
                              : Iconsax.eye,
                          color: theme.colorScheme.primary.withOpacity(0.5),
                        ),
                        onPressed: () => obscureConfirm.toggle(),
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
                    obscureText: obscureConfirm.value,
                  ),
                ),

                const SizedBox(height: 30),

                // Identity Verification Section
                _buildSectionHeader(
                  theme,
                  Iconsax.document_text,
                  'identityVerification'.tr,
                ),
                const SizedBox(height: 16),

                Obx(
                  () => GestureDetector(
                    onTap: () => pickImage(true),
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: identityPath.value.isNotEmpty
                              ? Colors.green
                              : theme.dividerColor.withOpacity(0.3),
                          width: identityPath.value.isNotEmpty ? 2 : 1,
                        ),
                        color: theme.cardColor,
                      ),
                      child: identityPath.value.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                children: [
                                  Image.file(
                                    File(identityPath.value),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                  Positioned(
                                    bottom: 10,
                                    right: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        'change'.tr,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Iconsax.document_upload,
                                  size: 50,
                                  color: theme.colorScheme.primary.withOpacity(
                                    0.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'pickIdentityImage'.tr,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    'Upload a clear image of your ID card or passport',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withOpacity(0.6),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Obx(
                  () => Text(
                    identityPath.value.isEmpty
                        ? 'notSelected'.tr
                        : '${'identityImage'.tr} (${File(identityPath.value).path.split('/').last})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(height: 24),

                const SizedBox(height: 30),

                // Register Button
                Obx(
                  () => authCtrl.isLoading.value
                      ? Column(
                          children: [
                            CircularProgressIndicator(
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'processing'.tr,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(
                                  0.7,
                                ),
                              ),
                            ),
                          ],
                        )
                      : SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: submitRegistration,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: theme.colorScheme.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 2,
                              shadowColor: theme.colorScheme.primary
                                  .withOpacity(0.3),
                            ),
                            child: Text(
                              'registerButton'.tr,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                ),

                const SizedBox(height: 20),

                // Already have account
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'alreadyHaveAccount'.tr,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Get.toNamed('/login'),
                        child: Text(
                          'loginHere'.tr,
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Language Switcher
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      final box = GetStorage();
                      String lang = box.read('language') ?? 'en';

                      Get.updateLocale(
                        lang == 'ar' ? const Locale('en') : const Locale('ar'),
                      );
                      box.write('language', lang == 'ar' ? 'en' : 'ar');
                    },
                    icon: Icon(
                      Iconsax.language_square,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    label: Text(
                      Get.locale?.languageCode == 'ar' ? 'English' : 'العربية',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, IconData icon, String title) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
