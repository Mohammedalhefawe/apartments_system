import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:untitled2/utils/constants.dart';
import '../controllers/admin_controller.dart';

class AdminDashboardPage extends StatelessWidget {
  final AdminController adminCtrl = Get.put(AdminController());
  final RxString searchQuery = ''.obs;
  final RxString statusFilter = 'all'.obs;
  final RxString sortBy = 'newest'.obs;

  AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Get.isDarkMode;
    final theme = Theme.of(context);
    final isWeb = context.width > 768;

    return Scaffold(
      backgroundColor: isDarkMode
          ? theme.colorScheme.surface
          : Colors.grey.shade50,
      body: Column(
        children: [
          // Custom App Bar
          _buildAppBar(theme, isWeb),

          // Filters Bar
          _buildFiltersBar(theme, isWeb),

          // Main Content
          Expanded(child: _buildMainContent(theme, isWeb)),
        ],
      ),
    );
  }

  Widget _buildAppBar(ThemeData theme, bool isWeb) {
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
          padding: EdgeInsets.symmetric(
            horizontal: isWeb ? 40 : 20,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Get.locale?.languageCode == 'ar'
                          ? Iconsax.arrow_right_3
                          : Iconsax.arrow_left_2,
                      color: theme.colorScheme.onPrimary,
                      size: 24,
                    ),
                    onPressed: () => Get.back(),
                  ),
                  Text(
                    'adminDashboard'.tr,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Iconsax.refresh,
                      color: theme.colorScheme.onPrimary,
                      size: 24,
                    ),
                    onPressed: () => _refreshData(),
                    tooltip: 'refresh'.tr,
                  ),
                ],
              ),

              if (!isWeb) const SizedBox(height: 16),

              // Search Bar
              Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  onChanged: (value) => searchQuery.value = value,
                  decoration: InputDecoration(
                    hintText: 'search'.tr,
                    hintStyle: TextStyle(
                      color: theme.colorScheme.onPrimary.withOpacity(0.7),
                    ),
                    prefixIcon: Icon(
                      Iconsax.search_normal,
                      color: theme.colorScheme.onPrimary.withOpacity(0.7),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  style: TextStyle(color: theme.colorScheme.onPrimary),
                  cursorColor: theme.colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFiltersBar(ThemeData theme, bool isWeb) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isWeb ? 40 : 20, vertical: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          // Tab Buttons
          Expanded(
            child: Row(
              children: [
                _buildTabButton(theme, 0, 'users'.tr),
                const SizedBox(width: 12),
                _buildTabButton(theme, 1, 'owners'.tr),
              ],
            ),
          ),

          if (isWeb) const SizedBox(width: 24),

          // Filters (Web only)
          if (isWeb)
            Row(
              children: [
                // Status Filter
                Container(
                  width: 200,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.dividerColor.withOpacity(0.3),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: Obx(
                      () => DropdownButton<String>(
                        value: statusFilter.value,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem(value: 'all', child: Text('all'.tr)),
                          DropdownMenuItem(
                            value: 'pending',
                            child: Text('pendingOnly'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'approved',
                            child: Text('approvedOnly'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'rejected',
                            child: Text('rejectedOnly'.tr),
                          ),
                        ],
                        onChanged: (value) => statusFilter.value = value!,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Sort By
                Container(
                  width: 200,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.dividerColor.withOpacity(0.3),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: Obx(
                      () => DropdownButton<String>(
                        value: sortBy.value,
                        isExpanded: true,
                        items: [
                          DropdownMenuItem(
                            value: 'newest',
                            child: Text('newest'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'oldest',
                            child: Text('oldest'.tr),
                          ),
                          DropdownMenuItem(
                            value: 'name',
                            child: Text('name'.tr),
                          ),
                        ],
                        onChanged: (value) => sortBy.value = value!,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTabButton(ThemeData theme, int index, String label) {
    return Obx(() {
      final isActive = adminCtrl.currentTab.value == index;
      return GestureDetector(
        onTap: () {
          adminCtrl.currentTab.value = index;
          if (index == 1) adminCtrl.fetchOwners();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: isActive
                ? theme.colorScheme.primary.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.dividerColor.withOpacity(0.3),
              width: isActive ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                index == 0 ? Iconsax.profile_2user : Iconsax.profile_circle,
                size: 20,
                color: isActive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isActive
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withOpacity(0.7),
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildMainContent(ThemeData theme, bool isWeb) {
    return Obx(() {
      final currentList = adminCtrl.currentTab.value == 0
          ? adminCtrl.users
          : adminCtrl.owners;
      final type = adminCtrl.currentTab.value == 0 ? 'user' : 'owner';

      if (adminCtrl.isLoading.value && currentList.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'loading'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        );
      }

      if (currentList.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Iconsax.people,
                size: 80,
                color: theme.colorScheme.primary.withOpacity(0.3),
              ),
              const SizedBox(height: 20),
              Text(
                type == 'user' ? 'noUsers'.tr : 'noOwners'.tr,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        );
      }

      // Filter and sort
      List<AdminUser> filteredList = currentList.where((user) {
        // Search filter
        if (searchQuery.value.isNotEmpty) {
          final query = searchQuery.value.toLowerCase();
          return user.firstName.toLowerCase().contains(query) ||
              user.lastName.toLowerCase().contains(query) ||
              user.phoneNumber.contains(query);
        }

        // Status filter
        if (statusFilter.value != 'all') {
          final statusMap = {
            'pending': 'معلق',
            'approved': 'مقبول',
            'rejected': 'مرفوض',
          };
          return user.status == statusMap[statusFilter.value];
        }
        return true;
      }).toList();

      // Sort
      filteredList.sort((a, b) {
        switch (sortBy.value) {
          case 'newest':
            return b.createdAt.compareTo(a.createdAt);
          case 'oldest':
            return a.createdAt.compareTo(b.createdAt);
          case 'name':
            return '${a.firstName} ${a.lastName}'.compareTo(
              '${b.firstName} ${b.lastName}',
            );
          default:
            return 0;
        }
      });

      if (isWeb) {
        return _buildWebTable(theme, filteredList, type);
      } else {
        return _buildMobileList(theme, filteredList, type);
      }
    });
  }

  Widget _buildWebTable(ThemeData theme, List<AdminUser> list, String type) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Table Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: theme.dividerColor.withOpacity(0.3),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'name'.tr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'phone'.tr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'status'.tr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'actions'.tr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Table Rows
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final user = list[index];
                  return _buildTableRow(theme, user, type, index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableRow(
    ThemeData theme,
    AdminUser user,
    String type,
    int index,
  ) {
    final statusColor = _getStatusColor(user.status);
    final isPending = user.status == "معلق";

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          // User Info
          Expanded(
            flex: 2,
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: user.image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: Image.network(
                            Constants.baseImageUrl + user.image!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Center(
                          child: Icon(
                            Iconsax.user,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${user.firstName} ${user.lastName}",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Phone
          Expanded(
            child: Text(user.phoneNumber, style: theme.textTheme.bodyMedium),
          ),

          // Status
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                user.status,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // Actions
          Expanded(
            child: Row(
              children: [
                // View Details Button
                IconButton(
                  icon: Icon(
                    Iconsax.eye,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  onPressed: () => _showUserDetails(theme, user, type),
                  tooltip: 'viewDetails'.tr,
                ),

                // Action Buttons
                if (isPending) ...[
                  IconButton(
                    icon: Icon(
                      Iconsax.tick_circle,
                      size: 20,
                      color: Colors.green,
                    ),
                    onPressed: () =>
                        adminCtrl.updateStatus(user.id, type, "مقبول"),
                    tooltip: 'accept'.tr,
                  ),
                  IconButton(
                    icon: Icon(
                      Iconsax.close_circle,
                      size: 20,
                      color: Colors.red,
                    ),
                    onPressed: () =>
                        adminCtrl.updateStatus(user.id, type, "مرفوض"),
                    tooltip: 'reject'.tr,
                  ),
                ],

                // Add Balance (for users only)
                if (type == 'user')
                  IconButton(
                    icon: Icon(
                      Iconsax.wallet_add,
                      size: 20,
                      color: Colors.blue,
                    ),
                    onPressed: () => _showAddBalanceDialog(theme, user.id),
                    tooltip: 'addBalance'.tr,
                  ),

                // Delete Button
                IconButton(
                  icon: Icon(
                    Iconsax.trash,
                    size: 20,
                    color: theme.colorScheme.error,
                  ),
                  onPressed: () => adminCtrl.delete(user.id, type),
                  tooltip: 'delete'.tr,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList(ThemeData theme, List<AdminUser> list, String type) {
    return RefreshIndicator(
      onRefresh: () async => _refreshData(),
      color: theme.colorScheme.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final user = list[index];
          return _buildMobileCard(theme, user, type, index);
        },
      ),
    );
  }

  Widget _buildMobileCard(
    ThemeData theme,
    AdminUser user,
    String type,
    int index,
  ) {
    final statusColor = _getStatusColor(user.status);
    final isPending = user.status == "معلق";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // User Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.primary.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: user.image != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: Image.network(
                            Constants.baseImageUrl + user.image!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                  color: theme.colorScheme.primary,
                                  strokeWidth: 2,
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) => Center(
                              child: Icon(
                                Iconsax.user,
                                size: 30,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Iconsax.user,
                            size: 30,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                ),

                const SizedBox(width: 16),

                // User Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${user.firstName} ${user.lastName}",
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.phoneNumber,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user.status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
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

          // Identity Image (if exists)
          if (user.identityImage != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'identityImage'.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.dividerColor.withOpacity(0.3),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        Constants.baseImageUrl + user.identityImage!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                              color: theme.colorScheme.primary,
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => Center(
                          child: Icon(
                            Iconsax.document,
                            size: 40,
                            color: theme.colorScheme.onSurface.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                if (isPending) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          adminCtrl.updateStatus(user.id, type, "مقبول"),
                      icon: Icon(Iconsax.tick_circle, size: 18),
                      label: Text('accept'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          adminCtrl.updateStatus(user.id, type, "مرفوض"),
                      icon: Icon(Iconsax.close_circle, size: 18),
                      label: Text('reject'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showUserDetails(theme, user, type),
                      icon: Icon(Iconsax.eye, size: 18),
                      label: Text('viewDetails'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],

                const SizedBox(width: 12),

                // Add Balance (for users only)
                if (type == 'user')
                  IconButton(
                    onPressed: () => _showAddBalanceDialog(theme, user.id),
                    icon: Icon(
                      Iconsax.wallet_add,
                      color: Colors.blue,
                      size: 24,
                    ),
                    tooltip: 'addBalance'.tr,
                  ),

                // Delete Button
                IconButton(
                  onPressed: () => adminCtrl.delete(user.id, type),
                  icon: Icon(
                    Iconsax.trash,
                    color: theme.colorScheme.error,
                    size: 24,
                  ),
                  tooltip: 'delete'.tr,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "مقبول":
        return Colors.green;
      case "مرفوض":
        return Colors.red;
      case "معلق":
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _refreshData() {
    if (adminCtrl.currentTab.value == 0) {
      adminCtrl.fetchUsers();
    } else {
      adminCtrl.fetchOwners();
    }
  }

  void _showUserDetails(ThemeData theme, AdminUser user, String type) {
    Get.dialog(
      AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(Iconsax.user, color: theme.colorScheme.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "${user.firstName} ${user.lastName}",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${'phone'.tr}: ${user.phoneNumber}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${'status'.tr}: ${user.status}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: _getStatusColor(user.status),
                fontWeight: FontWeight.w600,
              ),
            ),

            if (user.identityImage != null) ...[
              const SizedBox(height: 16),
              Text(
                'identityImage'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.dividerColor.withOpacity(0.3),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    Constants.baseImageUrl + user.identityImage!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
        ],
      ),
    );
  }

  void _showAddBalanceDialog(ThemeData theme, int userId) {
    final amountCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Iconsax.wallet_add, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Text(
              'addBalance'.tr,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: TextField(
          controller: amountCtrl,
          decoration: InputDecoration(
            hintText: 'enterAmount'.tr,
            prefixIcon: Icon(Iconsax.dollar_circle),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountCtrl.text);
              if (amount != null && amount > 0) {
                adminCtrl.addBalance(userId, amount);
                Get.back();
              } else {
                Get.snackbar(
                  'error'.tr,
                  'Please enter a valid amount',
                  backgroundColor: Colors.red.shade50,
                  colorText: Colors.red,
                );
              }
            },
            child: Text('add'.tr),
          ),
        ],
      ),
    );
  }
}
