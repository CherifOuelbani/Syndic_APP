import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/button.dart';
import 'SignUp_Step4.dart';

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

  final TextEditingController _metierController = TextEditingController();
  final TextEditingController _societeController = TextEditingController();
  final TextEditingController _villeController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  // Removed unused ApiService instance; API is called in step 5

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
                  child: const Text(
                    "Détails personnels",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color.fromARGB(255, 8, 21, 158),
                      fontSize: 30,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 10, bottom: 50),
                  child: const Text(
                    "Complétez vos informations professionnelles",
                    style: TextStyle(
                      fontWeight: FontWeight.w300,
                      color: Colors.black,
                      fontSize: 20,
                    ),
                  ),
                ),

                // Métier
                _buildTextField("Métier", _metierController, Icons.work),

                // Société
                _buildTextField("Société", _societeController, Icons.business),

                // Ville
                _buildTextField("Ville", _villeController, Icons.location_city),

                // Description
                _buildTextField(
                  "Description",
                  _descriptionController,
                  Icons.description,
                  maxLines: 3,
                ),

                // Button
                Padding(
                  padding: const EdgeInsets.only(left: 15, top: 100),
                  child: Button(
                    color: const Color.fromRGBO(113, 82, 243, 1),
                    colortext: Colors.white,
                    title: 'Continuer',
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (context) => SignUp4(
                              phone: widget.phone,
                              fullName: widget.fullName,
                              phoneNumber: widget.phoneNumber,
                              metier: _metierController.text.trim(),
                              ville: _villeController.text.trim(),
                              description: _descriptionController.text.trim(),
                            ),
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
    IconData icon, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        maxLines: maxLines,
        keyboardType: TextInputType.text,
        controller: controller,
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          hintText: label,
          prefixIcon: Icon(icon),
        ),
        validator: (value) {
          if (value!.isEmpty) {
            return 'Veuillez entrer $label';
          }
          return null;
        },
      ),
    );
  }
}
