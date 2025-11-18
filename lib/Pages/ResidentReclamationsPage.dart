import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/residant_nav_bar.dart';
import 'AddReclamationPage.dart';
import 'EditReclamationPage.dart';
import 'ReclamationDetailsPage.dart';
import '../components/api_service.dart';

class ResidentReclamationsPage extends StatefulWidget {
  const ResidentReclamationsPage({super.key});

  @override
  State<ResidentReclamationsPage> createState() => _ResidentReclamationsPageState();
}

class _ResidentReclamationsPageState extends State<ResidentReclamationsPage> {
  List<Map<String, dynamic>> _reclamations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReclamations();
  }

  Future<void> _loadReclamations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      print('=== LOADING RECLAMATIONS FROM API ===');
      final api = ApiService();
      final result = await api.getReclamations();
      
      print('=== API RESPONSE ===');
      print('Result: $result');
      
      // Parse response
      List<Map<String, dynamic>> reclamations = [];
      
      if (result['success'] == true && result['data'] != null) {
        // Check if data contains reclamations array
        if (result['data']['reclamations'] != null) {
          reclamations = List<Map<String, dynamic>>.from(result['data']['reclamations']);
        } else if (result['data'] is List) {
          reclamations = List<Map<String, dynamic>>.from(result['data']);
        }
      } else if (result['data'] != null) {
        if (result['data']['reclamations'] != null) {
          reclamations = List<Map<String, dynamic>>.from(result['data']['reclamations']);
        } else if (result['data'] is List) {
          reclamations = List<Map<String, dynamic>>.from(result['data']);
        }
      } else if (result is List) {
        reclamations = (result as List).map((item) => Map<String, dynamic>.from(item)).toList();
      } else if (result['reclamations'] != null) {
        reclamations = List<Map<String, dynamic>>.from(result['reclamations']);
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
          _error = 'Aucune réclamation trouvée dans la base de données.\n\nTotal: 0 réclamations';
        }
      });
    } catch (e) {
      print('=== ERROR LOADING RECLAMATIONS ===');
      print('Error: $e');
      
      setState(() {
        _error = 'Erreur lors du chargement: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _createTestReclamation() async {
    try {
      print('=== CREATING TEST RECLAMATION ===');
      final api = ApiService();
      
      final result = await api.createReclamationSimple(
        title: 'Test Réclamation Résident ${DateTime.now().millisecondsSinceEpoch}',
        description: 'Ceci est une réclamation de test créée automatiquement pour vérifier le fonctionnement de l\'API depuis la page résident.',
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
        await _loadReclamations();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Réclamations',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _loadReclamations,
            icon: const Icon(
              Icons.refresh,
              color: Color(0xFF1E293B),
            ),
            tooltip: 'Actualiser',
          ),
          IconButton(
            onPressed: _createTestReclamation,
            icon: const Icon(
              Icons.bug_report,
              color: Color(0xFF10B981),
            ),
            tooltip: 'Créer test réclamation',
          ),
        ],
      ),
      bottomNavigationBar: const ResidentNavBar(currentIndex: 1),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.3),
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
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Suivi des réclamations',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Créez ou suivez vos demandes',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
                      ),
                    )
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 64,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _loadReclamations,
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        )
                      : _reclamations.isEmpty
                          ? const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.assignment_outlined,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Aucune réclamation trouvée',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView(
                              children: _reclamations.map((reclamation) => _reclamationCard(
                                reclamation,
                              )).toList(),
                            ),
            ),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AddReclamationPage(),
                    ),
                  );
                  
                  // Refresh data if a reclamation was added
                  if (result == true) {
                    _loadReclamations();
                  }
                },
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  'Nouvelle réclamation',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'pending':
        return 'En attente';
      case 'in_progress':
        return 'En cours';
      case 'resolved':
        return 'Résolu';
      case 'closed':
        return 'Fermé';
      default:
        return status;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Date inconnue';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Date invalide';
    }
  }

  void _showReclamationOptions(Map<String, dynamic> reclamation) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    reclamation['title'] ?? 'Sans titre',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _viewReclamationDetails(reclamation);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.visibility),
                          label: const Text('Voir détails'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _editReclamation(reclamation);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.edit),
                          label: const Text('Modifier'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _deleteReclamation(reclamation);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.delete),
                      label: const Text('Supprimer'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _viewReclamationDetails(Map<String, dynamic> reclamation) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReclamationDetailsPage(
          reclamation: reclamation,
        ),
      ),
    ).then((result) {
      if (result == true) {
        _loadReclamations();
      }
    });
  }

  void _editReclamation(Map<String, dynamic> reclamation) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditReclamationPage(
          reclamation: reclamation,
        ),
      ),
    ).then((result) {
      if (result == true) {
        _loadReclamations();
      }
    });
  }

  void _deleteReclamation(Map<String, dynamic> reclamation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Êtes-vous sûr de vouloir supprimer la réclamation "${reclamation['title']}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performDelete(reclamation);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  Future<void> _performDelete(Map<String, dynamic> reclamation) async {
    try {
      final api = ApiService();
      await api.deleteReclamation(reclamation['id']);
      
      // Remove from local list
      setState(() {
        _reclamations.removeWhere((item) => item['id'] == reclamation['id']);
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la suppression: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _reclamationCard(Map<String, dynamic> reclamation) {
    final title = reclamation['title'] ?? 'Sans titre';
    final description = reclamation['description'] ?? 'Aucune description';
    final status = reclamation['status'] ?? 'pending';
    final statusDisplay = _getStatusDisplayName(status);
    
    final statusColor = status == 'resolved' || status == 'closed'
        ? const Color(0xFF10B981)
        : status == 'in_progress'
        ? const Color(0xFFF59E0B)
        : const Color(0xFFEF4444);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showReclamationOptions(reclamation),
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                          color: Color(0xFF1E293B),
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusDisplay,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(reclamation['created_at']),
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Appuyer pour modifier',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
