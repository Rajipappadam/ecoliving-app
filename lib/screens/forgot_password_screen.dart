/// forgot_password_screen.dart
///
/// Provides a UI for users to reset their password by entering their email address and handling validation.
/// Demonstrates input validation and feedback via SnackBar for password reset requests.

import 'package:flutter/material.dart';
import 'package:mbap_assignment_part_2/screens/login_screen.dart';
import 'package:mbap_assignment_part_2/services/firebase_services.dart';

/// Screen for users to request a password reset by entering their email address.
/// Screen for password reset requests.
///
/// Provides a form for users to enter their email and request a password reset.
class ForgotPasswordScreen extends StatefulWidget {
  static String routeName = '/reset';
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  String? email;
  final form = GlobalKey<FormState>();

  /// Validates the form and shows a snackbar if the reset email is sent.
  /// Provides feedback to the user after submitting the reset request.
  Future<void> reset(context) async {
    bool isValid = form.currentState!.validate();
    if (isValid) {
      form.currentState!.save();
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      try {
        await FirebaseService().forgotPassword(email);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please check your email to reset your password!'),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send reset email: \\${e.toString()}'),
          ),
        );
      }
    }
  }

  @override
  /// Builds the forgot password UI, including form and instructions.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA8F28A),
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Forgot Password'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              LoginScreen.routeName,
              (route) => false,
            );
          },
        ),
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
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Form(
                  key: form,
                  child: Column(
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(label: Text('Email')),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return "Please provide an email address.";
                          else if (!value.contains('@'))
                            return "Please provide a valid email address.";
                          else
                            return null;
                        },
                        onSaved: (value) {
                          email = value;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            reset(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 18),
                          ),
                          child: const Text('Reset Password'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
