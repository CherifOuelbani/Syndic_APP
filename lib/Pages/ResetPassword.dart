import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import '../components/button.dart';

import 'package:provider/provider.dart';

final _formKeyy = GlobalKey<FormState>();

class ResetPswrd extends StatefulWidget {
  const ResetPswrd({Key? key}) : super(key: key);
  static const String screenRoute = 'Reset_pswrd';

  @override
  _ResetPswrdState createState() => _ResetPswrdState();
}

class _ResetPswrdState extends State<ResetPswrd> {
  final _emailController = TextEditingController();

  String? validateEmail(String? value) {
    Pattern pattern =
        r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
    RegExp regex = RegExp(pattern.toString());
    if (!regex.hasMatch(value!)) {
      return 'Enter Valid Email';
    }
    return null;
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
              Padding(
                padding: const EdgeInsets.only(top: 60, left: 15),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {},
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20, left: 15),
                child: Text(
                  "Réinitialisez votre mot de passe",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color.fromARGB(255, 8, 21, 158),
                    fontSize: 30,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 5, left: 15),
                child: Text(
                  "Veuillez saisir votre adresse email. Nous vous enverrons un code OTP pourréinitialiser votre mot de passe.",
                  style: const TextStyle(
                    fontWeight: FontWeight.w300,
                    color: Colors.black,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(height: 35),
              const Padding(
                padding: EdgeInsets.only(left: 15.0),
                child: Text(
                  'Email',
                  style: TextStyle(
                    fontWeight: FontWeight.w300,
                    color: Colors.black,
                    fontSize: 18,
                  ),
                ),
              ),
              Form(
                key: _formKeyy,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          hintText: "Enter your email",
                          prefixIcon: const Icon(
                            Icons.email,
                            color: Colors.grey,
                          ),
                        ),
                        validator: validateEmail,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 250.0),
              Padding(
                padding: const EdgeInsets.only(left: 15, right: 15, top: 180),
                child: Button(
                  color: const Color(0xFF7152F3),
                  colortext: const Color(0xFFFFFFFF),
                  title: 'Send code',
                  onPressed: () {
                    if (_formKeyy.currentState!.validate()) {
                      // Action locale seulement
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Code envoyé (simulation UI)'),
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
