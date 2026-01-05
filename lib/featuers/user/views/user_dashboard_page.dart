import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/featuers/user/views/available_apartments_page.dart';
import 'package:untitled2/featuers/user/views/favorites_page.dart';
import 'package:untitled2/featuers/user/views/reservations_page.dart';
import 'package:untitled2/featuers/user/views/settings_page.dart';

class UserDashboardPage extends StatelessWidget {
  const UserDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Current index for bottom nav
    final RxInt currentIndex = 0.obs;

    final List<Widget> pages = [
      AvailableApartmentsPage(),
      FavoritesPage(),
      ReservationsPage(),
      SettingsPage(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(index: currentIndex.value, children: pages),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex.value,
          onTap: (index) => currentIndex.value = index,
          selectedItemColor: Theme.of(context).colorScheme.primary,

          unselectedItemColor: Colors.grey,
          items: [
            // In User Dashboard
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'availableApartments'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite),
              label: 'myFavorites'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark),
              label: 'myReservations'.tr,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'settings'.tr,
            ),
          ],
        ),
      ),
    );
  }
}
