import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:iconsax/iconsax.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends StatelessWidget {
  final AuthController authCtrl = Get.find();
  final phoneCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final RxBool obscurePassword = true.obs;
  final RxBool rememberMe = false.obs;
  final RxBool isLoading = false.obs;

  LoginPage({super.key});

  void _login() async {
    if (_validateInputs()) {
      isLoading.value = true;
      try {
        await authCtrl.login(phoneCtrl.text.trim(), passCtrl.text);
      } finally {
        isLoading.value = false;
      }
    }
  }

  bool _validateInputs() {
    if (phoneCtrl.text.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'enterPhone'.tr,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (passCtrl.text.isEmpty) {
      Get.snackbar(
        'error'.tr,
        'enterPassword'.tr,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    return true;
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
                    theme.colorScheme.primary.withOpacity(0.15),
                    theme.colorScheme.surface,
                    theme.colorScheme.surface,
                  ]
                : [Colors.blue.shade50, Colors.white, Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button and Theme Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        isRTL ? Iconsax.arrow_right_3 : Iconsax.arrow_left_2,
                        color: theme.colorScheme.onSurface,
                      ),
                      onPressed: () => Get.back(),
                      tooltip: 'back'.tr,
                    ),
                    IconButton(
                      icon: Icon(
                        isDarkMode ? Iconsax.sun_1 : Iconsax.moon,
                        color: theme.colorScheme.primary,
                      ),
                      onPressed: () {
                        final box = GetStorage();
                        ThemeMode themeMode = box.read('theme') == 'dark'
                            ? ThemeMode.dark
                            : ThemeMode.light;
                        Get.changeThemeMode(
                          themeMode == ThemeMode.dark
                              ? ThemeMode.light
                              : ThemeMode.dark,
                        );
                        box.write(
                          'theme',
                          themeMode == ThemeMode.dark ? 'light' : 'dark',
                        );
                      },
                      tooltip: isDarkMode ? 'lightMode'.tr : 'darkMode'.tr,
                    ),
                  ],
                ),

                // Welcome Section
                const SizedBox(height: 20),
                Hero(
                  tag: 'login-hero',
                  child: Material(
                    color: Colors.transparent,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'loginTitle'.tr,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'loginSubtitle'.tr,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.textTheme.bodyLarge?.color
                                ?.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Login Form Card
                Card(
                  elevation: isDarkMode ? 0 : 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  color: theme.cardColor,
                  margin: const EdgeInsets.only(top: 40),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        // Phone Number Field
                        TextFormField(
                          controller: phoneCtrl,
                          decoration: InputDecoration(
                            labelText: 'phoneNumber'.tr,
                            hintText: 'phoneHint'.tr,
                            prefixIcon: Icon(
                              Iconsax.call,
                              color: theme.colorScheme.primary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: theme.dividerColor.withOpacity(0.3),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: theme.dividerColor.withOpacity(0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: theme.colorScheme.primary,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: theme.cardColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          style: theme.textTheme.bodyLarge,
                        ),

                        const SizedBox(height: 24),

                        // Password Field
                        Obx(
                          () => TextFormField(
                            controller: passCtrl,
                            decoration: InputDecoration(
                              labelText: 'password'.tr,
                              prefixIcon: Icon(
                                Iconsax.lock,
                                color: theme.colorScheme.primary,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscurePassword.value
                                      ? Iconsax.eye_slash
                                      : Iconsax.eye,
                                  color: theme.colorScheme.primary.withOpacity(
                                    0.5,
                                  ),
                                ),
                                onPressed: () => obscurePassword.toggle(),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: theme.dividerColor.withOpacity(0.3),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: theme.dividerColor.withOpacity(0.3),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: theme.colorScheme.primary,
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: theme.cardColor,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 18,
                              ),
                            ),
                            obscureText: obscurePassword.value,
                            textInputAction: TextInputAction.done,
                            style: theme.textTheme.bodyLarge,
                            onFieldSubmitted: (_) => _login(),
                          ),
                        ),

                        // Remember Me & Forgot Password
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Obx(
                              () => Row(
                                children: [
                                  Checkbox(
                                    value: rememberMe.value,
                                    onChanged: (value) =>
                                        rememberMe.value = value!,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    activeColor: theme.colorScheme.primary,
                                  ),
                                  Text(
                                    'rememberMe'.tr,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                // TODO: Implement forgot password
                                Get.snackbar(
                                  'comingSoon'.tr,
                                  'forgotPasswordComingSoon'.tr,
                                );
                              },
                              child: Text(
                                'forgotPassword'.tr,
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Login Button
                        const SizedBox(height: 32),
                        Obx(
                          () => SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: isLoading.value ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: theme.colorScheme.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 4,
                                shadowColor: theme.colorScheme.primary
                                    .withOpacity(0.3),
                              ),
                              child: isLoading.value
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: theme.colorScheme.onPrimary,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'loading'.tr,
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                color:
                                                    theme.colorScheme.onPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'loginButton'.tr,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: theme.colorScheme.onPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Register Link
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'noAccount'.tr,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodyMedium?.color
                                ?.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Get.toNamed('/register'),
                          child: Text(
                            'registerHere'.tr,
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Language Switcher
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: TextButton(
                      onPressed: () {
                        Get.defaultDialog(
                          title: 'changeLanguage'.tr,
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const CircleAvatar(child: Text('EN')),
                                title: const Text('English'),
                                onTap: () {
                                  Get.updateLocale(const Locale('en'));
                                  final box = GetStorage();

                                  box.write('language', 'en');

                                  Get.back();
                                },
                              ),
                              ListTile(
                                leading: const CircleAvatar(child: Text('AR')),
                                title: const Text('العربية'),
                                onTap: () {
                                  Get.updateLocale(const Locale('ar'));
                                  final box = GetStorage();

                                  box.write('language', 'ar');
                                  Get.back();
                                },
                              ),
                            ],
                          ),
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.language_square,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            Get.locale?.languageCode == 'ar'
                                ? 'English'
                                : 'العربية',
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
