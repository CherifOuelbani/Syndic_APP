import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import '../components/button.dart';
import '../components/pack.dart';
import 'SignUp_Step5.dart';

class SignUp4 extends StatefulWidget {
  // Optional data forwarded from previous steps (resident or prestataire)
  final String? phone;
  final String? fullName;
  final String? phoneNumber;
  final int? nbrBloc;
  final int? nbrAppartement;
  // Prestataire-only fields
  final String? metier;
  final String? ville;
  final String? description;

  const SignUp4({
    super.key,
    this.phone,
    this.fullName,
    this.phoneNumber,
    this.nbrBloc,
    this.nbrAppartement,
    this.metier,
    this.ville,
    this.description,
  });

  @override
  State<SignUp4> createState() => _SignUp4State();
}

class _SignUp4State extends State<SignUp4> {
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
              // Bouton retour
              Padding(
                padding: const EdgeInsets.only(top: 40, left: 10),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_outlined),
                  onPressed: () {},
                ),
              ),

              // Titre
              Padding(
                padding: const EdgeInsets.only(top: 20, left: 10),
                child: Text(
                  "Choisissez votre pack",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color.fromARGB(255, 8, 21, 158),
                    fontSize: 30,
                  ),
                ),
              ),

              // Sous-titre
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

              // Pack gratuit
              Padding(
                padding: const EdgeInsets.only(left: 30, top: 60),
                child: Pack(
                  type: "Mensuel",
                  price: '0',
                  feature: 'here is your features',
                  action: "Acheter",
                  color: Colors.white,
                  colortext: const Color.fromARGB(255, 68, 68, 68),
                ),
              ),

              // Pack Premium
              Padding(
                padding: const EdgeInsets.only(left: 30, top: 20),
                child: Pack(
                  type: "Semestriel",
                  price: '9.99',
                  feature: 'here is your features',
                  action: "Acheter",
                  color: Colors.white,
                  colortext: const Color.fromRGBO(113, 82, 243, 1),
                ),
              ),

              // Pack Business
              Padding(
                padding: const EdgeInsets.only(left: 30, top: 20),
                child: Pack(
                  type: "Annuel",
                  price: '29.99',
                  feature: 'here is your features',
                  action: "Acheter",
                  color: Colors.white,
                  colortext: const Color.fromRGBO(113, 82, 243, 1),
                ),
              ),

              // Bouton continuer
              Padding(
                padding: const EdgeInsets.only(left: 15, top: 50, bottom: 20),
                child: Button(
                  color: const Color.fromRGBO(113, 82, 243, 1),
                  colortext: Colors.white,
                  title: "Continue",
                  onPressed: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (context) => SignUp5(
                          phone: widget.phone,
                          fullName: widget.fullName,
                          phoneNumber: widget.phoneNumber,
                          nbrBloc: widget.nbrBloc,
                          nbrAppartement: widget.nbrAppartement,
                          metier: widget.metier,
                          ville: widget.ville,
                          description: widget.description,
                        ),
                      ),
                    );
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
