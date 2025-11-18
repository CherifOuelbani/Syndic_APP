import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/Pages/ModifyPassword.dart';
import 'package:flutter_application_1/Pages/ResetPassword.dart';

import 'package:google_fonts/google_fonts.dart';

import '../components/button.dart';

import 'package:provider/provider.dart';

class OTPpage extends StatefulWidget {
  final String email;
  const OTPpage({Key? key, required this.email}) : super(key: key);
  static const String screenRoute = 'OTP';

  @override
  State<OTPpage> createState() => _OTPpageState();
}

class _OTPpageState extends State<OTPpage> {
  List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  List<String> _otpDigits = List.filled(6, '');

  @override
  void dispose() {
    _focusNodes.forEach((node) => node.dispose());
    super.dispose();
  }

  void _simulateOtpVerification() {
    final otp = _otpDigits.join();
    if (otp.length == 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OTP "$otp" saisi (simulation UI)')),
      );
      Navigator.pushNamed(
        context,
        Modify.screenRoute,
        arguments: {'email': widget.email},
      );
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Erreur"),
            content: Text("Erreur , OTP échoué"),
            actions: [
              TextButton(
                child: Text("OK"),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          );
        },
      );
    }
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
                  icon: Icon(Icons.arrow_back),
                  onPressed: () {
                    Navigator.pushNamed(context, ResetPswrd.screenRoute);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10, left: 15),
                child: Text(
                  "Entrez OTP code",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color.fromARGB(255, 8, 21, 158),
                    fontSize: 30,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 5, left: 15),
                child: Text(
                  "Vérifiez votre boîte mail pour le code OTP que nous vous avons envoyé.",
                  style: TextStyle(
                    fontWeight: FontWeight.w300,
                    color: Colors.black,
                    fontSize: 15,
                  ),
                ),
              ),
              SizedBox(height: 28),
              Container(
                padding: EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    6,
                    (index) => _textFieldOTP(context, index),
                  ),
                ),
              ),
              SizedBox(height: 280),
              Padding(
                padding: const EdgeInsets.only(left: 15, right: 15, top: 95),
                child: Button(
                  color: Color(0xFF7152F3),
                  colortext: Color(0xFFFFFFFF),
                  title: "Continuer",
                  onPressed: _simulateOtpVerification,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textFieldOTP(BuildContext context, int index) {
    return Flexible(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        child: TextFormField(
          focusNode: _focusNodes[index],
          autofocus: index == 0,
          onChanged: (value) {
            if (value.length == 1 && index < _focusNodes.length - 1) {
              FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
            }
            if (value.isEmpty && index > 0) {
              FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
            }
            setState(() {
              _otpDigits[index] = value;
            });
          },
          showCursor: true,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            LengthLimitingTextInputFormatter(1),
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: InputDecoration(
            counter: Offstage(),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(width: 2, color: Colors.grey.shade400),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                width: 2,
                color: Color.fromARGB(255, 60, 39, 176),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
