import 'package:flutter/material.dart';
import '../components/prestataire_nav_bar.dart';

class PrestataireSchedulePage extends StatelessWidget {
  const PrestataireSchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    final events = const [
      {'date': '18 Déc', 'titre': 'Réparer fuite - Al Andalus'},
      {'date': '20 Déc', 'titre': 'Vérifier ascenseur - Nova'},
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Planning',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: const PrestataireNavBar(currentIndex: 2),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final e = events[index];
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
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.calendar_today,
                  color: Color(0xFF8B5CF6),
                ),
              ),
              title: Text(
                e['titre']!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('Date: ${e['date']}'),
            ),
          );
        },
      ),
    );
  }
}
