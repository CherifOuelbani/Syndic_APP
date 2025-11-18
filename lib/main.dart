import 'package:flutter/material.dart';
import 'package:flutter_application_1/Pages/HomepageSyndic.dart';
import 'package:flutter_application_1/Pages/Login.dart';
import 'package:flutter_application_1/Pages/ResidentHomePage.dart';
import 'package:flutter_application_1/Pages/PrestataireMissionsPage.dart';
import 'package:flutter_application_1/Pages/SignUp_Step1.dart';
import 'components/api_service.dart';
import 'package:flutter_stripe/flutter_stripe.dart' as stripe;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Stripe publishable key. Replace with your live/test key.
  stripe.Stripe.publishableKey = const String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue:
        'pk_test_51SEqtYRltbn5FVx0gRczp5Vg7pSPU6nTTWBXMHMriyJwYAzxEAFosSvOffidL2FSNeyPwEJTcEDdEEPcx6BCR4mo00uqyMkT9s',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const _RoleGate(),
    );
  }
}

class _RoleGate extends StatefulWidget {
  const _RoleGate();
  @override
  State<_RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<_RoleGate> {
  Widget? _home;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final savedRole = await ApiService.getSavedRole();
    setState(() {
      switch (savedRole) {
        case 'resident':
          _home = const ResidentHomePage();
          break;
        case 'prestataire':
          _home = const PrestataireMissionsPage();
          break;
        case 'syndic':
          _home = const HomePageSyndic();
          break;
        default:
          _home = const Sign_up_1();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_home == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _home!;
  }
}
