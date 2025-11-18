import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Pages/Login.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/button.dart';

import '../components/Dropdown.dart';
import 'SignUp_Step2.dart';
// import '../components/api_service.dart';

class Sign_up_1 extends StatefulWidget {
  const Sign_up_1({super.key});
  static const String screenRoute = 'Signup';

  @override
  State<Sign_up_1> createState() => _Sign_up_1State();
}

class _Sign_up_1State extends State<Sign_up_1> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isPhoneCorrect = false;
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _dropdownController = TextEditingController();
  // Kept for future validation if needed; currently no API call in this step
  // final ApiService _api = ApiService();

  @override
  void initState() {
    super.initState();
    _dropdownController.text = 'Résident';
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(textTheme: GoogleFonts.lexendTextTheme()),
      home: Scaffold(
        body: SingleChildScrollView(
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
                  "Créez votre compte",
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
              // Phone label
              const Padding(
                padding: EdgeInsets.only(top: 100, left: 10),
                child: Text(
                  'Numéro de téléphone',
                  style: TextStyle(
                    fontWeight: FontWeight.w300,
                    color: Colors.black,
                    fontSize: 20,
                  ),
                ),
              ),
              // Phone field
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Form(
                  key: _formKey,
                  child: TextFormField(
                    onChanged: (val) {
                      setState(() {
                        isPhoneCorrect = val.length >= 8 && RegExp(r'^[0-9+\-\s()]+$').hasMatch(val);
                      });
                    },
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      hintText: 'Numéro de téléphone',
                      prefixIcon: const Icon(Icons.phone),
                      suffixIcon: isPhoneCorrect
                          ? const Icon(Icons.done, color: Colors.green)
                          : const Icon(Icons.close_sharp, color: Colors.red),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(
                          color: isPhoneCorrect ? Colors.green : Colors.red,
                          width: 2,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value!.isEmpty || !isPhoneCorrect) {
                        return 'Veuillez entrer un numéro de téléphone valide';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              // Role label
              const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Text(
                  'Role',
                  style: TextStyle(
                    fontWeight: FontWeight.w300,
                    color: Colors.black,
                    fontSize: 20,
                  ),
                ),
              ),
              // Dropdown
              MyDropdown(
                dropdownValue: _dropdownController.text,
                onChanged: (String? newValue) {
                  setState(() {
                    _dropdownController.text = newValue!;
                  });
                },
              ),
              // Already have account
              Padding(
                padding: const EdgeInsets.only(top: 40, left: 100),
                child: Row(
                  children: [
                    Text("Déja inscris ?"),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (context) => const Login(),
                          ),
                        );
                      },
                      child: Text("Se Connecter"),
                    ),
                  ],
                ),
              ),
              // Continue button
              Padding(
                padding: const EdgeInsets.only(left: 15, top: 210),
                child: Button(
                  color: const Color.fromRGBO(113, 82, 243, 1),
                  colortext: Colors.white,
                  title: "Continue",
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final selectedRole = _dropdownController.text.trim();
                      final normalizedRole =
                          selectedRole.toLowerCase().contains('résident')
                          ? 'resident'
                          : 'prestataire';
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => SignUpStep2(
                            phone: _phoneController.text.trim(),
                            role: normalizedRole,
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
    );
  }
}
