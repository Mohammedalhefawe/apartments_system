import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../controllers/auth_controller.dart';
import '../../../models/user_role.dart';

class RoleSelectionPage extends StatelessWidget {
  final AuthController authCtrl = Get.find();

  RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Get.isDarkMode;
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDarkMode
                ? [
                    theme.colorScheme.primary.withOpacity(0.1),
                    theme.colorScheme.surface,
                    theme.colorScheme.surface,
                  ]
                : [Colors.blue.shade50, Colors.white, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Theme Toggle Button
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: Icon(
                      isDarkMode ? Icons.light_mode : Icons.dark_mode,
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
                    tooltip: isDarkMode
                        ? 'Switch to Light Mode'
                        : 'Switch to Dark Mode',
                  ),
                ),

                // Welcome Section
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // App Logo/Icon
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.colorScheme.primary.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.account_circle_rounded,
                          size: 60,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Welcome Text
                      Text(
                        'welcome'.tr,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'chooseRole'.tr,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.textTheme.bodyLarge?.color?.withOpacity(
                            0.7,
                          ),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),

                      // Role Selection Cards
                      Row(
                        children: [
                          // User Role Card
                          Expanded(
                            child: _RoleCard(
                              title: 'User',
                              subtitle: 'userDescription'.tr,
                              icon: Icons.person,
                              gradient: isDarkMode
                                  ? LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.blue.shade800.withOpacity(0.8),
                                        Colors.blue.shade600.withOpacity(0.6),
                                      ],
                                    )
                                  : LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.blue.shade50,
                                        Colors.blue.shade100,
                                      ],
                                    ),
                              borderColor: Colors.blue,
                              onTap: () {
                                _handleRoleSelection(UserRole.user);
                              },
                            ),
                          ),
                          const SizedBox(width: 20),

                          // Owner Role Card
                          Expanded(
                            child: _RoleCard(
                              title: 'Owner',
                              subtitle: 'ownerDescription'.tr,
                              icon: Icons.abc,
                              gradient: isDarkMode
                                  ? LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.orange.shade800.withOpacity(0.8),
                                        Colors.orange.shade600.withOpacity(0.6),
                                      ],
                                    )
                                  : LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.orange.shade50,
                                        Colors.orange.shade100,
                                      ],
                                    ),
                              borderColor: Colors.orange,
                              onTap: () {
                                _handleRoleSelection(UserRole.owner);
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      InkWell(
                        onTap: () {
                          _handleRoleSelection(UserRole.admin);
                        },
                        child: Text(
                          "LoginAsAdmin".tr,
                          style: Get.theme.textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),

                // Footer
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    '© 2026 Your App. All rights reserved.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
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

  void _handleRoleSelection(UserRole role) {
    // Show loading animation
    Get.dialog(
      Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Get.theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Get.theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'Setting up for ${role.name}...',
                style: Get.theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    // Delay for smooth animation
    Future.delayed(const Duration(milliseconds: 800), () {
      authCtrl.setRole(role);
      Get.back(); // Close loading dialog
      Get.toNamed('/login');
    });
  }
}

// Custom Role Card Widget
class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final Color borderColor;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: borderColor.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon Container
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: borderColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: borderColor.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Icon(icon, size: 36, color: borderColor),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: borderColor,
                ),
              ),
              const SizedBox(height: 8),

              // Description
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.color?.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Arrow Icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: borderColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: borderColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
