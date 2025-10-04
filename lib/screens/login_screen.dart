/// login_screen.dart
///
/// Handles user login, including form validation, Firebase authentication, and navigation to other screens.
/// Demonstrates input validation, feedback via SnackBar, and error handling for login.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:mbap_assignment_part_2/main.dart';
import 'package:mbap_assignment_part_2/services/firebase_services.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

/// Screen for user login, handles authentication and navigation.
/// Screen for user login.
///
/// Provides a login form with validation, feedback, and navigation to other screens.
class LoginScreen extends StatelessWidget {
  static String routeName = '/login';
  FirebaseService fbService = GetIt.instance<FirebaseService>();

  String? email;
  String? password;
  var form = GlobalKey<FormState>();

  /// Attempts to log the user in with the provided credentials and navigates on success.
  /// Provides feedback via SnackBar and handles errors from Firebase Auth.
  void login(context) async {
    bool isValid = form.currentState!.validate();
    if (isValid) {
      form.currentState!.save();

      try {
        await fbService.login(email, password);
        FocusScope.of(context).unfocus();
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User logged in successfully!')),
        );
        Navigator.of(context).pushReplacementNamed(MainScreen.routeName);
      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.code)));
      }
    }
  }

  @override
  /// Builds the login form UI, including fields for email and password.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA8F28A),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        title: const Text('Login'),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.eco, color: Colors.black, size: 48),
                  const SizedBox(width: 8),
                  const Text(
                    'EcoLiving',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Montserrat',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: const [
                    Text(
                      'Welcome to our app',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                    Text(
                      'Unforgettable experience\nawaits you',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Montserrat',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Form(
                  key: form,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(label: Text('Email')),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please provide an email address.";
                          } else if (!value.contains('@')) {
                            return "Please provide a valid email address.";
                          } else {
                            return null;
                          }
                        },
                        onSaved: (value) {
                          email = value;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: const InputDecoration(
                          label: Text('Password'),
                        ),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Please provide a password.';
                          else if (value.length < 6)
                            return 'Password must be at least 6 characters.';
                          else
                            return null;
                        },
                        onSaved: (value) {
                          password = value;
                        },
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          login(context);
                        },
                        child: const Text('Login'),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: Image.asset('images/Google.png', height: 24),
                        label: const Text('Log in with Google'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black,
                          minimumSize: Size(220, 48),
                          textStyle: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          elevation: 2,
                          side: BorderSide(color: Colors.black12),
                        ),
                        onPressed: () async {
                          var result = await fbService.signInWithGoogle();
                          if (result != null) {
                            Navigator.of(
                              context,
                            ).pushReplacementNamed(MainScreen.routeName);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Google Sign-In failed.'),
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(
                                context,
                              ).pushNamed(SignupScreen.routeName);
                            },
                            child: const Text(
                              'Don\'t have an account? Sign up',
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(
                                context,
                              ).pushNamed(ForgotPasswordScreen.routeName);
                            },
                            child: const Text('Forgot Password?'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
