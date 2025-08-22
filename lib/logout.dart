import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvapp/login_page.dart'; // Import your LoginPage

class Logout extends StatefulWidget {
  const Logout({super.key});

  @override
  State<Logout> createState() => _LogoutState();
}

class _LogoutState extends State<Logout> {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _performLogout(); // Correct way to trigger logout logic on screen load
  }

  Future<void> _performLogout() async {
    // Clear stored credentials
    await _storage.delete(key: 'jwtToken');
    await _storage.delete(key: 'userCode');
    await _storage.delete(key: 'userName');

    // Navigate to LoginPage
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}



