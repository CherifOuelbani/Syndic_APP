import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/api_service.dart';

class ResidenceManagementPage extends StatefulWidget {
  const ResidenceManagementPage({Key? key}) : super(key: key);

  @override
  State<ResidenceManagementPage> createState() =>
      _ResidenceManagementPageState();
}

class _ResidenceManagementPageState extends State<ResidenceManagementPage> {
  final ApiService _apiService = ApiService();
  int _numberOfBlocks = 1;
  int _apartmentsPerBlock = 1;
  bool _isLoading = false;
  bool _isSaving = false;

  // Apartment management
  Map<String, List<Map<String, dynamic>>> _apartmentsByBlock = {};
  Map<String, bool> _apartmentAvailability = {};
  bool _showApartmentManagement = false;
  bool _settingsDerivedFromApartments = false;

  @override
  void initState() {
    super.initState();
    _loadResidenceSettings();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  // Method to refresh settings when page becomes visible
  Future<void> refreshSettings() async {
    print('=== REFRESHING RESIDENCE SETTINGS ===');
    await _loadResidenceSettings();
  }

  Future<void> _loadResidenceSettings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final api = ApiService();

      // Debug current user info
      final role = await ApiService.getSavedRole();
      final token = await api.getToken();
      print('=== RESIDENCE MANAGEMENT DEBUG ===');
      print('Current user role: $role');
      print('Token available: ${token != null}');
      print('Token preview: ${token?.substring(0, 20)}...');

      final settings = await api.getResidenceSettings();
      print('Loaded residence settings: $settings');

      // Check if settings were derived from apartments
      final source = settings['data']?['source'];
      final isDerived = source == 'derived_from_apartments';
      if (isDerived) {
        print('Settings were derived from apartments data');
      }

      if (mounted) {
        setState(() {
          _numberOfBlocks = settings['data']?['number_of_blocks'] ?? 3;
          _apartmentsPerBlock = settings['data']?['apartments_per_block'] ?? 20;
          _settingsDerivedFromApartments = isDerived;
          _isLoading = false;
        });
        print(
          'Set numberOfBlocks: $_numberOfBlocks, apartmentsPerBlock: $_apartmentsPerBlock',
        );
        _generateApartments();
      }
    } catch (e) {
      print('Error loading residence settings: $e');
      if (mounted) {
        setState(() {
          _numberOfBlocks = 3;
          _apartmentsPerBlock = 20;
          _isLoading = false;
        });
        _generateApartments();
      }
    }
  }

  Future<void> _generateApartments() async {
    _apartmentsByBlock.clear();
    _apartmentAvailability.clear();

    try {
      // Try to load apartments from backend first
      final apartments = await _apiService.getSyndicApartments();
      print('Loaded ${apartments.length} apartments from backend');

      // Group apartments by block
      for (var apartment in apartments) {
        final blockNumber = apartment['block_number'] as int;
        final blockKey = 'Bloc $blockNumber';

        if (!_apartmentsByBlock.containsKey(blockKey)) {
          _apartmentsByBlock[blockKey] = [];
        }

        // Determine if apartment is available based on resident data
        final residentName = apartment['resident_name'];
        final hasResident =
            residentName != null &&
            residentName.toString().isNotEmpty &&
            residentName.toString() != 'null';
        final isAvailable = !hasResident;

        print(
          'Apartment ${apartment['id']}: resident_name="$residentName", hasResident=$hasResident, isAvailable=$isAvailable',
        );

        _apartmentsByBlock[blockKey]!.add({
          'id': apartment['id'],
          'number': apartment['apartment_number'],
          'block': blockNumber,
          'available': isAvailable,
          'resident_name': apartment['resident_name'],
        });

        _apartmentAvailability[apartment['id']] = isAvailable;
      }

      print('Generated apartments for ${_apartmentsByBlock.length} blocks');

      // Debug: Print detailed apartment information
      print('=== DETAILED APARTMENT DEBUG ===');
      for (String blockKey in _apartmentsByBlock.keys) {
        print('Block: $blockKey');
        for (var apartment in _apartmentsByBlock[blockKey]!) {
          print(
            '  Apartment ${apartment['number']}: available=${apartment['available']}, resident_name="${apartment['resident_name']}", resident_id=${apartment['resident_id']}',
          );
        }
      }
    } catch (e) {
      print('Error loading apartments from backend, using local storage: $e');

      // Fallback to local storage
      try {
        final savedAvailability = await _apiService.loadApartmentAvailability();
        if (savedAvailability.isNotEmpty) {
          _apartmentAvailability = savedAvailability;
          print(
            'Loaded saved apartment availability: ${_apartmentAvailability.length} apartments',
          );
        }
      } catch (localError) {
        print('Error loading saved apartment availability: $localError');
      }

      for (int block = 1; block <= _numberOfBlocks; block++) {
        List<Map<String, dynamic>> apartments = [];
        for (int apt = 1; apt <= _apartmentsPerBlock; apt++) {
          String apartmentId = '${block}_${apt}';

          // Use saved availability if available, otherwise assume available
          bool isAvailable = _apartmentAvailability[apartmentId] ?? true;

          apartments.add({
            'id': apartmentId,
            'number': apt,
            'block': block,
            'available': isAvailable,
            'resident_name': isAvailable ? null : 'Résident ${apt}',
          });

          _apartmentAvailability[apartmentId] = isAvailable;
        }
        _apartmentsByBlock['Bloc $block'] = apartments;
      }

      // Save the generated apartments to local storage
      await _apiService.saveApartmentAvailability(_apartmentAvailability);

      // Debug: Print fallback apartment information
      print('=== FALLBACK APARTMENT DEBUG ===');
      for (String blockKey in _apartmentsByBlock.keys) {
        print('Block: $blockKey');
        for (var apartment in _apartmentsByBlock[blockKey]!) {
          print(
            '  Apartment ${apartment['number']}: available=${apartment['available']}, resident_name="${apartment['resident_name']}", resident_id=${apartment['resident_id']}',
          );
        }
      }
    }
  }

  Future<void> _toggleApartmentAvailability(String apartmentId) async {
    // Find the apartment and get current availability
    bool? currentAvailability;
    for (String blockKey in _apartmentsByBlock.keys) {
      for (var apartment in _apartmentsByBlock[blockKey]!) {
        if (apartment['id'] == apartmentId) {
          currentAvailability = apartment['available'] as bool;
          break;
        }
      }
      if (currentAvailability != null) break;
    }

    if (currentAvailability == null) {
      print('Apartment $apartmentId not found');
      return;
    }

    final newAvailability = !currentAvailability;
    final residentName = newAvailability
        ? null
        : 'Résident ${apartmentId.split('_')[1]}';
    final residentId = newAvailability
        ? null
        : int.tryParse(apartmentId.split('_')[1]);

    setState(() {
      // Update the apartment in the list
      for (String blockKey in _apartmentsByBlock.keys) {
        for (var apartment in _apartmentsByBlock[blockKey]!) {
          if (apartment['id'] == apartmentId) {
            apartment['available'] = newAvailability;
            apartment['resident_name'] = residentName;
            apartment['resident_id'] = residentId;
            break;
          }
        }
      }

      // Also update the availability map for consistency
      _apartmentAvailability[apartmentId] = newAvailability;
    });

    // Save the changes to backend
    try {
      await _apiService.updateApartmentAvailability(
        apartmentId,
        newAvailability,
        residentName: residentName,
        residentId: residentId,
      );
      print(
        'Apartment $apartmentId availability updated in backend: $newAvailability',
      );
    } catch (e) {
      print('Error updating apartment availability in backend: $e');

      // Fallback to local storage
      try {
        await _apiService.saveApartmentAvailability(_apartmentAvailability);
        print(
          'Apartment $apartmentId availability saved locally: $newAvailability',
        );
      } catch (localError) {
        print('Error saving apartment availability locally: $localError');
      }
    }
  }

  Future<void> _saveResidenceSettings() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final api = ApiService();

      // First, verify we can access user profile and check role
      print('=== VERIFYING SYNDIC ACCESS ===');
      try {
        final userProfile = await api.getUserProfile();
        final userRole = userProfile['role']?.toString();
        print('User profile access successful: $userProfile');
        print('User role from profile: $userRole');

        if (userRole != 'syndic') {
          print('User role is not syndic: $userRole');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Erreur: Rôle utilisateur incorrect ($userRole). Seuls les syndics peuvent modifier ces paramètres.',
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
            return;
          }
        }
      } catch (e) {
        print('User profile access failed: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Erreur: Impossible de vérifier le rôle utilisateur.',
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
          return;
        }
      }

      await api.updateResidenceSettings(
        numberOfBlocks: _numberOfBlocks,
        apartmentsPerBlock: _apartmentsPerBlock,
      );

      // Regenerate apartments with new settings
      await _generateApartments();

      // Save apartment details
      await _apiService.saveApartmentDetails(_apartmentsByBlock);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Paramètres de résidence sauvegardés avec succès'),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error saving residence settings: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sauvegarde: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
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
          "Gestion de la résidence",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
        actions: [
          Container(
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
              icon: const Icon(Icons.refresh_rounded, color: Color(0xFF667EEA)),
              onPressed: refreshSettings,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
                  Container(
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
                            Icons.apartment_outlined,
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
                                "Configuration de la résidence",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "Définissez le nombre de blocs et d'appartements",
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
                  const SizedBox(height: 12),

                  // Settings Source Notice
                  if (_settingsDerivedFromApartments)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF10B981),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.home_work_outlined,
                            color: Color(0xFF10B981),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              "Configuration dérivée des appartements existants",
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF065F46),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    const SizedBox(height: 24),

                  // Number of Blocks Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          spreadRadius: 0,
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3B82F6).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.business_outlined,
                                color: Color(0xFF3B82F6),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              "Nombre de blocs",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _numberOfBlocks > 1
                                  ? () {
                                      setState(() {
                                        _numberOfBlocks--;
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline),
                              color: _numberOfBlocks > 1
                                  ? const Color(0xFF3B82F6)
                                  : Colors.grey,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _numberOfBlocks.toString(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _numberOfBlocks < 10
                                  ? () {
                                      setState(() {
                                        _numberOfBlocks++;
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.add_circle_outline),
                              color: _numberOfBlocks < 10
                                  ? const Color(0xFF3B82F6)
                                  : Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Apartments per Block Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          spreadRadius: 0,
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.home_outlined,
                                color: Color(0xFF10B981),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              "Appartements par bloc",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _apartmentsPerBlock > 1
                                  ? () {
                                      setState(() {
                                        _apartmentsPerBlock--;
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline),
                              color: _apartmentsPerBlock > 1
                                  ? const Color(0xFF10B981)
                                  : Colors.grey,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _apartmentsPerBlock.toString(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: _apartmentsPerBlock < 50
                                  ? () {
                                      setState(() {
                                        _apartmentsPerBlock++;
                                      });
                                    }
                                  : null,
                              icon: const Icon(Icons.add_circle_outline),
                              color: _apartmentsPerBlock < 50
                                  ? const Color(0xFF10B981)
                                  : Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Résumé de la configuration",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildSummaryItem(
                                "Blocs",
                                _numberOfBlocks.toString(),
                                const Color(0xFF3B82F6),
                              ),
                            ),
                            Expanded(
                              child: _buildSummaryItem(
                                "Appartements par bloc",
                                _apartmentsPerBlock.toString(),
                                const Color(0xFF10B981),
                              ),
                            ),
                            Expanded(
                              child: _buildSummaryItem(
                                "Total appartements",
                                (_numberOfBlocks * _apartmentsPerBlock)
                                    .toString(),
                                const Color(0xFFF59E0B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Apartment Management Toggle Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _showApartmentManagement = !_showApartmentManagement;
                        });
                      },
                      icon: Icon(
                        _showApartmentManagement
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.white,
                      ),
                      label: Text(
                        _showApartmentManagement
                            ? "Masquer les appartements"
                            : "Gérer les appartements",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B5CF6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Debug Buttons
                  const SizedBox(height: 16),

                  // Apartment Management Section
                  if (_showApartmentManagement)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            spreadRadius: 0,
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF8B5CF6,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.home_work_outlined,
                                  color: Color(0xFF8B5CF6),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                "Gestion des appartements",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // All Apartments Overview
                          _buildAllApartmentsOverview(),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveResidenceSettings,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isSaving
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  "Sauvegarde...",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            )
                          : const Text(
                              "Sauvegarder (Simulation)",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Debug Button
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAllApartmentsOverview() {
    // Calculate total statistics across all blocks
    int totalAvailable = 0;
    int totalOccupied = 0;

    _apartmentsByBlock.forEach((block, apartments) {
      for (var apartment in apartments) {
        if (apartment['available'] == true) {
          totalAvailable++;
        } else {
          totalOccupied++;
        }
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Overall Statistics
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildApartmentStatCard(
                  "Disponibles",
                  totalAvailable.toString(),
                  const Color(0xFF10B981),
                  Icons.check_circle_outline,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildApartmentStatCard(
                  "Occupés",
                  totalOccupied.toString(),
                  const Color(0xFFEF4444),
                  Icons.person_outline,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildApartmentStatCard(
                  "Total",
                  (totalAvailable + totalOccupied).toString(),
                  const Color(0xFF3B82F6),
                  Icons.home_outlined,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Apartments by Block
        ..._apartmentsByBlock.keys.map((block) {
          final blockApartments = _apartmentsByBlock[block] ?? [];
          final blockAvailable = blockApartments
              .where((apt) => apt['available'] == true)
              .length;
          final blockOccupied = blockApartments.length - blockAvailable;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Block Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.apartment,
                      color: Color(0xFF3B82F6),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "Bloc $block",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3B82F6),
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "$blockAvailable libres, $blockOccupied occupés",
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Apartments Grid for this block
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 1.0,
                ),
                itemCount: blockApartments.length,
                itemBuilder: (context, index) {
                  final apartment = blockApartments[index];
                  final isAvailable = apartment['available'] as bool;
                  final apartmentNumber = apartment['number'] as int;
                  final residentName = apartment['resident_name'];

                  print(
                    'Displaying apartment $apartmentNumber: available=$isAvailable, resident_name="$residentName"',
                  );

                  return GestureDetector(
                    onTap: () => _toggleApartmentAvailability(apartment['id']),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? const Color(0xFF10B981).withOpacity(0.1)
                            : const Color(0xFFEF4444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isAvailable
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (isAvailable
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFFEF4444))
                                    .withOpacity(0.2),
                            spreadRadius: 0,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isAvailable ? Icons.home_outlined : Icons.person,
                            color: isAvailable
                                ? const Color(0xFF10B981)
                                : const Color(0xFFEF4444),
                            size: 16,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            apartmentNumber.toString(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isAvailable
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                          Text(
                            isAvailable ? "Libre" : "Occupé",
                            style: TextStyle(
                              fontSize: 8,
                              color: isAvailable
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          );
        }).toList(),

        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F9FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF0EA5E9).withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: Color(0xFF0EA5E9),
                size: 16,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "Appuyez sur un appartement pour changer son statut (Libre ↔ Occupé)",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0C4A6E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildApartmentStatCard(
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Future<void> _testApartmentOccupancy() async {
    print('=== TESTING APARTMENT OCCUPANCY ===');

    // Manually set some apartments as occupied for testing
    setState(() {
      for (String blockKey in _apartmentsByBlock.keys) {
        for (var apartment in _apartmentsByBlock[blockKey]!) {
          final apartmentNumber = apartment['number'] as int;
          // Make every 3rd apartment occupied
          if (apartmentNumber % 3 == 0) {
            apartment['available'] = false;
            apartment['resident_name'] = 'Test Resident $apartmentNumber';
            apartment['resident_id'] = apartmentNumber;
            _apartmentAvailability[apartment['id']] = false;
          }
        }
      }
    });

    print('Set every 3rd apartment as occupied for testing');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Test occupancy applied - every 3rd apartment should be red',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _checkBackendData() async {
    print('=== CHECKING BACKEND DATA ===');

    try {
      final apartments = await _apiService.getSyndicApartments();
      print('Raw backend data:');
      for (
        int i = 0;
        i < (apartments.length > 5 ? 5 : apartments.length);
        i++
      ) {
        print('Apartment $i: ${apartments[i]}');
      }

      // Check if any apartments have residents
      int occupiedCount = 0;
      for (var apartment in apartments) {
        if (apartment['resident_name'] != null &&
            apartment['resident_name'].toString().isNotEmpty &&
            apartment['resident_name'].toString() != 'null') {
          occupiedCount++;
        }
      }

      print(
        'Found $occupiedCount occupied apartments out of ${apartments.length} total',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Backend check: $occupiedCount occupied apartments found',
            ),
            backgroundColor: occupiedCount > 0 ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      print('Error checking backend data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backend error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _simulateRealResidents() async {
    print('=== SIMULATING REAL RESIDENTS ===');

    // Simulate some apartments with real resident names
    setState(() {
      for (String blockKey in _apartmentsByBlock.keys) {
        for (var apartment in _apartmentsByBlock[blockKey]!) {
          final apartmentNumber = apartment['number'] as int;
          // Make apartments 1, 2, 5, 8, 10 occupied with real names
          if ([1, 2, 5, 8, 10].contains(apartmentNumber)) {
            apartment['available'] = false;
            apartment['resident_name'] = 'Resident ${apartmentNumber}';
            apartment['resident_id'] = apartmentNumber;
            _apartmentAvailability[apartment['id']] = false;
          }
        }
      }
    });

    print('Simulated real residents in apartments 1, 2, 5, 8, 10');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Simulated real residents - apartments 1, 2, 5, 8, 10 should be red',
          ),
          backgroundColor: Colors.blue,
        ),
      );
    }
  }

  Future<void> _resetApartmentOccupancy() async {
    print('=== RESETTING APARTMENT OCCUPANCY ===');

    // Reset all apartments to available
    setState(() {
      for (String blockKey in _apartmentsByBlock.keys) {
        for (var apartment in _apartmentsByBlock[blockKey]!) {
          apartment['available'] = true;
          apartment['resident_name'] = null;
          apartment['resident_id'] = null;
          _apartmentAvailability[apartment['id']] = true;
        }
      }
    });

    // Also clear local storage
    try {
      await _apiService.saveApartmentAvailability(_apartmentAvailability);
      print('Cleared local storage apartment data');
    } catch (e) {
      print('Error clearing local storage: $e');
    }

    print('Reset all apartments to available');

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All apartments reset to available (green)'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _debugUserInfo() async {
    try {
      final api = ApiService();
      final role = await ApiService.getSavedRole();
      final token = await api.getToken();
      final headers = await api.getAuthorizedHeaders();

      print('=== DEBUG USER INFO ===');
      print('Role: $role');
      print('Token: ${token?.substring(0, 20)}...');
      print('Headers: $headers');

      // Test syndic profile access (using working endpoint)
      print('=== TESTING SYNDIC PROFILE ACCESS ===');
      try {
        final userProfile = await api.getUserProfile();
        final userRole = userProfile['role']?.toString();
        print('User profile access: SUCCESS');
        print('User role: $userRole');
        print('Is syndic: ${userRole == 'syndic'}');
      } catch (e) {
        print('User profile access: FAILED - $e');
      }

      // Test current user profile
      print('=== TESTING CURRENT USER PROFILE ===');
      try {
        final userProfile = await api.getUserProfile();
        print('User profile access: SUCCESS');
        print('User profile role: ${userProfile['role']}');
      } catch (e) {
        print('User profile access: FAILED - $e');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Role: $role | Token: ${token != null ? "Present" : "Missing"}',
            ),
            backgroundColor: const Color(0xFF3B82F6),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      print('Debug error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Debug error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
