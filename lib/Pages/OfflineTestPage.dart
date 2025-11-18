import 'package:flutter/material.dart';

class OfflineTestPage extends StatefulWidget {
  const OfflineTestPage({super.key});

  @override
  State<OfflineTestPage> createState() => _OfflineTestPageState();
}

class _OfflineTestPageState extends State<OfflineTestPage> {
  List<Map<String, dynamic>> _reclamations = [];

  @override
  void initState() {
    super.initState();
    _addTestData();
  }

  void _addTestData() {
    setState(() {
      _reclamations = [
        {
          'id': 1,
          'title': 'Test Reclamation 1',
          'description': 'This is a test reclamation. Try the buttons below!',
          'status': 'pending',
          'user': {'name': 'Test User'},
          'created_at': DateTime.now().toIso8601String(),
        },
        {
          'id': 2,
          'title': 'Test Reclamation 2',
          'description': 'Another test reclamation. Test swipe and buttons!',
          'status': 'in_progress',
          'user': {'name': 'Test User 2'},
          'created_at': DateTime.now().toIso8601String(),
        },
        {
          'id': 3,
          'title': 'Test Reclamation 3',
          'description': 'This one is resolved. Test all functionality!',
          'status': 'resolved',
          'user': {'name': 'Test User 3'},
          'created_at': DateTime.now().toIso8601String(),
        },
      ];
    });
  }

  void _deleteReclamation(int id) {
    setState(() {
      _reclamations.removeWhere((item) => item['id'] == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Réclamation supprimée (test local)'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _editReclamation(Map<String, dynamic> reclamation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la réclamation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Titre: ${reclamation['title']}'),
            const SizedBox(height: 10),
            Text('Description: ${reclamation['description']}'),
            const SizedBox(height: 10),
            Text('Statut: ${reclamation['status']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _viewDetails(Map<String, dynamic> reclamation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Détails: ${reclamation['title']}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('ID: ${reclamation['id']}'),
              const SizedBox(height: 10),
              Text('Description: ${reclamation['description']}'),
              const SizedBox(height: 10),
              Text('Statut: ${reclamation['status']}'),
              const SizedBox(height: 10),
              Text('Utilisateur: ${reclamation['user']['name']}'),
              const SizedBox(height: 10),
              Text('Date: ${reclamation['created_at']}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Hors Ligne'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Instructions
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              border: Border.all(color: Colors.blue[200]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Icon(Icons.info, color: Colors.blue, size: 30),
                SizedBox(height: 8),
                Text(
                  'TEST HORS LIGNE - PAS DE SERVEUR',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.blue,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Testez les boutons et le swipe ci-dessous',
                  style: TextStyle(fontSize: 14, color: Colors.blue),
                ),
              ],
            ),
          ),
          
          // Reclamations list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reclamations.length,
              itemBuilder: (context, index) {
                final reclamation = _reclamations[index];
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: Key(reclamation['id'].toString()),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.delete, color: Colors.white, size: 30),
                          SizedBox(height: 4),
                          Text(
                            'Supprimer',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    confirmDismiss: (direction) async {
                      return await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Confirmer la suppression'),
                          content: const Text('Supprimer cette réclamation de test ?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Annuler'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: TextButton.styleFrom(foregroundColor: Colors.red),
                              child: const Text('Supprimer'),
                            ),
                          ],
                        ),
                      );
                    },
                    onDismissed: (direction) {
                      _deleteReclamation(reclamation['id']);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            spreadRadius: 0,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title and Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    reclamation['title'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    print('=== VIEW BUTTON TAPPED! ===');
                                    _viewDetails(reclamation);
                                  },
                                  icon: const Icon(Icons.visibility, color: Colors.green),
                                  tooltip: 'Voir les détails',
                                ),
                                IconButton(
                                  onPressed: () {
                                    print('=== EDIT BUTTON TAPPED! ===');
                                    _editReclamation(reclamation);
                                  },
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  tooltip: 'Modifier',
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            
                            // Description
                            Text(
                              reclamation['description'],
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            
                            // Status
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(reclamation['status']).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _getStatusDisplayName(reclamation['status']),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(reclamation['status']),
                                ),
                              ),
                            ),
                            
                            // Instructions
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.swipe_left, size: 16, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Glisser pour supprimer • Boutons pour voir/modifier',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
      case 'résolu':
        return const Color(0xFF10B981);
      case 'in_progress':
      case 'en cours':
        return const Color(0xFFF59E0B);
      case 'pending':
      case 'en attente':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF64748B);
    }
  }

  String _getStatusDisplayName(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
      case 'résolu':
        return 'Résolu';
      case 'in_progress':
      case 'en cours':
        return 'En cours';
      case 'pending':
      case 'en attente':
        return 'En attente';
      default:
        return status;
    }
  }
}
