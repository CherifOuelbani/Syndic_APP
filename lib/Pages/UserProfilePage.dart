import 'package:flutter/material.dart';
import '../components/api_service.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  Map<String, dynamic>? userProfile;
  bool isLoading = true;
  String? error;
  String? userRole;
  bool isEditing = false;
  String? residenceName;
  String? residenceCode;

  // Text controllers for editing
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _nbrBlocController;
  late TextEditingController _nbrAppartementController;
  late TextEditingController _metierController;
  late TextEditingController _villeController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadUserProfile();
  }

  void _initializeControllers() {
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _nbrBlocController = TextEditingController();
    _nbrAppartementController = TextEditingController();
    _metierController = TextEditingController();
    _villeController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _nbrBlocController.dispose();
    _nbrAppartementController.dispose();
    _metierController.dispose();
    _villeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      userRole = await ApiService.getSavedRole();
      print('User role: $userRole'); // Debug log

      if (userRole == null) {
        throw Exception('No user role found. User might not be logged in.');
      }

      // For now, show a basic profile since the backend endpoints might not be ready
      // This will be replaced when the backend profile endpoints are implemented
      final basicProfile = {
        'name': _getDefaultName(),
        'email':
            'email@example.com', // This would come from login in a real implementation
        'phone_number': 'Non disponible',
        'created_at': DateTime.now().toIso8601String(),
      };

      // Add role-specific fields
      if (userRole == 'prestataire') {
        basicProfile['metier'] = 'Prestataire de services';
        basicProfile['ville'] = 'Non spécifié';
        basicProfile['description'] = 'Aucune description disponible';
      } else if (userRole == 'resident') {
        basicProfile['nbr_bloc'] = 'Non spécifié';
        basicProfile['nbr_appartement'] = 'Non spécifié';
      }

      setState(() {
        userProfile = basicProfile;
        isLoading = false;
      });

      // Try to get real profile data in the background (for future implementation)
      _tryLoadRealProfile();
    } catch (e, stackTrace) {
      print('Error loading profile: $e'); // Debug log
      print('Stack trace: $stackTrace'); // Debug log
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  String _getDefaultName() {
    switch (userRole) {
      case 'resident':
        return 'Résident';
      case 'prestataire':
        return 'Prestataire';
      case 'syndic':
        return 'Syndic de copropriété';
      default:
        return 'Utilisateur';
    }
  }

  Future<void> _tryLoadRealProfile() async {
    try {
      final api = ApiService();
      final profile = await api.getUserProfile();
      print('Real profile data loaded: $profile'); // Debug log

      // Load residence information from saved data
      residenceName = await api.getSavedResidenceName();
      residenceCode = await api.getSavedResidenceCode();
      print('=== LOADED RESIDENCE INFO IN USER PROFILE ===');
      print('Residence Name: $residenceName');
      print('Residence Code: $residenceCode');

      // Update with real data if available
      setState(() {
        userProfile = profile;
      });

      // Populate controllers with profile data
      _populateControllers();
    } catch (e) {
      print('Real profile not available: $e'); // Debug log
      // Keep the basic profile we already have
    }
  }

  void _populateControllers() {
    if (userProfile != null) {
      _nameController.text = userProfile!['name']?.toString() ?? '';
      _emailController.text = userProfile!['email']?.toString() ?? '';
      _phoneController.text = userProfile!['phone_number']?.toString() ?? '';
      _nbrBlocController.text = userProfile!['nbr_bloc']?.toString() ?? '';
      _nbrAppartementController.text =
          userProfile!['nbr_appartement']?.toString() ?? '';
      _metierController.text = userProfile!['metier']?.toString() ?? '';
      _villeController.text = userProfile!['ville']?.toString() ?? '';
      _descriptionController.text =
          userProfile!['description']?.toString() ?? '';
    }
  }

  void _toggleEditMode() {
    setState(() {
      isEditing = !isEditing;
    });

    if (!isEditing) {
      // If canceling edit, repopulate controllers with original data
      _populateControllers();
    }
  }

  Future<void> _saveProfile() async {
    if (userProfile == null) return;

    try {
      // Show loading
      setState(() {
        isLoading = true;
      });

      // Prepare updated data - only send fields that can be updated
      final updatedData = <String, dynamic>{
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone_number': _phoneController.text.trim(),
      };

      // Add role-specific fields
      if (userRole == 'resident') {
        updatedData['nbr_bloc'] = _nbrBlocController.text.trim();
        updatedData['nbr_appartement'] = _nbrAppartementController.text.trim();
      } else if (userRole == 'prestataire') {
        updatedData['metier'] = _metierController.text.trim();
        updatedData['ville'] = _villeController.text.trim();
        updatedData['description'] = _descriptionController.text.trim();
      }

      print('=== SENDING PROFILE UPDATE ===');
      print('Updated data: $updatedData');

      // Call API to update profile
      final api = ApiService();
      final updatedProfile = await api.updateUserProfile(updatedData);

      // Update local data with server response
      setState(() {
        userProfile = updatedProfile;
        isEditing = false;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil mis à jour avec succès'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      print('=== PROFILE UPDATE ERROR ===');
      print('Error: $e');

      String errorMessage = 'Erreur lors de la mise à jour';
      if (e.toString().contains('422')) {
        errorMessage = 'Données invalides. Vérifiez les informations saisies.';
      } else if (e.toString().contains('401')) {
        errorMessage = 'Session expirée. Veuillez vous reconnecter.';
      } else if (e.toString().contains('500')) {
        errorMessage = 'Erreur serveur. Veuillez réessayer plus tard.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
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
          "Mon Profil",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Color(0xFF1E293B),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (userProfile != null) ...[
            if (isEditing) ...[
              IconButton(
                onPressed: _saveProfile,
                icon: const Icon(Icons.save, color: Color(0xFF10B981)),
                tooltip: 'Sauvegarder',
              ),
              IconButton(
                onPressed: _toggleEditMode,
                icon: const Icon(Icons.close, color: Color(0xFFEF4444)),
                tooltip: 'Annuler',
              ),
            ] else ...[
              IconButton(
                onPressed: _toggleEditMode,
                icon: const Icon(Icons.edit, color: Color(0xFF3B82F6)),
                tooltip: 'Modifier',
              ),
            ],
          ],
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? _buildErrorState()
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Header Card
                    _buildProfileHeader(),
                    const SizedBox(height: 24),

                    // Notice Card

                    // Personal Information Section
                    _buildInfoSection(
                      title: "Informations personnelles",
                      icon: Icons.person_outline,
                      color: const Color(0xFF3B82F6),
                      items: _buildPersonalInfoItems(),
                    ),

                    const SizedBox(height: 16),

                    // Contact Information Section
                    _buildInfoSection(
                      title: "Informations de contact",
                      icon: Icons.contact_phone_outlined,
                      color: const Color(0xFF10B981),
                      items: _buildContactInfoItems(),
                    ),

                    if (userRole == 'prestataire') ...[
                      const SizedBox(height: 16),
                      // Professional Information Section (for prestataire)
                      _buildInfoSection(
                        title: "Informations professionnelles",
                        icon: Icons.work_outline,
                        color: const Color(0xFF8B5CF6),
                        items: _buildProfessionalInfoItems(),
                      ),
                    ],

                    if (userRole == 'resident') ...[
                      const SizedBox(height: 16),
                      // Residence Name Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              spreadRadius: 0,
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF59E0B).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.apartment_outlined,
                                color: Color(0xFFF59E0B),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Résidence",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    residenceName ??
                                        residenceCode ??
                                        userProfile?['residence_name']
                                            ?.toString() ??
                                        userProfile?['residence_code']
                                            ?.toString() ??
                                        "Résidence non spécifiée",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Residence Information Section (for resident)
                      _buildInfoSection(
                        title: "Informations logement",
                        icon: Icons.home_outlined,
                        color: const Color(0xFFF59E0B),
                        items: _buildResidenceInfoItems(),
                      ),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: Color(0xFFEF4444),
                size: 48,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Erreur de chargement",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Impossible de charger les informations du profil",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadUserProfile,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text(
                "Réessayer",
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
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

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _getGradientColors(),
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _getGradientColors()[0].withOpacity(0.3),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_getRoleIcon(), color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userProfile?['name']?.toString() ?? 'Utilisateur',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getRoleDisplayName(),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            userProfile?['email']?.toString() ?? 'Email non disponible',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white60,
              fontWeight: FontWeight.w400,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.edit_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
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
          ...items,
        ],
      ),
    );
  }

  List<Widget> _buildPersonalInfoItems() {
    return [
      _buildInfoItem(
        icon: Icons.badge_outlined,
        label: "Nom complet",
        value: userProfile?['name']?.toString() ?? 'Non disponible',
        color: const Color(0xFF3B82F6),
        controller: _nameController,
        isEditable: true,
      ),
      if (userProfile?['created_at'] != null)
        _buildInfoItem(
          icon: Icons.calendar_today_outlined,
          label: "Membre depuis",
          value: _formatDate(userProfile!['created_at']),
          color: const Color(0xFF3B82F6),
        ),
    ];
  }

  List<Widget> _buildContactInfoItems() {
    return [
      _buildInfoItem(
        icon: Icons.email_outlined,
        label: "Email",
        value: userProfile?['email']?.toString() ?? 'Non disponible',
        color: const Color(0xFF10B981),
        controller: _emailController,
        isEditable: true,
      ),
      _buildInfoItem(
        icon: Icons.phone_outlined,
        label: "Téléphone",
        value: userProfile?['phone_number']?.toString() ?? 'Non disponible',
        color: const Color(0xFF10B981),
        controller: _phoneController,
        isEditable: true,
      ),
    ];
  }

  List<Widget> _buildProfessionalInfoItems() {
    return [
      _buildInfoItem(
        icon: Icons.work_outline,
        label: "Métier",
        value: userProfile?['metier']?.toString() ?? 'Non spécifié',
        color: const Color(0xFF8B5CF6),
        controller: _metierController,
        isEditable: true,
      ),
      _buildInfoItem(
        icon: Icons.location_city_outlined,
        label: "Ville",
        value: userProfile?['ville']?.toString() ?? 'Non spécifiée',
        color: const Color(0xFF8B5CF6),
        controller: _villeController,
        isEditable: true,
      ),
      _buildInfoItem(
        icon: Icons.description_outlined,
        label: "Description",
        value: userProfile?['description']?.toString() ?? 'Aucune description',
        color: const Color(0xFF8B5CF6),
        controller: _descriptionController,
        isEditable: true,
        maxLines: 3,
      ),
    ];
  }

  List<Widget> _buildResidenceInfoItems() {
    return [
      _buildInfoItem(
        icon: Icons.domain_outlined,
        label: "Bloc",
        value: userProfile?['nbr_bloc']?.toString() ?? 'Non spécifié',
        color: const Color(0xFFF59E0B),
        controller: _nbrBlocController,
        isEditable: true,
      ),
      _buildInfoItem(
        icon: Icons.door_front_door_outlined,
        label: "Appartement",
        value: userProfile?['nbr_appartement']?.toString() ?? 'Non spécifié',
        color: const Color(0xFFF59E0B),
        controller: _nbrAppartementController,
        isEditable: true,
      ),
    ];
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    TextEditingController? controller,
    bool isEditable = false,
    int maxLines = 1,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                if (isEditable && isEditing && controller != null)
                  TextFormField(
                    controller: controller,
                    maxLines: maxLines,
                    decoration: InputDecoration(
                      hintText: value,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF3B82F6)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  )
                else
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1E293B),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getGradientColors() {
    switch (userRole) {
      case 'resident':
        return [const Color(0xFF667EEA), const Color(0xFF06B6D4)];
      case 'prestataire':
        return [const Color(0xFF8B5CF6), const Color(0xFFEC4899)];
      case 'syndic':
        return [const Color(0xFF667EEA), const Color(0xFF764BA2)];
      default:
        return [const Color(0xFF667EEA), const Color(0xFF06B6D4)];
    }
  }

  String _getRoleDisplayName() {
    switch (userRole) {
      case 'resident':
        return 'Résident';
      case 'prestataire':
        return 'Prestataire';
      case 'syndic':
        return 'Syndic de copropriété';
      default:
        return 'Utilisateur';
    }
  }

  IconData _getRoleIcon() {
    switch (userRole) {
      case 'resident':
        return Icons.person_outline;
      case 'prestataire':
        return Icons.work_outline;
      case 'syndic':
        return Icons.admin_panel_settings_outlined;
      default:
        return Icons.person_outline;
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Non disponible';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Non disponible';
    }
  }
}
