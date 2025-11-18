import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/button.dart';
import '../components/api_service.dart';
import 'ResidentHomePage.dart';
import 'PrestataireMissionsPage.dart';

class SignUp5 extends StatefulWidget {
  final String? phone;
  final String? fullName;
  final String? phoneNumber;
  final String? residenceCode;
  final int? nbrBloc;
  final int? nbrAppartement;
  // Prestataire-only fields
  final String? metier;
  final String? ville;
  final String? description;

  const SignUp5({
    super.key,
    this.phone,
    this.fullName,
    this.phoneNumber,
    this.residenceCode,
    this.nbrBloc,
    this.nbrAppartement,
    this.metier,
    this.ville,
    this.description,
  });

  @override
  State<SignUp5> createState() => _SignUp5State();
}

class _SignUp5State extends State<SignUp5> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isPasswordStrong(String password) {
    String pattern =
        r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$';
    return RegExp(pattern).hasMatch(password);
  }

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureText = true;
  final ApiService _api = ApiService();
  bool _submitting = false;

  // Method to navigate to role-specific home page
  void _navigateToHomePage(BuildContext context) {
    // Determine role based on available fields
    final bool isPrestataire = (widget.metier != null || 
                               widget.ville != null || 
                               widget.description != null);
    
    print('=== NAVIGATING TO HOME PAGE ===');
    print('Is Prestataire: $isPrestataire');
    print('Metier: ${widget.metier}');
    print('Ville: ${widget.ville}');
    print('Description: ${widget.description}');
    
    Widget homePage;
    if (isPrestataire) {
      homePage = const PrestataireMissionsPage();
      print('Navigating to PrestataireMissionsPage');
    } else {
      homePage = const ResidentHomePage();
      print('Navigating to ResidentHomePage');
    }
    
    // Navigate to home page and clear the entire navigation stack
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => homePage),
      (route) => false,
    );
    
    print('Navigation completed');
  }

  Future<void> _onFinishPressed(BuildContext scaffoldCtx) async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _submitting = true;
      });
      try {
        // Two possible flows: resident or prestataire based on provided fields
        final bool isPrestataire =
            (widget.metier != null ||
            widget.ville != null ||
            widget.description != null);
        if (isPrestataire) {
          if (widget.phone == null ||
              widget.fullName == null ||
              widget.phoneNumber == null ||
              widget.metier == null ||
              widget.ville == null ||
              widget.description == null) {
            if (!mounted) return;
            ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
              const SnackBar(
                content: Text('Informations prestataire manquantes.'),
              ),
            );
            return;
          }
          await _api.registerPrestataire(
            name: widget.fullName!,
            phone: widget.phone!,
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
            phoneNumber: widget.phoneNumber!,
            metier: widget.metier!,
            ville: widget.ville!,
            description: widget.description!,
          );
        } else {
          if (widget.phone == null ||
              widget.fullName == null ||
              widget.nbrBloc == null ||
              widget.nbrAppartement == null) {
            if (!mounted) return;
            ScaffoldMessenger.of(scaffoldCtx).showSnackBar(
              const SnackBar(
                content: Text('Informations résidents manquantes.'),
              ),
            );
            return;
          }
          await _api.registerResident(
            name: widget.fullName!,
            phone: widget.phone!,
            password: _passwordController.text,
            passwordConfirmation: _confirmPasswordController.text,
            residenceCode: widget.residenceCode!,
            nbrBloc: widget.nbrBloc!,
            nbrAppartement: widget.nbrAppartement!,
          );
        }
        // You can inspect response for any flags/messages if provided by backend
        // e.g., final message = response['message']?.toString();
        if (!mounted) return;
        
        print('=== REGISTRATION SUCCESSFUL ===');
        print('About to show success message and navigate to home page');
        
        ScaffoldMessenger.of(
          scaffoldCtx,
        ).showSnackBar(const SnackBar(content: Text('Inscription réussie')));
        
        // Navigate to role-specific home page
        print('Calling _navigateToHomePage...');
        _navigateToHomePage(scaffoldCtx);
      } catch (e, st) {
        if (!mounted) return;
        print('registerResident error: $e');
        print(st);
        ScaffoldMessenger.of(
          scaffoldCtx,
        ).showSnackBar(SnackBar(content: Text('Inscription échouée: $e')));
      } finally {
        if (mounted) {
          setState(() {
            _submitting = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(textTheme: GoogleFonts.lexendTextTheme()),
      home: Scaffold(
        body: Builder(
          builder: (scaffoldCtx) => SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bouton retour
                  Padding(
                    padding: const EdgeInsets.only(top: 40, left: 10),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_outlined),
                      onPressed: () {
                        Navigator.pop(scaffoldCtx);
                      },
                    ),
                  ),

                  // Titre
                  Padding(
                    padding: const EdgeInsets.only(top: 20, left: 10),
                    child: Text(
                      "Saisissez votre mot de passe",
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color.fromARGB(255, 8, 21, 158),
                        fontSize: 30,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      "Simplifiez la vie en résidence",
                      style: const TextStyle(
                        fontWeight: FontWeight.w300,
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                  ),

                  // Champ mot de passe
                  Padding(
                    padding: const EdgeInsets.only(left: 10, top: 90),
                    child: Text(
                      "Mot de passe",
                      style: const TextStyle(
                        fontWeight: FontWeight.w300,
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      keyboardType: TextInputType.visiblePassword,
                      controller: _passwordController,
                      obscureText: _obscureText,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        hintText: "Mot de passe",
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureText
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureText = !_obscureText;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a password';
                        } else if (!_isPasswordStrong(value)) {
                          return 'Password must contain at least 8 characters,\nincluding uppercase letters, lowercase letters,\nnumbers, and special characters.';
                        }
                        return null;
                      },
                    ),
                  ),

                  // Champ confirmation
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Text(
                      "Confirmer mot de passe",
                      style: const TextStyle(
                        fontWeight: FontWeight.w300,
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextFormField(
                      keyboardType: TextInputType.visiblePassword,
                      controller: _confirmPasswordController,
                      obscureText: _obscureText,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        hintText: "Confirmer mot de passe",
                        prefixIcon: const Icon(Icons.password),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureText
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureText = !_obscureText;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please confirm your password';
                        } else if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                  ),

                  // Bouton Finish
                  Padding(
                    padding: const EdgeInsets.only(left: 15, top: 300),
                    child: Button(
                      color: const Color.fromRGBO(113, 82, 243, 1),
                      colortext: Colors.white,
                      title: "Terminer",
                      onPressed: () {
                        if (_submitting) return;
                        _onFinishPressed(scaffoldCtx);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
