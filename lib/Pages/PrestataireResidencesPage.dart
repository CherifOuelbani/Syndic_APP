import 'package:flutter/material.dart';
import '../components/prestataire_nav_bar.dart';

class PrestataireResidencesPage extends StatelessWidget {
  const PrestataireResidencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final residences = const [
      {'nom': 'Résidence Al Andalus', 'ville': 'Tunis'},
      {'nom': 'Résidence Nova', 'ville': 'Ariana'},
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Résidences',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: const PrestataireNavBar(currentIndex: 1),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: residences.length,
        itemBuilder: (context, index) {
          final r = residences[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ListTile(
              leading: const Icon(
                Icons.location_city,
                color: Color(0xFF667EEA),
              ),
              title: Text(
                r['nom']!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(r['ville']!),
            ),
          );
        },
      ),
    );
  }
}
