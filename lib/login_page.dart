import 'package:flutter/material.dart';
import 'package:tvapp/home_page.dart'; // Import HomePage for navigation
import 'package:http/http.dart' as http; // Import the http package
import 'dart:convert'; // For JSON encoding/decoding
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; // For secure token storage

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userIdController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FlutterSecureStorage _storage = FlutterSecureStorage();
 // Initialize secure storage

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Function to handle login logic with API call

  void _handleLogin() async {
    final String userId = _userIdController.text.trim();
    final String password = _passwordController.text.trim();

    if (userId.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both User ID and Password.'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(width: 20),
            Text('Logging in...'),
          ],
        ),
        duration: Duration(seconds: 3),
        backgroundColor: Colors.blueAccent,
      ),
    );

    try {
      final Uri loginApiUrl = Uri.parse('https://bvnwis.tv9.com/api/login');

      Map<String,dynamic> body={
        "userId":userId,
        "userPassword":password
      };

      final http.Response loginResponse = await http.post(
        loginApiUrl,
        headers: {
          "Content-Type": "application/json"
        },
        body: jsonEncode(body),
      );

      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      if (loginResponse.statusCode == 200) {
        final responseData = jsonDecode(loginResponse.body);

        if (responseData['value'] == true) {
          final String userId    = responseData['userId'];
          final String userCode  = responseData['userCode'];
          final String userName  = responseData['userName'];
          final String? jwtToken = responseData['token'];

          // Token null or empty check
          if (jwtToken == null || jwtToken.isEmpty) {
            _showError("Token is empty or missing");
            return;
          }

          // Save to secure storage
          await _storage.write(key: 'userId',   value: userId);
          await _storage.write(key: 'userCode', value: userCode);
          await _storage.write(key: 'userName', value: userName);
          await _storage.write(key: 'token',    value: jwtToken);

          // Show success toast/snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(responseData['message'] ?? 'Login Successful'),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate to home page — token is non-null here
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomePage(jwtToken: jwtToken, userCode: userCode, userName: userName, userRole: '',),
            ),
          );

        } else {
          _showError(responseData['message'] ?? 'Login failed');
        }
      } else {
        _showError('Login failed: Server error');
      }

    } catch (e) {
      _showError('Login error bete: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'lib/images/background.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Container(
            color: Colors.black.withOpacity(0.3),
          ),
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: screenHeight * 0.05),
                  Text(
                    'News Workflow\nInformation System',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenWidth * 0.07,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.05),
                  Card(
                    margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    elevation: 10,
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.06),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'lib/images/TV9NETWORK.png',
                            height: screenHeight * 0.1,
                          ),
                          SizedBox(height: screenHeight * 0.03),
                          Text(
                            'Sign in to start your session',
                            style: TextStyle(
                              fontSize: screenWidth * 0.04,
                              color: Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.03),
                          TextField(
                            controller: _userIdController,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.person),
                              labelText: 'User ID',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: screenHeight * 0.02,
                                  horizontal: screenWidth * 0.03),
                            ),
                            style: TextStyle(fontSize: screenWidth * 0.04),
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.lock),
                              labelText: 'Password',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: screenHeight * 0.02,
                                  horizontal: screenWidth * 0.03),
                            ),
                            style: TextStyle(fontSize: screenWidth * 0.04),
                          ),
                          SizedBox(height: screenHeight * 0.04),
                          SizedBox(
                            width: double.infinity,
                            height: screenHeight * 0.06,
                            child: ElevatedButton(
                              onPressed: _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                              ),
                              child: Text(
                                'Sign In',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: screenWidth * 0.045,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          TextButton(
                            onPressed: () {
                              print('Forgot Password pressed');
                            },
                            child: Text(
                              'Forgot Password',
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: screenWidth * 0.038,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.05),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
