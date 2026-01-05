import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../models/apartment.dart';
import '../controllers/apartment_controller.dart';

// ignore: must_be_immutable
class AvailableApartmentsPage extends StatelessWidget {
  final ApartmentController aptCtrl = Get.put(ApartmentController());
  final RxBool showFilters = false.obs;
  DateTime? startDate;
  DateTime? endDate;
  AvailableApartmentsPage({super.key});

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

          // Filters Section
          Obx(
            () =>
                showFilters.value ? _buildFiltersBar(theme) : const SizedBox(),
          ),

          // Apartments List
          Expanded(child: _buildApartmentsList(theme)),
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
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'availableApartments'.tr,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Iconsax.filter,
                          color: theme.colorScheme.onPrimary,
                          size: 24,
                        ),
                        onPressed: () => showFilters.toggle(),
                        tooltip: 'filter'.tr,
                      ),
                      IconButton(
                        icon: Icon(
                          Iconsax.refresh,
                          color: theme.colorScheme.onPrimary,
                          size: 24,
                        ),
                        onPressed: () => aptCtrl.fetchAvailableApartments(),
                        tooltip: 'refresh'.tr,
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Search Bar
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.onPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  onChanged: (value) => aptCtrl.searchQuery.value = value,
                  decoration: InputDecoration(
                    hintText: 'searchApartments'.tr,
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

  Widget _buildFiltersBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'filter'.tr,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 12),

          // Status Filter
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(theme, 'all'.tr, 'all'),
              _buildFilterChip(theme, 'favoritesOnly'.tr, 'favorites'),
            ],
          ),

          const SizedBox(height: 16),
          Text(
            'sort'.tr,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 12),

          // Sort Options
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSortChip(theme, 'newest'.tr, 'newest'),
                const SizedBox(width: 8),
                _buildSortChip(theme, 'priceLow'.tr, 'price_low'),
                const SizedBox(width: 8),
                _buildSortChip(theme, 'priceHigh'.tr, 'price_high'),
                const SizedBox(width: 8),
                _buildSortChip(theme, 'areaLarge'.tr, 'area_large'),
                const SizedBox(width: 8),
                _buildSortChip(theme, 'moreRooms'.tr, 'rooms'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(ThemeData theme, String label, String value) {
    return Obx(() {
      final isSelected = aptCtrl.filterBy.value == value;
      return GestureDetector(
        onTap: () => aptCtrl.filterBy.value = value,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.dividerColor.withOpacity(0.3),
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSortChip(ThemeData theme, String label, String value) {
    return Obx(() {
      final isSelected = aptCtrl.sortBy.value == value;
      return GestureDetector(
        onTap: () => aptCtrl.sortBy.value = value,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.dividerColor.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 4),
                Icon(
                  Iconsax.tick_circle,
                  size: 14,
                  color: theme.colorScheme.onPrimary,
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _buildApartmentsList(ThemeData theme) {
    return Obx(() {
      if (aptCtrl.isLoading.value && aptCtrl.availableApartments.isEmpty) {
        return _buildLoadingState(theme);
      }

      if (aptCtrl.errorMessage.value.isNotEmpty) {
        return _buildErrorState(theme);
      }

      final filteredApartments = aptCtrl.filteredApartments;

      if (filteredApartments.isEmpty) {
        return _buildEmptyState(theme);
      }

      return RefreshIndicator(
        onRefresh: () async => await aptCtrl.fetchAvailableApartments(),
        color: theme.colorScheme.primary,
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: filteredApartments.length,
          itemBuilder: (context, index) {
            final apt = filteredApartments[index];
            return _buildApartmentCard(theme, apt, index, context);
          },
        ),
      );
    });
  }

  Widget _buildApartmentCard(
    ThemeData theme,
    Apartment apt,
    int index,
    BuildContext context,
  ) {
    return Column(
      children: [
        Container(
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
              // Images Carousel
              if (apt.images.isNotEmpty)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: SizedBox(
                    height: 200,
                    child: Stack(
                      children: [
                        PageView.builder(
                          itemCount: apt.images.length,
                          itemBuilder: (ctx, i) {
                            return Image.network(
                              apt.images[i],
                              width: double.infinity,
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      color: theme.colorScheme.surface,
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          value:
                                              loadingProgress
                                                      .expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                        .cumulativeBytesLoaded /
                                                    loadingProgress
                                                        .expectedTotalBytes!
                                              : null,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    );
                                  },
                              errorBuilder: (_, __, ___) => Container(
                                color: theme.colorScheme.surface,
                                child: Center(
                                  child: Icon(
                                    Iconsax.gallery_remove,
                                    size: 50,
                                    color: theme.colorScheme.onSurface
                                        .withOpacity(0.3),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        // Image Count Indicator
                        if (apt.images.length > 1)
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${index + 1}/${apt.images.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

              // Details Section
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${'apartmentNumber'.tr}${apt.number}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${apt.price} \$/${'month'.tr}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Location
                    Row(
                      children: [
                        Icon(
                          Iconsax.location,
                          size: 16,
                          color: theme.colorScheme.primary.withOpacity(0.7),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            apt.location,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(
                                0.7,
                              ),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Specifications
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSpecItem(
                          theme,
                          Iconsax.rulerpen,
                          '${apt.area} m²',
                          'area'.tr,
                        ),
                        _buildSpecItem(
                          theme,
                          Iconsax.home_2,
                          '${apt.rooms}',
                          'rooms'.tr,
                        ),
                        _buildSpecItem(
                          theme,
                          Iconsax.home,
                          '${apt.bathrooms}',
                          'bathrooms'.tr,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Description
                    if (apt.description.isNotEmpty)
                      Text(
                        apt.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                    const SizedBox(height: 20),

                    // Book Button
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _showBookingDialog(context, theme, apt),
                              icon: const Icon(Iconsax.calendar_1, size: 18),
                              label: Text(
                                'bookNow'.tr,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: theme.colorScheme.onPrimary,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        GestureDetector(
                          onTap: () {
                            if (apt.isFavorite) {
                              aptCtrl.removeFromFavorite(apt.id);
                            } else {
                              aptCtrl.addToFavorite(apt.id);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              apt.isFavorite ? Iconsax.heart5 : Iconsax.heart,
                              size: 20,
                              color: apt.isFavorite ? Colors.red : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecItem(
    ThemeData theme,
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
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

  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.warning_2, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            Text(
              aptCtrl.errorMessage.value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => aptCtrl.fetchAvailableApartments(),
              icon: const Icon(Iconsax.refresh, size: 18),
              label: Text('retry'.tr),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.home,
              size: 80,
              color: theme.colorScheme.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            Text(
              aptCtrl.filterBy.value == 'favorites'
                  ? 'noFavorites'.tr
                  : 'noApartments'.tr,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              aptCtrl.searchQuery.value.isNotEmpty
                  ? 'tryDifferentSearch'.tr
                  : 'checkBackLater'.tr,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingDialog(
    BuildContext context,
    ThemeData theme,
    Apartment apt,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Iconsax.calendar_tick, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Text('bookApartment'.tr, style: theme.textTheme.titleLarge),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${'apartmentNumber'.tr} ${apt.number} - ${apt.location}',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Start Date
            ListTile(
              leading: Icon(Iconsax.calendar, color: theme.colorScheme.primary),
              title: Text(
                startDate == null
                    ? 'selectStartDate'.tr
                    : DateFormat('yyyy-MM-dd').format(startDate!),
              ),
              trailing: const Icon(Iconsax.arrow_right_3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: theme.colorScheme.surface,
              onTap: () async {
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  builder: (context, child) {
                    return Theme(data: Theme.of(context), child: child!);
                  },
                );
                if (picked != null) {
                  startDate = picked;
                  Get.back(); // rebuild dialog
                  _showBookingDialog(
                    context,
                    theme,
                    apt,
                  ); // reopen with updated date
                }
              },
            ),

            const SizedBox(height: 12),

            // End Date
            ListTile(
              leading: Icon(Iconsax.calendar, color: theme.colorScheme.primary),
              title: Text(
                endDate == null
                    ? 'selectEndDate'.tr
                    : DateFormat('yyyy-MM-dd').format(endDate!),
              ),
              trailing: const Icon(Iconsax.arrow_right_3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: theme.colorScheme.surface,
              onTap: () async {
                final picked = await showDatePicker(
                  context: ctx,
                  initialDate: (startDate ?? DateTime.now()).add(
                    const Duration(days: 2),
                  ),
                  firstDate: (startDate ?? DateTime.now()).add(
                    const Duration(days: 1),
                  ),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  builder: (context, child) {
                    return Theme(data: Theme.of(context), child: child!);
                  },
                );
                if (picked != null) {
                  endDate = picked;
                  Get.back();
                  _showBookingDialog(context, theme, apt);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'cancel'.tr,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          ),
          ElevatedButton(
            onPressed: startDate == null || endDate == null
                ? null
                : () async {
                    Get.back(); // close dialog
                    final success = await aptCtrl.bookApartment(
                      apartmentId: apt.id,
                      startDate: startDate!,
                      endDate: endDate!,
                    );
                    if (success) {
                      // Optional: show confirmation screen or refresh
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'confirmBooking'.tr,
              style: TextStyle(color: theme.colorScheme.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
