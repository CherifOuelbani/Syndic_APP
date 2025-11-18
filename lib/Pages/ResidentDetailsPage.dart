import 'package:flutter/material.dart';
import 'package:flutter_application_1/components/api_service.dart';

class ResidentDetailsPage extends StatefulWidget {
  final Map<String, dynamic> resident;

  const ResidentDetailsPage({Key? key, required this.resident})
    : super(key: key);

  @override
  State<ResidentDetailsPage> createState() => _ResidentDetailsPageState();
}

class _ResidentDetailsPageState extends State<ResidentDetailsPage> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? residentProfile;
  Map<String, dynamic>? residenceInfo;
  String? syndicResidenceName;
  String? syndicResidenceCode;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadResidentProfile();
  }

  Future<void> _loadResidentProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      print('=== LOADING RESIDENT PROFILE ===');
      print('Passed resident data: ${widget.resident}');
      
      // Load syndic's residence name
      syndicResidenceName = await _apiService.getSavedResidenceName();
      syndicResidenceCode = await _apiService.getSavedResidenceCode();
      print('Syndic residence name: $syndicResidenceName');
      print('Syndic residence code: $syndicResidenceCode');
      
      // Set resident profile data
      residentProfile = widget.resident;
      
      // Try to fetch residence information if residence_id is available
      final residenceId = widget.resident['residence_id'];
      print('Looking for residence_id in resident data: $residenceId');
      print('Available fields in resident data: ${widget.resident.keys.toList()}');
      
      if (residenceId != null) {
        print('Fetching residence information for ID: $residenceId');
        try {
          final residence = await _apiService.getResidenceById(residenceId);
          setState(() {
            residenceInfo = residence;
          });
          print('Residence info loaded: $residence');
        } catch (e) {
          print('Error loading residence info: $e');
          // Continue without residence info
        }
      } else {
        print('No residence_id found in resident data');
        print('Checking for alternative residence ID fields...');
        
        // Try alternative field names for residence ID
        final altResidenceId = widget.resident['residence'] ?? 
                              widget.resident['residence_code'] ?? 
                              widget.resident['id_residence'];
        
        if (altResidenceId != null) {
          print('Found alternative residence ID: $altResidenceId');
          try {
            final residence = await _apiService.getResidenceById(altResidenceId);
            setState(() {
              residenceInfo = residence;
            });
            print('Residence info loaded with alternative ID: $residence');
          } catch (e) {
            print('Error loading residence info with alternative ID: $e');
          }
        }
      }
      
      // Simulate a small delay to show loading state
      await Future.delayed(const Duration(milliseconds: 500));
      
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Error loading resident profile: $e');
      print('Falling back to passed resident data...');
      
      // Fallback to passed resident data on error
      setState(() {
        residentProfile = widget.resident;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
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
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_rounded,
                color: Color(0xFF1E293B),
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          title: const Text(
            "Profil Résident",
            style: TextStyle(
              color: Color(0xFF1E293B),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
              ),
              SizedBox(height: 16),
              Text(
                'Chargement du profil...',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (errorMessage != null) {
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
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_rounded,
                color: Color(0xFF1E293B),
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          title: const Text(
            "Profil Résident",
            style: TextStyle(
              color: Color(0xFF1E293B),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red.withOpacity(0.6),
              ),
              const SizedBox(height: 16),
              Text(
                'Erreur de chargement',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadResidentProfile,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667EEA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final resident = residentProfile!;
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
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_rounded,
              color: Color(0xFF1E293B),
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          "Profil Résident",
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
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
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.refresh_outlined,
                color: Color(0xFF667EEA),
                size: 20,
              ),
              onPressed: _loadResidentProfile,
            ),
          ),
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
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                color: Color(0xFF64748B),
                size: 20,
              ),
              onPressed: () {
                // Edit functionality can be added here
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Profile Header Card
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.3),
                    spreadRadius: 0,
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          spreadRadius: 0,
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      child: const Icon(
                        Icons.person_outline,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    resident['name']?.toString() ?? 
                    "${resident['prenom'] ?? ''} ${resident['nom'] ?? ''}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(resident['statut']?.toString() ?? ''),
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          resident['statut']?.toString() ?? 'Non spécifié',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Contact Information Card
            _buildInfoSection(
              title: "Informations de contact",
              icon: Icons.contact_phone_outlined,
              color: const Color(0xFF3B82F6),
              items: [
                _InfoItem(
                  icon: Icons.phone_outlined,
                  label: "Téléphone",
                  value: resident['phone_number']?.toString() ?? 
                         resident['phone']?.toString() ?? 
                         'Non renseigné',
                  color: const Color(0xFF3B82F6),
                ),
              ],
            ),

            // Residence Information Card
            _buildInfoSection(
              title: "Informations logement",
              icon: Icons.home_outlined,
              color: const Color(0xFF8B5CF6),
              items: [
                _InfoItem(
                  icon: Icons.apartment_outlined,
                  label: "Résidence",
                  value: _getResidenceName(resident),
                  color: const Color(0xFF8B5CF6),
                ),
                _InfoItem(
                  icon: Icons.domain_outlined,
                  label: "Bloc",
                  value: resident['nbr_bloc']?.toString() ?? 
                         resident['bloc']?.toString() ?? 
                         'N/A',
                  color: const Color(0xFF8B5CF6),
                ),
                _InfoItem(
                  icon: Icons.door_front_door_outlined,
                  label: "Appartement",
                  value: resident['nbr_appartement']?.toString() ?? 
                         resident['appartement']?.toString() ?? 
                         'N/A',
                  color: const Color(0xFF8B5CF6),
                ),
              ],
            ),


            // Action Buttons Section
            _buildActionButtons(context),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    color: Color(0xFF10B981),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  "Actions",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.phone_outlined,
                    label: "Appeler",
                    color: const Color(0xFF3B82F6),
                    onTap: () => _makePhoneCall(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.message_outlined,
                    label: "Message",
                    color: const Color(0xFF10B981),
                    onTap: () => _sendMessage(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.edit_outlined,
                    label: "Modifier",
                    color: const Color(0xFFF59E0B),
                    onTap: () => _editResident(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _makePhoneCall(BuildContext context) {
    final phoneNumber = residentProfile?['phone_number']?.toString() ?? 
                       residentProfile?['phone']?.toString();
    
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      // Show phone call dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Appeler le résident'),
          content: Text('Voulez-vous appeler $phoneNumber ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Here you would implement actual phone calling
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Appel vers $phoneNumber...'),
                    backgroundColor: const Color(0xFF10B981),
                  ),
                );
              },
              child: const Text('Appeler'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Numéro de téléphone non disponible'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _sendMessage(BuildContext context) {
    // Show message dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Envoyer un message'),
        content: const Text('Fonctionnalité de messagerie à implémenter'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _editResident(BuildContext context) {
    // Show edit dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le résident'),
        content: const Text('Fonctionnalité de modification à implémenter'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<_InfoItem> items,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),

          // Section Items
          ...items.asMap().entries.map((entry) {
            final int index = entry.key;
            final _InfoItem item = entry.value;
            final bool isLast = index == items.length - 1;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: !isLast
                    ? const Border(
                        bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                      )
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: item.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(item.icon, color: item.color, size: 18),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.value,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'payé':
      case 'paye':
        return Icons.check_circle_outline;
      case 'en retard':
        return Icons.access_time_outlined;
      case 'impayé':
      case 'impaye':
        return Icons.error_outline;
      default:
        return Icons.info_outline;
    }
  }


  String _getResidenceName(Map<String, dynamic> resident) {
    // Get residence name from syndic's saved residence info
    if (syndicResidenceName != null && syndicResidenceName!.isNotEmpty) {
      print('Using syndic residence name: $syndicResidenceName');
      return syndicResidenceName!;
    }
    
    // First try to get residence name from fetched residence info
    if (residenceInfo != null) {
      final possibleResidenceFields = [
        'name',
        'nom',
        'residence_name',
        'residence_nom',
        'nom_residence',
        'title',
        'label',
        'code',
      ];
      
      for (final field in possibleResidenceFields) {
        final value = residenceInfo![field]?.toString();
        if (value != null && value.isNotEmpty && value != 'null') {
          print('Found residence name in residence info field "$field": $value');
          return value;
        }
      }
    }
    
    // Fallback to resident data fields - prioritize residence-specific fields
    final possibleFields = [
      'residence_name',
      'residence_nom',
      'nom_residence',
      'residence',
      'residence_code',
      'code_residence',
      'residence_id',
      'residence_title',
      'residence_label',
      // Don't include 'name' and 'nom' as they are user names, not residence names
    ];
    
    for (final field in possibleFields) {
      final value = resident[field]?.toString();
      if (value != null && value.isNotEmpty && value != 'null') {
        print('Found residence name in resident field "$field": $value');
        return value;
      }
    }
    
    print('No residence name found. Available resident fields: ${resident.keys.toList()}');
    if (residenceInfo != null) {
      print('Available residence info fields: ${residenceInfo!.keys.toList()}');
    }
    return 'Non spécifiée';
  }


}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
}
