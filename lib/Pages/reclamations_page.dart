import 'dart:async';
import 'package:flutter/material.dart';
import 'ReclamationDetailsPage.dart';
import 'EditReclamationPage.dart';
import 'SimpleReclamationsPage.dart';
import 'OfflineTestPage.dart';
import '../components/api_service.dart';

class ReclamationsPage extends StatefulWidget {
  const ReclamationsPage({super.key});

  @override
  State<ReclamationsPage> createState() => _ReclamationsPageState();
}

class _ReclamationsPageState extends State<ReclamationsPage>
    with WidgetsBindingObserver {
  List<Map<String, dynamic>> _reclamations = [];
  bool _isLoading = true;
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadReclamations();
    _startPeriodicRefresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // App came back to foreground, refresh data
      _refreshReclamations();
    }
  }

  void _startPeriodicRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        _refreshReclamations();
      }
    });
  }

  Future<void> _loadReclamations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      print('=== STARTING API CALL ===');
      final api = ApiService();

      print('=== CALLING getReclamations() ===');
      final result = await api.getReclamations();

      print('=== API RESPONSE RECEIVED ===');
      print('Result: $result');
      print('Result type: ${result.runtimeType}');
      print('Result keys: ${result.keys.toList()}');

      // Try different response structures
      List<Map<String, dynamic>> reclamations = [];

      if (result['success'] == true && result['data'] != null) {
        // Check if data contains reclamations array
        if (result['data']['reclamations'] != null) {
          print(
            'Using structure: {success: true, data: {reclamations: [...]}}',
          );
          reclamations = List<Map<String, dynamic>>.from(
            result['data']['reclamations'],
          );
        } else if (result['data'] is List) {
          print('Using structure: {success: true, data: [...]}');
          reclamations = List<Map<String, dynamic>>.from(result['data']);
        }
      } else if (result['data'] != null) {
        if (result['data']['reclamations'] != null) {
          print('Using structure: {data: {reclamations: [...]}}');
          reclamations = List<Map<String, dynamic>>.from(
            result['data']['reclamations'],
          );
        } else if (result['data'] is List) {
          print('Using structure: {data: [...]}');
          reclamations = List<Map<String, dynamic>>.from(result['data']);
        }
      } else if (result is List) {
        print('Using structure: [...]');
        reclamations = (result as List)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      } else if (result['reclamations'] != null) {
        print('Using structure: {reclamations: [...]}');
        reclamations = List<Map<String, dynamic>>.from(result['reclamations']);
      } else {
        print(
          'No recognized structure found. Available keys: ${result.keys.toList()}',
        );
      }

      print('Parsed reclamations count: ${reclamations.length}');

      // Check pagination info
      if (result['data'] != null && result['data']['pagination'] != null) {
        final pagination = result['data']['pagination'];
        print('Pagination info:');
        print('  Total: ${pagination['total']}');
        print('  Current page: ${pagination['current_page']}');
        print('  Last page: ${pagination['last_page']}');
        print('  Per page: ${pagination['per_page']}');
      }

      setState(() {
        _reclamations = reclamations;
        _isLoading = false;
        if (reclamations.isEmpty) {
          _error =
              'Aucune réclamation trouvée dans la base de données.\n\nTotal: 0 réclamations';
        }
      });
    } catch (e) {
      print('=== ERROR LOADING RECLAMATIONS ===');
      print('Error type: ${e.runtimeType}');
      print('Error message: $e');
      print('Stack trace: ${StackTrace.current}');

      setState(() {
        _error =
            'Erreur serveur: $e\n\nVérifiez que le serveur est démarré et accessible.';
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshReclamations() async {
    print('=== REFRESHING RECLAMATIONS ===');
    await _loadReclamations();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Liste actualisée'),
          backgroundColor: Color(0xFF3B82F6),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _updateReclamationStatus(int reclamationId, String newStatus) async {
    try {
      print('=== UPDATING RECLAMATION STATUS ===');
      print('Reclamation ID: $reclamationId');
      print('New status: $newStatus');

      final api = ApiService();
      await api.updateReclamationStatus(id: reclamationId, status: newStatus);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Statut changé vers: ${_getStatusDisplayName(newStatus)}'),
            backgroundColor: const Color(0xFF10B981),
            duration: const Duration(seconds: 2),
          ),
        );

        // Refresh the list to show updated status
        await _refreshReclamations();
      }
    } catch (e) {
      print('Error updating reclamation status: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du changement de statut: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _showStatusChangeDialog(Map<String, dynamic> reclamation) async {
    final currentStatus = reclamation['status']?.toString().toLowerCase();
    
    // Only allow status change if current status is "pending" or "en attente"
    if (currentStatus != 'pending' && currentStatus != 'en attente') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seules les réclamations en attente peuvent être modifiées'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Changer le statut'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Réclamation: ${reclamation['title'] ?? 'Sans titre'}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('Sélectionnez le nouveau statut:'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _updateReclamationStatus(reclamation['id'], 'resolved');
              },
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF10B981),
              ),
              child: const Text('Résolu'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _updateReclamationStatus(reclamation['id'], 'rejected');
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Rejeté'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _createTestReclamation() async {
    try {
      print('=== CREATING TEST RECLAMATION ===');
      final api = ApiService();

      final result = await api.createReclamationSimple(
        title: 'Test Réclamation ${DateTime.now().millisecondsSinceEpoch}',
        description:
            'Ceci est une réclamation de test créée automatiquement pour vérifier le fonctionnement de l\'API.',
        category: 'maintenance',
        priority: 'medium',
      );

      print('=== TEST RECLAMATION CREATED ===');
      print('Result: $result');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Réclamation de test créée avec succès'),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 2),
          ),
        );

        // Refresh the list
        await _refreshReclamations();
      }
    } catch (e) {
      print('=== ERROR CREATING TEST RECLAMATION ===');
      print('Error: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la création: $e'),
            backgroundColor: Color(0xFFEF4444),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Date inconnue';

    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return 'Date invalide';
    }
  }

  String _getStatusDisplayName(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
      case 'résolu':
        return 'Résolu';
      case 'rejected':
      case 'rejeté':
        return 'Rejeté';
      case 'in_progress':
      case 'en cours':
        return 'En cours';
      case 'pending':
      case 'en attente':
        return 'En attente';
      default:
        return status ?? 'Inconnu';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'resolved':
      case 'résolu':
        return const Color(0xFF10B981);
      case 'rejected':
      case 'rejeté':
        return const Color(0xFFDC2626);
      case 'in_progress':
      case 'en cours':
        return const Color(0xFFF59E0B);
      case 'pending':
      case 'en attente':
      default:
        return const Color(0xFFEF4444);
    }
  }

  String _getPriorityDisplayName(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'low':
        return 'Faible';
      case 'medium':
        return 'Moyenne';
      case 'high':
        return 'Élevée';
      case 'urgent':
        return 'Urgente';
      default:
        return priority ?? 'Moyenne';
    }
  }

  Color _getPriorityColor(String? priority) {
    switch (priority?.toLowerCase()) {
      case 'low':
        return const Color(0xFF10B981); // Green
      case 'medium':
        return const Color(0xFFF59E0B); // Orange
      case 'high':
        return const Color(0xFFEF4444); // Red
      case 'urgent':
        return const Color(0xFFDC2626); // Dark Red
      default:
        return const Color(0xFFF59E0B); // Orange
    }
  }

  Widget _buildReclamationsList() {
    print('=== BUILDING RECLAMATIONS LIST ===');
    print('Is loading: $_isLoading');
    print('Error: $_error');
    print('Reclamations count: ${_reclamations.length}');

    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF3B82F6)),
            SizedBox(height: 16),
            Text(
              'Chargement des réclamations...',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 16),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              _error!,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _refreshReclamations,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (_reclamations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Aucune réclamation trouvée',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Créez votre première réclamation',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
            ),
            const SizedBox(height: 20),
            // Test buttons
            Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    print('=== GOING TO OFFLINE TEST PAGE ===');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OfflineTestPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                  child: const Text('Test Hors Ligne (Pas de Serveur)'),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    print('=== GOING TO SIMPLE TEST PAGE ===');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SimpleReclamationsPage(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                  child: const Text('Go to Simple Test Page'),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    print('=== ADDING TEST RECLAMATIONS ===');
                    setState(() {
                      _reclamations = [
                        {
                          'id': 1,
                          'title': 'Test Reclamation 1',
                          'description':
                              'This is a test reclamation for testing click functionality. Tap me to edit or delete!',
                          'category': 'maintenance',
                          'priority': 'high',
                          'status': 'pending',
                          'user': {'name': 'Test User'},
                          'created_at': DateTime.now().toIso8601String(),
                        },
                        {
                          'id': 2,
                          'title': 'Test Reclamation 2',
                          'description':
                              'Another test reclamation to verify clicking works. This one is in progress.',
                          'category': 'security',
                          'priority': 'medium',
                          'status': 'in_progress',
                          'user': {'name': 'Test User 2'},
                          'created_at': DateTime.now().toIso8601String(),
                        },
                        {
                          'id': 3,
                          'title': 'Test Reclamation 3',
                          'description':
                              'This reclamation is already resolved. You can still click to view details.',
                          'category': 'elevator',
                          'priority': 'low',
                          'status': 'resolved',
                          'user': {'name': 'Test User 3'},
                          'created_at': DateTime.now().toIso8601String(),
                        },
                      ];
                      _error = null;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          '3 test reclamations added! Try clicking them.',
                        ),
                        backgroundColor: Color(0xFF10B981),
                      ),
                    );
                  },
                  child: const Text('Add Test Data'),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    border: Border.all(color: Colors.blue[200]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'TAP ANY RECLAMATION CARD BELOW TO TEST CLICKING',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.blue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    print('Building ListView with ${_reclamations.length} items');

    return RefreshIndicator(
      onRefresh: _refreshReclamations,
      color: const Color(0xFF3B82F6),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          // Test buttons first

          // Now the reclamations - with swipe to delete and edit buttons
          ..._reclamations.map((reclamation) {
            print('Building reclamation: ${reclamation['title']}');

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
                      content: const Text(
                        'Êtes-vous sûr de vouloir supprimer cette réclamation ?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Annuler'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          child: const Text('Supprimer'),
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (direction) async {
                  try {
                    final api = ApiService();
                    await api.deleteReclamation(reclamation['id']);

                    setState(() {
                      _reclamations.removeWhere(
                        (item) => item['id'] == reclamation['id'],
                      );
                    });

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Réclamation supprimée avec succès'),
                          backgroundColor: Color(0xFF10B981),
                        ),
                      );
                    }
                  } catch (e) {
                    // If deletion fails, add it back to the list
                    setState(() {
                      _reclamations.add(reclamation);
                    });

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Erreur lors de la suppression: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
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
                                reclamation['title'] ?? 'Sans titre',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                print('=== VIEW BUTTON TAPPED! ===');
                                print('Title: ${reclamation['title']}');

                                Navigator.of(context)
                                    .push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ReclamationDetailsPage(
                                              reclamation: reclamation,
                                            ),
                                      ),
                                    )
                                    .then((result) {
                                      if (result == true) {
                                        _refreshReclamations();
                                      }
                                    });
                              },
                              icon: const Icon(
                                Icons.visibility,
                                color: Colors.green,
                              ),
                              tooltip: 'Voir les détails',
                            ),
                            IconButton(
                              onPressed: () {
                                print('=== EDIT BUTTON TAPPED! ===');
                                print('Title: ${reclamation['title']}');

                                Navigator.of(context)
                                    .push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            EditReclamationPage(
                                              reclamation: reclamation,
                                            ),
                                      ),
                                    )
                                    .then((result) {
                                      if (result == true) {
                                        _refreshReclamations();
                                      }
                                    });
                              },
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              tooltip: 'Modifier',
                            ),
                            IconButton(
                              onPressed: () {
                                print('=== STATUS CHANGE BUTTON TAPPED! ===');
                                print('Title: ${reclamation['title']}');
                                _showStatusChangeDialog(reclamation);
                              },
                              icon: const Icon(Icons.update, color: Colors.orange),
                              tooltip: 'Changer le statut',
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Description
                        Text(
                          reclamation['description'] ?? 'Aucune description',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 8),

                        // Status and Date
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  reclamation['status'],
                                ).withOpacity(0.1),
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
                            const Spacer(),
                            Text(
                              _formatDate(reclamation['created_at']),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        // Swipe instruction
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.swipe_left,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Glisser vers la gauche pour supprimer',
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
          }).toList(),
        ],
      ),
    );
  }

  Widget buildModernReclamationCard({
    required String title,
    required String author,
    required String date,
    required String status,
    required String description,
    String? category,
    String? priority,
  }) {
    Color statusColor;
    Color statusBgColor;

    switch (status.toLowerCase()) {
      case 'résolu':
        statusColor = const Color(0xFF10B981);
        statusBgColor = const Color(0xFF10B981).withOpacity(0.1);
        break;
      case 'en cours':
        statusColor = const Color(0xFFF59E0B);
        statusBgColor = const Color(0xFFF59E0B).withOpacity(0.1);
        break;
      default: // en attente
        statusColor = const Color(0xFFEF4444);
        statusBgColor = const Color(0xFFEF4444).withOpacity(0.1);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with title, status and date
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.grey[400],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Par $author",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Category and Priority
        if (category != null || priority != null) ...[
          Row(
            children: [
              if (category != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (priority != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(priority).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _getPriorityDisplayName(priority),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getPriorityColor(priority),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
        ],

        // Description
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Description",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    print('=== BUILDING RECLAMATIONS PAGE ===');
    print('Reclamations count: ${_reclamations.length}');
    print('Is loading: $_isLoading');
    print('Error: $_error');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                spreadRadius: 0,
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF1E293B),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          "Réclamations",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1E293B)),
            onPressed: _refreshReclamations,
            tooltip: 'Actualiser',
          ),
          IconButton(
            icon: const Icon(Icons.bug_report, color: Color(0xFF10B981)),
            onPressed: _createTestReclamation,
            tooltip: 'Créer test réclamation',
          ),
        ],
      ),

      body: Column(
        children: [
          // Header Stats Card
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withOpacity(0.3),
                  spreadRadius: 0,
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.assignment_outlined,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Historique des réclamations",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Suivi et gestion des demandes",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Reclamations List
          Expanded(child: _buildReclamationsList()),
        ],
      ),
    );
  }
}
