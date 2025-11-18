import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Pages/SignUp_Step1.dart';

import 'package:google_fonts/google_fonts.dart';
import '../components/button.dart';
// import '../components/api_service.dart';
import 'SignUp_Step3(resident).dart' as resident_step;
import 'SignUp_Step3(prestataire).dart' as prestataire_step;

class SignUpStep2 extends StatefulWidget {
  final String phone;
  final String role;
  const SignUpStep2({super.key, required this.phone, required this.role});

  @override
  State<SignUpStep2> createState() => _SignUpStep2State();
}

class _SignUpStep2State extends State<SignUpStep2> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  // Kept for future validation if needed; currently no API call in this step
  // final ApiService _api = ApiService();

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
                    onPressed: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => const Sign_up_1(),
                        ),
                      );
                    },
                  ),
                ),
                // Title
                Padding(
                  padding: const EdgeInsets.only(top: 20, left: 10),
                  child: Text(
                    "Créez votre compte",
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color.fromARGB(255, 8, 21, 158),
                      fontSize: 30,
                    ),
                  ),
                ),
                // Subtitle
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
                const SizedBox(height: 100),
                // Full name
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Text(
                    "Nom complet",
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
                    keyboardType: TextInputType.name,
                    controller: _fullNameController,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      hintText: "Nom complet",
                      prefixIcon: const Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Veuillez entrer votre nom complet';
                      }
                      return null;
                    },
                  ),
                ),
                // Continue button
                Padding(
                  padding: const EdgeInsets.only(left: 15, top: 180),
                  child: Button(
                    color: const Color.fromRGBO(113, 82, 243, 1),
                    colortext: Colors.white,
                    title: "Continuer",
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final isResident = widget.role.toLowerCase().contains(
                          'resident',
                        );
                        final next = isResident
                            ? resident_step.SignUpStep3(
                                phone: widget.phone,
                                role: widget.role,
                                fullName: _fullNameController.text.trim(),
                                phoneNumber: widget.phone, // Use the phone from Step 1
                              )
                            : prestataire_step.SignUpStep3(
                                phone: widget.phone,
                                role: widget.role,
                                fullName: _fullNameController.text.trim(),
                                phoneNumber: widget.phone, // Use the phone from Step 1
                              );

                        Navigator.push(
                          context,
                          CupertinoPageRoute(builder: (context) => next),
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
}
