import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:untitled2/models/reservation.dart';
import '../controllers/reservation_controller.dart';

class ReservationsPage extends StatelessWidget {
  final ReservationController resCtrl = Get.put(ReservationController());

  ReservationsPage({super.key});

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

          // Tabs
          _buildTabs(theme),

          // Reservations List
          Expanded(child: _buildReservationsList(theme)),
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
                    'myReservations'.tr,
                    style: theme.textTheme.titleLarge?.copyWith(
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
                    onPressed: () => resCtrl.fetchAllReservations(),
                    tooltip: 'refresh'.tr,
                  ),
                ],
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(color: theme.dividerColor.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          _buildTabButton(theme, 0, Iconsax.clock, 'pending'.tr),
          const SizedBox(width: 12),
          _buildTabButton(theme, 1, Iconsax.tick_circle, 'accepted'.tr),
          const SizedBox(width: 12),
          _buildTabButton(theme, 2, Iconsax.calendar_tick, 'past'.tr),
          const SizedBox(width: 12),
          _buildTabButton(theme, 3, Iconsax.close_circle, 'cancelled'.tr),
        ],
      ),
    );
  }

  Widget _buildTabButton(
    ThemeData theme,
    int index,
    IconData icon,
    String label,
  ) {
    return Obx(() {
      final isActive = resCtrl.currentTabIndex.value == index;
      return Expanded(
        child: GestureDetector(
          onTap: () => resCtrl.changeTab(index),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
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
            child: Column(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isActive
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withOpacity(0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface.withOpacity(0.7),
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildReservationsList(ThemeData theme) {
    return Obx(() {
      final reservations = resCtrl.currentReservations;

      if (resCtrl.isLoading.value && reservations.isEmpty) {
        return _buildLoadingState(theme);
      }

      if (reservations.isEmpty) {
        return _buildEmptyState(theme);
      }

      return RefreshIndicator(
        onRefresh: () async => await resCtrl.fetchAllReservations(),
        color: theme.colorScheme.primary,
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: reservations.length,
          itemBuilder: (context, index) {
            final res = reservations[index];
            return _buildReservationCard(theme, res, index);
          },
        ),
      );
    });
  }

  Widget _buildReservationCard(ThemeData theme, Reservation res, int index) {
    final canCancel = res.isPending;
    final canRate = res.isAccepted;
    final daysBetween = res.endTime.difference(res.startTime).inDays;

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
      child: // Details
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Apartment Info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${'apartmentNumber'.tr}${res.apartment.number}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${res.totalPrice} \$',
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
                    res.apartment.location,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Duration
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Text(
                        'from'.tr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                      Text(
                        DateFormat('dd MMM yyyy').format(res.startTime),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  Column(
                    children: [
                      Text(
                        'nights'.tr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                      Text(
                        '$daysBetween',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  Column(
                    children: [
                      Text(
                        'to'.tr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                      Text(
                        DateFormat('dd MMM yyyy').format(res.endTime),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Apartment Specs
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSpecItem(
                  theme,
                  Iconsax.home_2,
                  '${res.apartment.rooms}',
                  'rooms'.tr,
                ),
                _buildSpecItem(
                  theme,
                  Iconsax.home,
                  '${res.apartment.bathrooms}',
                  'bathrooms'.tr,
                ),
                _buildSpecItem(
                  theme,
                  Iconsax.rulerpen,
                  '${res.apartment.area} m²',
                  'area'.tr,
                ),
                _buildSpecItem(
                  theme,
                  Iconsax.wallet_money,
                  '${res.totalPrice} \$',
                  'total'.tr,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Action Buttons
            Row(
              children: [
                if (canCancel) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showCancelDialog(
                        res.id,
                        res.apartment.number.toString(),
                      ),
                      icon: const Icon(Iconsax.close_circle, size: 18),
                      label: Text('cancel'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                if (canRate) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showRatingDialog(
                        res.apartmentId,
                        res.apartment.number.toString(),
                      ),
                      icon: const Icon(Iconsax.star1, size: 18),
                      label: Text('rate'.tr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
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
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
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
        const SizedBox(height: 4),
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
            'loadingReservations'.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    final currentTab = resCtrl.currentTabIndex.value;
    String title = 'noReservations'.tr;
    String message = 'makeFirstReservation'.tr;

    switch (currentTab) {
      case 0: // Pending
        title = 'noPendingReservations'.tr;
        message = 'noPendingReservationsMessage'.tr;
        break;
      case 1: // Accepted
        title = 'noAcceptedReservations'.tr;
        message = 'noAcceptedReservationsMessage'.tr;
        break;
      case 2: // Past
        title = 'noPastReservations'.tr;
        message = 'noPastReservationsMessage'.tr;
        break;
      case 3: // Cancelled
        title = 'noCancelledReservations'.tr;
        message = 'noCancelledReservationsMessage'.tr;
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.ticket,
              size: 80,
              color: theme.colorScheme.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelDialog(int reservationId, String apartmentNumber) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Get.theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Iconsax.warning_2, color: Colors.orange, size: 24),
            const SizedBox(width: 12),
            Text(
              'confirmCancel'.tr,
              style: Get.theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${'cancelReservationMessage'.tr}\n'),
            Text(
              '${'apartmentNumber'.tr}$apartmentNumber',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('no'.tr)),
          ElevatedButton(
            onPressed: () {
              Get.back();
              resCtrl.cancelReservation(reservationId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('yesCancel'.tr),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog(int apartmentId, String apartmentNumber) {
    final RxInt rating = 5.obs;
    final commentCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        backgroundColor: Get.theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Iconsax.star1, color: Colors.amber, size: 24),
            const SizedBox(width: 12),
            Text(
              'rateApartment'.tr,
              style: Get.theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${'apartmentNumber'.tr}$apartmentNumber'),
            const SizedBox(height: 4),
            Text(
              'howWasExperience'.tr,
              style: Get.theme.textTheme.bodySmall?.copyWith(
                color: Get.theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),

            const SizedBox(height: 16),

            // Star Rating
            Center(
              child: Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    return IconButton(
                      icon: Icon(
                        i < rating.value ? Iconsax.star1 : Iconsax.star,
                        color: Colors.amber,
                        size: 36,
                      ),
                      onPressed: () => rating.value = i + 1,
                    );
                  }),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Center(
              child: Obx(
                () => Text(
                  '${rating.value}.0 ${'stars'.tr}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Comment
            TextField(
              controller: commentCtrl,
              decoration: InputDecoration(
                hintText: 'writeComment'.tr,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Get.theme.dividerColor.withOpacity(0.3),
                  ),
                ),
                filled: true,
                fillColor: Get.theme.cardColor,
                contentPadding: const EdgeInsets.all(16),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () {
              Get.back();
              resCtrl.rateApartment(
                apartmentId: apartmentId,
                rating: rating.value,
                comment: commentCtrl.text.trim().isEmpty
                    ? "No comment"
                    : commentCtrl.text,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('submitReview'.tr),
          ),
        ],
      ),
    );
  }
}
