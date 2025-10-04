import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:mbap_assignment_part_2/firebase_options.dart';
import 'package:mbap_assignment_part_2/screens/challenges_screen.dart';
import 'package:mbap_assignment_part_2/screens/otp_screen.dart';
import 'package:mbap_assignment_part_2/screens/forgot_password_screen.dart';
import 'package:mbap_assignment_part_2/screens/login_screen.dart';
import 'package:mbap_assignment_part_2/screens/profile_screen.dart';
import 'package:mbap_assignment_part_2/screens/signup_screen.dart';
import 'package:mbap_assignment_part_2/screens/weekly_summary_screen.dart';
import 'package:mbap_assignment_part_2/services/firebase_services.dart';
import 'package:mbap_assignment_part_2/widgets/nav_bar.dart';
import 'package:mbap_assignment_part_2/widgets/challenge_action_card.dart';
import 'package:mbap_assignment_part_2/widgets/summary_card.dart';
import 'package:mbap_assignment_part_2/models/challenge.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  GetIt.instance.registerLazySingleton(() => FirebaseService());
  runApp(MyApp());
}

/// Root widget for EcoLiving app.
/// Sets up Material theme, initial route, and named routes for navigation.
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: LoginScreen(),
      routes: {
        SignupScreen.routeName: (_) => SignupScreen(),
        LoginScreen.routeName: (_) => LoginScreen(),
        ForgotPasswordScreen.routeName: (_) => ForgotPasswordScreen(),
        MainScreen.routeName: (_) => MainScreen(),
        OtpScreen.routeName: (_) => OtpScreen(),
        ChallengesScreens.routeName: (_) => ChallengesScreens(),
        ProfileScreen.routeName: (_) => ProfileScreen(),
        WeeklySummaryScreen.routeName: (_) => WeeklySummaryScreen(),
      },
    );
  }
}

/// MainScreen is the main dashboard after login, showing summary cards and joined challenges.
class MainScreen extends StatefulWidget {
  static String routeName = '/main';

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  // Summary totals
  double totalCarbon = 12.0;
  double totalWater = 5.0;
  double totalWaste = 23.0;
  int totalPoints = 0;

  void _onNavTap(int index) {
    setState(() {
      selectedIndex = index;
    });
    if (index == 1) {
      Navigator.pushNamed(context, '/challenges');
    } else if (index == 2) {
      Navigator.pushNamed(context, '/profile');
    }
  }

  String _formatValue(double value) {
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFCBFFB7),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SummaryCard(
                    title: 'Carbon Saved: ${_formatValue(totalCarbon)} Kg',
                    date: '10/08/2025',
                    time: '16:30',
                  ),
                  SummaryCard(
                    title: 'Water Saved: ${_formatValue(totalWater)} L',
                    date: '10/08/2025',
                    time: '16:30',
                  ),
                  SummaryCard(
                    title: 'Waste Saved: ${_formatValue(totalWaste)} Kg',
                    date: '10/08/2025',
                    time: '16:30',
                  ),
                ],
              ),
            ),
            // Current Challenges
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Current Challenge:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<List<Challenge>>(
                stream: GetIt.instance<FirebaseService>().getJoinedChallenges(
                  GetIt.instance<FirebaseService>().getCurrentUser()?.uid ?? '',
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Error loading joined challenges'),
                    );
                  }
                  final joinedChallenges = snapshot.data ?? [];
                  if (joinedChallenges.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text('No joined challenges yet.'),
                    );
                  }
                  return ListView(
                    children:
                        joinedChallenges
                            .map(
                              (challenge) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 0.0,
                                  vertical: 4.0,
                                ),
                                child: ChallengeActionCard(
                                  challenge: challenge,
                                  onRemove: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder:
                                          (context) => AlertDialog(
                                            title: Text('Remove Challenge'),
                                            content: Text(
                                              'Are you sure you want to remove this challenge?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      false,
                                                    ),
                                                child: Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      true,
                                                    ),
                                                child: Text('Remove'),
                                              ),
                                            ],
                                          ),
                                    );
                                    if (confirm == true) {
                                      await GetIt.instance<FirebaseService>()
                                          .unjoinChallenge(
                                            GetIt.instance<FirebaseService>()
                                                    .getCurrentUser()
                                                    ?.uid ??
                                                '',
                                            challenge.id,
                                          );
                                    }
                                  },
                                  onComplete: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder:
                                          (context) => AlertDialog(
                                            title: Text('Complete Challenge'),
                                            content: Text(
                                              'Mark this challenge as complete and add its savings to your totals?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      false,
                                                    ),
                                                child: Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      true,
                                                    ),
                                                child: Text('Complete'),
                                              ),
                                            ],
                                          ),
                                    );
                                    if (confirm == true) {
                                      setState(() {
                                        totalCarbon += challenge.carbonSaved;
                                        totalWater += challenge.waterSaved;
                                        totalWaste += challenge.wasteSaved;
                                        totalPoints += challenge.points;
                                      });
                                      await GetIt.instance<FirebaseService>()
                                          .unjoinChallenge(
                                            GetIt.instance<FirebaseService>()
                                                    .getCurrentUser()
                                                    ?.uid ??
                                                '',
                                            challenge.id,
                                          );
                                    }
                                  },
                                ),
                              ),
                            )
                            .toList(),
                  );
                },
              ),
            ),
            // Bottom Navigation
            CustomNavBar(selectedIndex: selectedIndex, onTap: _onNavTap),
          ],
        ),
      ),
    );
  }
}
