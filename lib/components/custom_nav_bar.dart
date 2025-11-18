import 'package:flutter/material.dart';
import 'package:flutter_application_1/Pages/settings_page.dart';

// Import de toutes les pages
import '../Pages/HomepageSyndic.dart';
import '../Pages/ResidentsPage.dart';
import '../Pages/PrestatairesPage.dart';
import '../Pages/AnnoncesPage.dart';
// ⚠ bien importer SettingsPage
import '../Pages/ProductsPage.dart';

class CustomNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomNavBar({super.key, required this.currentIndex});

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    Widget page;
    switch (index) {
      case 0:
        page = const HomePageSyndic();
        break;
      case 1:
        page = const ResidentsPage();
        break;
      case 2:
        page = const PrestatairesPage();
        break;
      case 3:
        page = const AnnoncesPage();
        break;
      case 5:
        page = const SettingsPage();
        break;
      case 4:
        page = const ProductsPage();
        break;
      default:
        page = const HomePageSyndic();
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
            items: [
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.home_outlined, Icons.home, 0),
                label: "Accueil",
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.groups_outlined, Icons.groups, 1),
                label: "Résidents",
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(
                  Icons.handshake_outlined,
                  Icons.handshake,
                  2,
                ),
                label: "Prestataires",
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.campaign_outlined, Icons.campaign, 3),
                label: "Annonces",
              ),

              BottomNavigationBarItem(
                icon: _buildNavIcon(
                  Icons.shopping_bag_outlined,
                  Icons.shopping_bag,
                  4,
                ),
                label: "Boutique",
              ),
              BottomNavigationBarItem(
                icon: _buildNavIcon(Icons.settings_outlined, Icons.settings, 5),
                label: "Paramètres",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData outlinedIcon, IconData filledIcon, int index) {
    final isSelected = currentIndex == index;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF667EEA).withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(isSelected ? filledIcon : outlinedIcon, size: 24),
    );
  }
}
