/// profile_screen.dart
///
/// Displays and allows editing of the user's profile information, including username, email, and password.
/// Integrates Firestore CRUD (read/update user info), input validation, feedback (SnackBar/AlertDialog),
/// and profile image upload with Firebase Storage. Also demonstrates app personalization and navigation.

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mbap_assignment_part_2/services/firebase_services.dart';
import 'package:mbap_assignment_part_2/models/change_username_modal.dart';
import 'package:mbap_assignment_part_2/models/change_password_modal.dart';
import 'package:mbap_assignment_part_2/widgets/nav_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

/// Screen for displaying and editing user profile information.
///
/// Allows the user to view and update their username, email, password, and profile image.
/// Uses Firestore for user data, Firebase Storage for images, and provides feedback via SnackBar.
class ProfileScreen extends StatefulWidget {
  static String routeName = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

/// State class for [ProfileScreen], manages profile data and UI.

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage;
  String? _profileImageUrl;
  final ImagePicker _picker = ImagePicker();

  /// Picks a profile image from the gallery and uploads it to Firebase Storage.
  /// Updates the user's Firestore document with the image URL.
  Future<void> _pickProfileImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
    );
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      await _uploadProfileImage(File(pickedFile.path));
    }
  }

  /// Uploads the selected profile image to Firebase Storage and updates Firestore.
  Future<void> _uploadProfileImage(File imageFile) async {
    final user = fbService.getCurrentUser();
    if (user == null) return;
    final storageRef = FirebaseStorage.instance.ref().child(
      'profile_pics/${user.uid}.jpg',
    );
    final uploadTask = storageRef.putFile(imageFile);
    final snapshot = await uploadTask.whenComplete(() {});
    final downloadUrl = await snapshot.ref.getDownloadURL();
    setState(() {
      _profileImageUrl = downloadUrl;
    });
    // Save URL to Firestore user doc
    await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
      'profileImageUrl': downloadUrl,
    });
  }

  int selectedIndex = 2;
  final fbService = GetIt.instance<FirebaseService>();

  String? username;
  String? email;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  /// Loads the user's profile data from Firestore and updates the state.
  /// Called on initState to populate the profile screen with current user info.
  void loadUserData() async {
    final user = fbService.getCurrentUser();
    if (user != null) {
      final doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();
      final data = doc.data();
      setState(() {
        username = data?['username'] ?? '';
        email = data?['email'] ?? '';
        _profileImageUrl = data?['profileImageUrl'];
      });
    }
  }

  /// Handles navigation bar taps to switch between main, challenges, and profile screens.
  void _onNavTap(int index) {
    setState(() {
      selectedIndex = index;
    });
    if (index == 0) {
      Navigator.pushNamed(context, '/main');
    } else if (index == 1) {
      Navigator.pushNamed(context, '/challenges');
    } else if (index == 2) {
      // Already on profile
    }
  }

  @override
  /// Builds the profile screen UI, including user details and edit options.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFCBFFB7),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 16.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    'EcoLiving',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickProfileImage,
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: Colors.white,
                      backgroundImage:
                          _profileImage != null
                              ? FileImage(_profileImage!)
                              : (_profileImageUrl != null
                                      ? NetworkImage(_profileImageUrl!)
                                      : null)
                                  as ImageProvider?,
                      child:
                          _profileImage == null && _profileImageUrl == null
                              ? Icon(
                                Icons.person,
                                size: 64,
                                color: Colors.green,
                              )
                              : null,
                    ),
                  ),
                  SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _pickProfileImage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Change Profile Picture'),
                  ),
                  SizedBox(height: 8),
                  Text(
                    username != null && username!.isNotEmpty
                        ? username!
                        : 'Username',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    email ?? 'Loading...',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 32),
                  // Settings list (no box)
                  ListTile(
                    leading: Icon(Icons.person_outline, color: Colors.green),
                    title: Text('Account & Privacy'),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.dark_mode_outlined,
                      color: Colors.green,
                    ),
                    title: Text('Dark Mode'),
                    trailing: Switch(value: false, onChanged: (val) {}),
                  ),
                  ListTile(
                    leading: Icon(Icons.email_outlined, color: Colors.green),
                    title: Text('Add Email'),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: Icon(Icons.edit, color: Colors.green),
                    title: Text('Change Username'),
                    onTap: () async {
                      final newUsername = await showDialog<String>(
                        context: context,
                        builder:
                            (context) =>
                                ChangeUsernameModal(currentUsername: username),
                      );
                      if (newUsername != null &&
                          newUsername.trim().isNotEmpty &&
                          newUsername != username) {
                        final user = fbService.getCurrentUser();
                        if (user != null) {
                          await fbService.updateUsername(
                            user.uid,
                            newUsername.trim(),
                          );
                          setState(() {
                            username = newUsername.trim();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Username updated!')),
                          );
                        }
                      }
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.alternate_email, color: Colors.green),
                    title: Text('Change Email'),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: Icon(Icons.lock_outline, color: Colors.green),
                    title: Text('Change Password'),
                    onTap: () async {
                      final result = await showDialog<Map<String, String>>(
                        context: context,
                        builder: (context) => const ChangePasswordModal(),
                      );
                      if (result != null &&
                          result['currentPassword'] != null &&
                          result['newPassword'] != null) {
                        final user = fbService.getCurrentUser();
                        if (user != null) {
                          try {
                            // Re-authenticate user
                            final cred = EmailAuthProvider.credential(
                              email: user.email!,
                              password: result['currentPassword']!,
                            );
                            await user.reauthenticateWithCredential(cred);
                            await user.updatePassword(result['newPassword']!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Password updated!'),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Failed to update password: \n${e.toString()}',
                                ),
                              ),
                            );
                          }
                        }
                      }
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.bar_chart, color: Colors.green),
                    title: Text('Weekly Summary'),
                    onTap: () {
                      Navigator.pushNamed(context, '/weekly-summary');
                    },
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () async {
                  // Real sign out logic
                  await fbService.logOut();
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/login', (route) => false);
                },
                child: const Text(
                  'Logout',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: CustomNavBar(
        selectedIndex: selectedIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
