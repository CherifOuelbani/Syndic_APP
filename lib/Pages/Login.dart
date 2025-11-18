import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/button.dart';
import '../components/api_service.dart';
import 'HomepageSyndic.dart';
import 'ResidentHomePage.dart';
import 'PrestataireMissionsPage.dart';
import 'SignUp_Step1.dart';

final _formKey = GlobalKey<FormState>();

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);
  static const String screenRoute = 'Login_Page';
  @override
  _LoginState createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool _isChecked = false;
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final ApiService _api = ApiService();
  bool _submitting = false;

  Future<void> _onLoginPressed(BuildContext scaffoldCtx) async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _submitting = true;
      });
      try {
        await _api.loginResident(
          phone: _phoneController.text.trim(),
          password: _passwordController.text,
        );
        if (!mounted) return;
        
        // Small delay to ensure role is saved
        await Future.delayed(const Duration(milliseconds: 100));
        
        final role = await ApiService.getSavedRole();
        print('=== LOGIN NAVIGATION ===');
        print('Retrieved role: $role');
        
        Widget home;
        if (role == null) {
          print('ERROR: No role found, defaulting to HomePageSyndic');
          home = const HomePageSyndic();
        } else {
          switch (role) {
            case 'resident':
              home = const ResidentHomePage();
              print('Navigating to ResidentHomePage');
              break;
            case 'prestataire':
              home = const PrestataireMissionsPage();
              print('Navigating to PrestataireMissionsPage');
              break;
            case 'syndic':
              home = const HomePageSyndic();
              print('Navigating to HomePageSyndic');
              break;
            default:
              home = const HomePageSyndic();
              print('Unknown role: $role, defaulting to HomePageSyndic');
          }
        }
        ScaffoldMessenger.of(
          scaffoldCtx,
        ).showSnackBar(const SnackBar(content: Text('Connexion réussie')));
        Navigator.of(scaffoldCtx).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => home),
          (route) => false,
        );
      } catch (e, st) {
        if (!mounted) return;
        print('loginResident error: $e');
        print(st);
        ScaffoldMessenger.of(
          scaffoldCtx,
        ).showSnackBar(SnackBar(content: Text('Connexion échouée: $e')));
      } finally {
        if (mounted) {
          setState(() {
            _submitting = false;
          });
        }
      }
    }
  }

  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer un numéro de téléphone';
    }
    if (value.length < 8) {
      return 'Le numéro de téléphone doit contenir au moins 8 chiffres';
    }
    if (!RegExp(r'^[0-9+\-\s()]+$').hasMatch(value)) {
      return 'Format de numéro de téléphone invalide';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(textTheme: GoogleFonts.lexendTextTheme()),
      home: Scaffold(
        body: Builder(
          builder: (scaffoldCtx) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bouton retour
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {},
                  ),
                ),

                // Titre
                const Padding(
                  padding: EdgeInsets.only(top: 3, left: 15),
                  child: Text(
                    'Bienvenue à nouveau !',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color.fromARGB(255, 8, 21, 158),
                      fontSize: 30,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 5, left: 15),
                  child: Text(
                    'Simplifiez la vie en résidence',
                    style: TextStyle(
                      fontWeight: FontWeight.w300,
                      color: Colors.black,
                      fontSize: 18,
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                // Champ téléphone
                const Padding(
                  padding: EdgeInsets.only(left: 15.0),
                  child: Text(
                    'Numéro de téléphone',
                    style: TextStyle(
                      fontWeight: FontWeight.w300,
                      color: Colors.black,
                      fontSize: 18,
                    ),
                  ),
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            hintText: "Entrez votre numéro de téléphone",
                            prefixIcon: const Icon(
                              Icons.phone,
                              color: Colors.grey,
                            ),
                          ),
                          validator: validatePhone,
                        ),
                      ),

                      // Champ mot de passe
                      const Padding(
                        padding: EdgeInsets.only(left: 15.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Mot de passe',
                            style: TextStyle(
                              fontWeight: FontWeight.w300,
                              color: Colors.black,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            hintText: "Enter your password",
                            prefixIcon: const Icon(
                              Icons.lock,
                              color: Colors.grey,
                            ),
                          ),
                          validator: (password) => password!.length < 8
                              ? 'Please enter a valid password'
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),

                // Remember me & forgot password
                Padding(
                  padding: const EdgeInsets.only(bottom: 33),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _isChecked,
                        onChanged: (newValue) {
                          setState(() {
                            _isChecked = newValue!;
                          });
                        },
                      ),
                      const Text(
                        'Se souvenir de moi',
                        style: TextStyle(
                          fontWeight: FontWeight.w100,
                          color: Colors.black,
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          'Mot de passe oublié ??',
                          style: TextStyle(
                            fontWeight: FontWeight.w100,
                            color: Color.fromARGB(255, 8, 21, 158),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bouton Login
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Button(
                    color: const Color(0xFF7152F3),
                    colortext: const Color(0xFFFFFFFF),
                    title: 'Log In',
                    onPressed: () {
                      if (_submitting) return;
                      _onLoginPressed(scaffoldCtx);
                    },
                  ),
                ),

                // Bouton texte pour s'inscrire
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const Sign_up_1()),
                        );
                      },
                      child: const Text(
                        'Créer un compte ?',
                        style: TextStyle(
                          color: Color.fromARGB(255, 8, 21, 158),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
