// splash_screen.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2)); // Delay untuk splash

    final isLoggedIn = await AuthService.isLoggedIn();
    final token = await AuthService.getToken();
    final isExpired = await AuthService.isTokenExpired();

    if (isLoggedIn && token != null && !isExpired) {
      // Auto login ke HomePage
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/main');
    } else {
      // Clear data jika token expired
      if (isExpired) {
        await AuthService.logout();
      }
      // Redirect ke LoginPage
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo App
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 50,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Aplikasi SOTH KKN",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}
