import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import '../components/button.dart';
import '../components/api_service.dart';
import 'SignUp_Step5.dart';

class SignUpStep3 extends StatefulWidget {
  final String phone;
  final String role;
  final String fullName;
  final String phoneNumber;

  const SignUpStep3({
    super.key,
    required this.phone,
    required this.role,
    required this.fullName,
    required this.phoneNumber,
  });

  @override
  State<SignUpStep3> createState() => _SignUpStep3State();
}

class _SignUpStep3State extends State<SignUpStep3> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _residenceCodeController = TextEditingController();
  
  final ApiService _api = ApiService();
  
  List<Map<String, dynamic>> _availableBlocks = [];
  List<Map<String, dynamic>> _availableApartments = [];
  
  int? _selectedBlock;
  int? _selectedApartment;
  
  bool _isLoadingBlocks = false;
  bool _isLoadingApartments = false;
  bool _isValidatingCode = false;
  String? _residenceCodeError;

  @override
  void initState() {
    super.initState();
    _residenceCodeController.addListener(_onResidenceCodeChanged);
  }

  @override
  void dispose() {
    _residenceCodeController.removeListener(_onResidenceCodeChanged);
    _residenceCodeController.dispose();
    super.dispose();
  }

  // Helper method to safely show SnackBar
  void _showSnackBar(String message, {Color backgroundColor = Colors.blue}) {
    if (mounted && context.mounted) {
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
            duration: const Duration(seconds: 2),
          ),
        );
      } catch (e) {
        print('Error showing SnackBar: $e');
      }
    }
  }

  void _onResidenceCodeChanged() {
    // Clear previous errors
    setState(() {
      _residenceCodeError = null;
    });

    // Debounce the validation to avoid too many API calls
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted && _residenceCodeController.text.trim().isNotEmpty) {
        _validateResidenceCode();
      } else if (mounted) {
        setState(() {
          _availableBlocks = [];
          _availableApartments = [];
          _selectedBlock = null;
          _selectedApartment = null;
          _isLoadingBlocks = false;
          _isValidatingCode = false;
        });
      }
    });
  }

  Future<void> _validateResidenceCode() async {
    setState(() {
      _isValidatingCode = true;
      _residenceCodeError = null;
    });

    try {
      // First validate the residence code
      final isValidCode = await _api.validateResidenceCode(_residenceCodeController.text.trim());
      if (!isValidCode) {
        if (mounted) {
          setState(() {
            _residenceCodeError = 'Code de résidence invalide';
            _isValidatingCode = false;
            _availableBlocks = [];
            _availableApartments = [];
            _selectedBlock = null;
            _selectedApartment = null;
          });
        }
        return;
      }

      // If valid, load available blocks
      await _loadAvailableBlocks();
    } catch (e) {
      print('Error validating residence code: $e');
      if (mounted) {
        setState(() {
          _residenceCodeError = 'Erreur de validation du code';
          _isValidatingCode = false;
        });
      }
    }
  }

  Future<void> _loadAvailableBlocks() async {
    setState(() {
      _isLoadingBlocks = true;
      _availableBlocks = [];
      _availableApartments = [];
      _selectedBlock = null;
      _selectedApartment = null;
    });

    try {
      final blocks = await _api.getAvailableBlocks(residenceCode: _residenceCodeController.text.trim());
      if (mounted) {
        setState(() {
          _availableBlocks = blocks;
          _isLoadingBlocks = false;
          _isValidatingCode = false;
        });
        
        // Show success message
        if (blocks.isNotEmpty) {
          _showSnackBar('Code valide! ${blocks.length} bloc(s) disponible(s)', backgroundColor: Colors.green);
        } else {
          _showSnackBar('Aucun bloc disponible dans cette résidence', backgroundColor: Colors.orange);
        }
      }
    } catch (e) {
      print('Error loading blocks: $e');
      if (mounted) {
        setState(() {
          _isLoadingBlocks = false;
          _isValidatingCode = false;
          _residenceCodeError = 'Erreur lors du chargement des blocs';
        });
        _showSnackBar('Erreur lors du chargement des blocs', backgroundColor: Colors.red);
      }
    }
  }

  Future<void> _loadAvailableApartments(int blockNumber) async {
    setState(() {
      _isLoadingApartments = true;
      _selectedApartment = null;
      _availableApartments = [];
    });

    try {
      final apartments = await _api.getAvailableApartments(
        blockNumber, 
        residenceCode: _residenceCodeController.text.trim()
      );
      if (mounted) {
        setState(() {
          _availableApartments = apartments;
          _isLoadingApartments = false;
        });
        
        // Show success message
        if (apartments.isNotEmpty) {
          _showSnackBar('${apartments.length} appartement(s) disponible(s) dans le bloc $blockNumber', backgroundColor: Colors.green);
        } else {
          _showSnackBar('Aucun appartement disponible dans ce bloc', backgroundColor: Colors.orange);
        }
      }
    } catch (e) {
      print('Error loading apartments: $e');
      if (mounted) {
        setState(() {
          _isLoadingApartments = false;
        });
        
        // Show error message
        _showSnackBar('Erreur lors du chargement des appartements', backgroundColor: Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(textTheme: GoogleFonts.lexendTextTheme()),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                Padding(
                  padding: const EdgeInsets.only(top: 40, left: 10),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_outlined),
                    onPressed: () {},
                  ),
                ),

                // Title
                Padding(
                  padding: const EdgeInsets.only(top: 20, left: 10),
                  child: Text(
                    "Détails personnels",
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color.fromARGB(255, 8, 21, 158),
                      fontSize: 30,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 50),
                  child: Text(
                    "Vivez votre résidence en toute sérénité",
                    style: const TextStyle(
                      fontWeight: FontWeight.w300,
                      color: Colors.black,
                      fontSize: 20,
                    ),
                  ),
                ),

                // Résidence Code
                _buildTextField("Code de résidence", _residenceCodeController, Icons.home_work),

                // Bloc Dropdown
                _buildBlockDropdown(),

                // Appartement Dropdown
                _buildApartmentDropdown(),

                // Statut

                // Summary Section
                if (_selectedBlock != null && _selectedApartment != null)
                  Container(
                    margin: const EdgeInsets.all(15),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Sélection confirmée',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.green[700],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Code résidence: ${_residenceCodeController.text.trim()}',
                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                        ),
                        Text(
                          'Bloc: $_selectedBlock',
                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                        ),
                        Text(
                          'Appartement: $_selectedApartment',
                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),

                // Button
                Padding(
                  padding: const EdgeInsets.only(left: 15, top: 20),
                  child: Button(
                    color: const Color.fromRGBO(113, 82, 243, 1),
                    colortext: Colors.white,
                    title: 'Continuer',
                    onPressed: () async {
                      if (_formKey.currentState!.validate() && 
                          _selectedBlock != null && 
                          _selectedApartment != null) {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (context) => SignUp5(
                              phone: widget.phone,
                              fullName: widget.fullName,
                              phoneNumber: widget.phoneNumber,
                              residenceCode: _residenceCodeController.text.trim(),
                              nbrBloc: _selectedBlock!,
                              nbrAppartement: _selectedApartment!,
                            ),
                          ),
                        );
                      } else if (_selectedBlock == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Veuillez sélectionner un bloc'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      } else if (_selectedApartment == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Veuillez sélectionner un appartement'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        keyboardType: TextInputType.text,
        controller: controller,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          hintText: label,
          prefixIcon: Icon(icon),
          suffixIcon: _isValidatingCode
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: Padding(
                    padding: EdgeInsets.all(12.0),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : _residenceCodeError != null
                  ? const Icon(Icons.error, color: Colors.red)
                  : _availableBlocks.isNotEmpty
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
          errorText: _residenceCodeError,
        ),
        validator: (value) {
          if (value!.isEmpty) {
            return 'Veuillez entrer $label';
          }
          if (_residenceCodeError != null) {
            return _residenceCodeError;
          }
          return null;
        },
      ),
    );
  }

  Widget _buildBlockDropdown() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: DropdownButtonFormField<int>(
        value: _selectedBlock,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          hintText: "Sélectionner un bloc",
          prefixIcon: const Icon(Icons.apartment),
        ),
        items: _residenceCodeController.text.trim().isEmpty
            ? [
                const DropdownMenuItem<int>(
                  value: null,
                  child: Text("Entrez d'abord le code de résidence"),
                )
              ]
            : _isValidatingCode || _isLoadingBlocks
                ? [
                    const DropdownMenuItem<int>(
                      value: null,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text("Chargement des blocs..."),
                        ],
                      ),
                    )
                  ]
                : _availableBlocks.isEmpty
                    ? [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text("Aucun bloc disponible"),
                        )
                      ]
                    : _availableBlocks.map((block) {
                        return DropdownMenuItem<int>(
                          value: block['number'],
                          child: Row(
                            children: [
                              Icon(Icons.apartment, size: 16, color: Colors.blue),
                              SizedBox(width: 8),
                              Text("Bloc ${block['number']}"),
                              if (block['available_apartments'] != null) ...[
                                SizedBox(width: 4),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    "${block['available_apartments']} disponibles",
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.green[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _selectedBlock = value;
            });
            _loadAvailableApartments(value);
          }
        },
        validator: (value) {
          if (value == null) {
            return 'Veuillez sélectionner un bloc';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildApartmentDropdown() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: DropdownButtonFormField<int>(
        value: _selectedApartment,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          hintText: _selectedBlock == null 
              ? "Sélectionnez d'abord un bloc"
              : _isLoadingApartments 
                  ? "Chargement des appartements..."
                  : "Sélectionner un appartement",
          prefixIcon: const Icon(Icons.meeting_room),
        ),
        items: _residenceCodeController.text.trim().isEmpty
            ? [
                const DropdownMenuItem<int>(
                  value: null,
                  child: Text("Entrez d'abord le code de résidence"),
                )
              ]
            : _selectedBlock == null
                ? [
                    const DropdownMenuItem<int>(
                      value: null,
                      child: Text("Sélectionnez d'abord un bloc"),
                    )
                  ]
                : _isLoadingApartments
                    ? [
                        const DropdownMenuItem<int>(
                          value: null,
                          child: Text("Chargement des appartements..."),
                        )
                      ]
                    : _availableApartments.isEmpty
                        ? [
                            const DropdownMenuItem<int>(
                              value: null,
                              child: Text("Aucun appartement disponible"),
                            )
                          ]
                        : _availableApartments.map((apartment) {
                            return DropdownMenuItem<int>(
                              value: apartment['number'],
                              child: Row(
                                children: [
                                  Icon(Icons.home, size: 16, color: Colors.green),
                                  SizedBox(width: 8),
                                  Text("Appartement ${apartment['number']}"),
                                  if (apartment['floor'] != null) ...[
                                    SizedBox(width: 4),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        "Étage ${apartment['floor']}",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.blue[700],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          }).toList(),
        onChanged: _residenceCodeController.text.trim().isEmpty || 
                   _selectedBlock == null || 
                   _isLoadingApartments ||
                   _availableApartments.isEmpty
            ? null
            : (value) {
                setState(() {
                  _selectedApartment = value;
                });
              },
        validator: (value) {
          if (value == null) {
            return 'Veuillez sélectionner un appartement';
          }
          return null;
        },
      ),
    );
  }
}
