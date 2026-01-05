import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/featuers/owner/views/settings_page.dart'
    show SettingsPage;
import 'apartments_owner_page.dart';
import 'reservations_owner_page.dart';

class OwnerDashboardPage extends StatelessWidget {
  const OwnerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Current index for bottom nav
    final RxInt currentIndex = 0.obs;

    final List<Widget> pages = [
      ApartmentsOwnerPage(),
      ReservationsOwnerPage(),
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
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'myApartments'.tr,
            ),

            BottomNavigationBarItem(
              icon: Icon(Icons.book_online),
              label: 'reservations'.tr,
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
