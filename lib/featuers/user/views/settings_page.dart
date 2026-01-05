import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:untitled2/utils/constants.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends StatelessWidget {
  final SettingsController settingsCtrl = Get.put(SettingsController());

  SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Get.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: theme.colorScheme.primary,
        title: Text(
          'settings'.tr,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        if (settingsCtrl.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = settingsCtrl.user.value ?? {};

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Profile Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: user['image'] != null
                          ? NetworkImage(Constants.baseImageUrl + user['image'])
                          : null,
                      child: user['image'] == null
                          ? Icon(
                              Iconsax.user,
                              size: 40,
                              color: theme.colorScheme.primary,
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            user['phoneNumber'] ?? '',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                user['status'] ?? '',
                                theme,
                              ).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              user['status'] ?? '',
                              style: TextStyle(
                                color: _getStatusColor(
                                  user['status'] ?? '',
                                  theme,
                                ),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Wallet Balance
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: Icon(
                    Iconsax.wallet,
                    color: theme.colorScheme.primary,
                    size: 28,
                  ),
                  title: Text(
                    'walletBalance'.tr,
                    style: theme.textTheme.titleMedium,
                  ),
                  trailing: Text(
                    '${settingsCtrl.walletBalance.value} \$',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Settings List
              _buildSectionTitle('preferences'.tr, theme),

              _buildSwitchTile(
                icon: Iconsax.moon,
                title: 'darkMode'.tr,
                value: isDark,
                onChanged: (val) => settingsCtrl.toggleTheme(val),
              ),

              _buildLanguageTile(theme),

              const SizedBox(height: 24),

              _buildSectionTitle('account'.tr, theme),

              _buildListTile(
                icon: Iconsax.logout,
                title: 'logout'.tr,
                color: Colors.red,
                onTap: () => settingsCtrl.logout(),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SwitchListTile(
        secondary: Icon(
          icon,
          color: Theme.of(Get.context!).colorScheme.primary,
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        value: value,
        onChanged: onChanged,
        activeThumbColor: Theme.of(Get.context!).colorScheme.primary,
      ),
    );
  }

  Widget _buildLanguageTile(ThemeData theme) {
    final currentLang = Get.locale?.languageCode ?? 'en';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(Iconsax.global, color: theme.colorScheme.primary),
        title: Text(
          'language'.tr,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        trailing: DropdownButton<String>(
          value: currentLang,
          underline: const SizedBox(),
          icon: Icon(Iconsax.arrow_down_1, color: theme.colorScheme.primary),
          items: [
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'ar', child: Text('العربية')),
          ],
          onChanged: (val) {
            if (val != null) settingsCtrl.changeLanguage(val);
          },
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: color),
        ),
        trailing: Icon(Iconsax.arrow_right_3, color: color),
        onTap: onTap,
      ),
    );
  }

  Color _getStatusColor(String status, ThemeData theme) {
    switch (status) {
      case 'مقبول':
        return Colors.green;
      case 'معلق':
        return Colors.orange;
      case 'مرفوض':
        return Colors.red;
      default:
        return theme.colorScheme.primary;
    }
  }
}
