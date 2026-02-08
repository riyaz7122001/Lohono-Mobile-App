import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'screens/listing_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const LohonoStaysApp());
}

class LohonoStaysApp extends StatelessWidget {
  const LohonoStaysApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lohono Stays',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      routes: {
        '/login': (context) => const LoginScreen(),
        '/listing': (context) => const ListingScreen(),
      },
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isChecking = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await AuthService.isLoggedIn();
    setState(() {
      _isLoggedIn = loggedIn;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.villa_rounded, size: 36, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text('Lohono Stays', style: AppTheme.displayLarge),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 2),
            ],
          ),
        ),
      );
    }

    return _isLoggedIn ? const ListingScreen() : const LoginScreen();
  }
}