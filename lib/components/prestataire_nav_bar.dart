import 'package:flutter/material.dart';

import '../Pages/PrestataireMissionsPage.dart';
import '../Pages/PrestataireResidencesPage.dart';
import '../Pages/PrestataireSchedulePage.dart';
import '../Pages/PrestataireMessagesPage.dart';
import '../Pages/PrestataireSettingsPage.dart';

class PrestataireNavBar extends StatelessWidget {
  const PrestataireNavBar({super.key, required this.currentIndex});

  final int currentIndex;

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    Widget page;
    switch (index) {
      case 0:
        page = const PrestataireMissionsPage();
        break;
      case 1:
        page = const PrestataireResidencesPage();
        break;
      case 2:
        page = const PrestataireSchedulePage();
        break;
      case 3:
        page = const PrestataireMessagesPage();
        break;
      case 4:
        page = const PrestataireSettingsPage();
        break;
      default:
        page = const PrestataireMissionsPage();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: const Color(0xFF667EEA),
            unselectedItemColor: const Color(0xFF94A3B8),
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
            currentIndex: currentIndex,
            onTap: (index) => _onItemTapped(context, index),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.assignment_outlined),
                activeIcon: Icon(Icons.assignment),
                label: 'Missions',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.location_city_outlined),
                activeIcon: Icon(Icons.location_city),
                label: 'Résidences',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_month_outlined),
                activeIcon: Icon(Icons.calendar_month),
                label: 'Planning',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.message_outlined),
                activeIcon: Icon(Icons.message),
                label: 'Messages',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings),
                label: 'Paramètres',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
