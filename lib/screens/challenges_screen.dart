/// challenges_screen.dart
/// Displays a list of eco-friendly challenges for users to participate in, with navigation and UI controls.

import 'package:flutter/material.dart';
import 'package:mbap_assignment_part_2/services/firebase_services.dart';
import 'package:mbap_assignment_part_2/widgets/challenge_card.dart';
import 'package:mbap_assignment_part_2/widgets/nav_bar.dart';
import 'package:mbap_assignment_part_2/models/challenge.dart';
import 'package:mbap_assignment_part_2/models/challenge_filter.dart';
import 'package:mbap_assignment_part_2/widgets/challenge_filter_dialog.dart';
import 'package:get_it/get_it.dart';

/// The main screen for displaying a list of eco-friendly challenges.
///
/// Provides navigation and displays challenge cards to the user.
/// Main screen for displaying, adding, editing, and deleting eco-friendly challenges.
/// Integrates Firestore CRUD, advanced filtering, input validation, and user feedback.
class ChallengesScreens extends StatefulWidget {
  static String routeName = '/challenges';

  /// Creates the mutable state for the ChallengesScreens widget.
  @override
  State<ChallengesScreens> createState() => _ChallengesScreensState();
}

/// State class for [ChallengesScreens], manages navigation and challenge list UI.

class _ChallengesScreensState extends State<ChallengesScreens> {
  ChallengeFilter? _currentFilter;

  /// Shows a dialog to let the user filter challenges using multiple criteria.
  /// Uses ChallengeFilterDialog and updates the filter state for Firestore queries.
  void _showFilterDialog() async {
    final result = await showDialog<ChallengeFilter>(
      context: context,
      builder:
          (context) => ChallengeFilterDialog(initialFilter: _currentFilter),
    );
    if (result != null) {
      setState(() {
        _currentFilter = result;
      });
    }
  }

  int selectedIndex = 1;
  final fbService = GetIt.instance<FirebaseService>();
  String searchText = '';
  final TextEditingController searchController = TextEditingController();

  /// Shows a dialog to edit an existing challenge.
  /// Demonstrates input validation (all fields required) and feedback (SnackBar on success).
  /// Calls Firestore update via fbService.updateChallenge.
  void _showEditChallengeDialog(Challenge challenge) {
    final formKey = GlobalKey<FormState>();
    String title = challenge.title;
    String code = challenge.code;
    String date = challenge.date;
    String time = challenge.time;
    int points = challenge.points;
    double carbonSaved = challenge.carbonSaved;
    double wasteSaved = challenge.wasteSaved;
    double waterSaved = challenge.waterSaved;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Edit Challenge'),
            content: StatefulBuilder(
              builder:
                  (context, setState) => Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Each field uses validator for input validation
                          TextFormField(
                            initialValue: title,
                            decoration: InputDecoration(labelText: 'Title'),
                            onSaved: (v) => title = v ?? '',
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            initialValue: code,
                            decoration: InputDecoration(labelText: 'Code'),
                            onSaved: (v) => code = v ?? '',
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          // Date and time pickers
                          GestureDetector(
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate:
                                    DateTime.tryParse(date) ?? DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                date =
                                    "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                                setState(() {});
                              }
                            },
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Date (tap to pick)',
                                  hintText: date.isEmpty ? 'Select date' : date,
                                ),
                                controller: TextEditingController(text: date),
                                validator:
                                    (v) => date.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(
                                  hour: int.tryParse(time.split(":")[0]) ?? 12,
                                  minute: int.tryParse(time.split(":")[1]) ?? 0,
                                ),
                              );
                              if (picked != null) {
                                time =
                                    '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                                setState(() {});
                              }
                            },
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Time (tap to pick)',
                                  hintText: time.isEmpty ? 'Select time' : time,
                                ),
                                controller: TextEditingController(text: time),
                                validator:
                                    (v) => time.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ),
                          TextFormField(
                            initialValue: points.toString(),
                            decoration: InputDecoration(labelText: 'Points'),
                            keyboardType: TextInputType.number,
                            onSaved:
                                (v) => points = int.tryParse(v ?? '0') ?? 0,
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            initialValue: carbonSaved.toString(),
                            decoration: InputDecoration(
                              labelText: 'Carbon Saved (kg)',
                            ),
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onSaved:
                                (v) =>
                                    carbonSaved =
                                        double.tryParse(v ?? '0') ?? 0,
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            initialValue: wasteSaved.toString(),
                            decoration: InputDecoration(
                              labelText: 'Waste Saved (kg)',
                            ),
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onSaved:
                                (v) =>
                                    wasteSaved = double.tryParse(v ?? '0') ?? 0,
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            initialValue: waterSaved.toString(),
                            decoration: InputDecoration(
                              labelText: 'Water Saved (L)',
                            ),
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onSaved:
                                (v) =>
                                    waterSaved = double.tryParse(v ?? '0') ?? 0,
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                  ),
            ),
            actions: [
              TextButton(
                child: Text('Cancel'),
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                child: Text('Save'),
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();
                    await fbService.updateChallenge(challenge.id, {
                      'title': title,
                      'code': code,
                      'date': date,
                      'time': time,
                      'points': points,
                      'carbonSaved': carbonSaved,
                      'wasteSaved': wasteSaved,
                      'waterSaved': waterSaved,
                    });
                    Navigator.pop(context);
                    // Feedback: show success SnackBar
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Challenge updated!')),
                    );
                  }
                },
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() {
      selectedIndex = index;
    });
    if (index == 0) {
      Navigator.pushNamed(context, '/main');
    } else if (index == 1) {
      // Already on challenges
    } else if (index == 2) {
      Navigator.pushNamed(context, '/profile');
    }
  }

  /// Shows a dialog to add a new challenge.
  /// Demonstrates input validation and feedback (SnackBar on success or error).
  /// Calls Firestore insert via fbService.addChallenge.
  void _showAddChallengeDialog() {
    final formKey = GlobalKey<FormState>();
    String title = '', code = '', date = '', time = '';
    double carbonSaved = 0, wasteSaved = 0, waterSaved = 0;
    int points = 0;
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Add Challenge'),
            content: StatefulBuilder(
              builder:
                  (context, setState) => Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // All fields use validator for input validation
                          TextFormField(
                            decoration: InputDecoration(labelText: 'Title'),
                            onSaved: (v) => title = v ?? '',
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            decoration: InputDecoration(labelText: 'Code'),
                            onSaved: (v) => code = v ?? '',
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          GestureDetector(
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                date =
                                    "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                                setState(() {});
                              }
                            },
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Date (tap to pick)',
                                  hintText: date.isEmpty ? 'Select date' : date,
                                ),
                                controller: TextEditingController(text: date),
                                validator:
                                    (v) => date.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay.now(),
                              );
                              if (picked != null) {
                                time =
                                    '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                                setState(() {});
                              }
                            },
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: 'Time (tap to pick)',
                                  hintText: time.isEmpty ? 'Select time' : time,
                                ),
                                controller: TextEditingController(text: time),
                                validator:
                                    (v) => time.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ),
                          TextFormField(
                            decoration: InputDecoration(labelText: 'Points'),
                            keyboardType: TextInputType.number,
                            onSaved:
                                (v) => points = int.tryParse(v ?? '0') ?? 0,
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Carbon Saved',
                            ),
                            onSaved:
                                (v) =>
                                    carbonSaved =
                                        double.tryParse(v ?? '0') ?? 0,
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Waste Saved',
                            ),
                            onSaved:
                                (v) =>
                                    wasteSaved = double.tryParse(v ?? '0') ?? 0,
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                          TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Water Saved',
                            ),
                            onSaved:
                                (v) =>
                                    waterSaved = double.tryParse(v ?? '0') ?? 0,
                            validator:
                                (v) =>
                                    v == null || v.isEmpty ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                  ),
            ),
            actions: [
              TextButton(
                child: Text('Cancel'),
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                child: Text('Add'),
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();
                    final user = fbService.getCurrentUser();
                    if (user != null) {
                      await fbService.addChallenge(
                        Challenge(
                          id: '',
                          title: title,
                          code: code,
                          date: date,
                          time: time,
                          points: points,
                          carbonSaved: carbonSaved,
                          wasteSaved: wasteSaved,
                          waterSaved: waterSaved,
                        ),
                        user.uid,
                      );
                      Navigator.pop(context);
                      // Feedback: show success SnackBar
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Challenge added!')),
                      );
                    } else {
                      // Feedback: show error SnackBar
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('User not logged in!')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFCBFFB7),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'EcoLiving',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    letterSpacing: 2,
                  ),
                ),
                Icon(Icons.notifications_none, size: 32),
              ],
            ),
          ),
          // Search bar and filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey),
                        SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText: 'Search any challenges ..',
                              border: InputBorder.none,
                            ),
                            onChanged: (value) {
                              setState(() {
                                searchText = value.trim();
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.filter_alt, color: Colors.blue),
                    onPressed: _showFilterDialog,
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.add, color: Colors.green),
                    onPressed: _showAddChallengeDialog,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          // Welcome text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Welcome, have fun, choose wisely and enjoy',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          SizedBox(height: 16),
          // Challenge cards
          // Main challenge list: uses Firestore stream with advanced filtering and feedback
          Expanded(
            child: StreamBuilder<List<Challenge>>(
              stream: fbService.getUserChallenges(
                fbService.getCurrentUser()?.uid ?? '',
                filter: _currentFilter,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error loading challenges'));
                }
                final challenges = snapshot.data ?? [];
                if (challenges.isEmpty) {
                  return Center(child: Text('No challenges found.'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  itemCount: challenges.length,
                  itemBuilder: (context, idx) {
                    final c = challenges[idx];
                    return GestureDetector(
                      // Tap: show challenge details in AlertDialog
                      onTap: () async {
                        final challenge = await fbService.getChallengeById(
                          c.id,
                        );
                        if (challenge != null) {
                          showDialog(
                            context: context,
                            builder:
                                (_) => AlertDialog(
                                  title: Text(challenge.title),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Code: ${challenge.code}'),
                                      Text('Date: ${challenge.date}'),
                                      Text('Time: ${challenge.time}'),
                                      Text('Points: ${challenge.points}'),
                                      Text(
                                        'Carbon Saved: ${challenge.carbonSaved}',
                                      ),
                                      Text(
                                        'Waste Saved: ${challenge.wasteSaved}',
                                      ),
                                      Text(
                                        'Water Saved: ${challenge.waterSaved}',
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text('Close'),
                                    ),
                                  ],
                                ),
                          );
                        } else {
                          // Feedback: show error SnackBar
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Challenge not found!')),
                          );
                        }
                      },
                      child: ChallengeCard(
                        title: c.title,
                        code: c.code,
                        date: c.date,
                        time: c.time,
                        points: c.points,
                        carbonSaved: c.carbonSaved,
                        wasteSaved: c.wasteSaved,
                        waterSaved: c.waterSaved,
                        buttonText: 'Join Challenge',
                        // Join: Firestore insert, feedback via SnackBar
                        onPressed: () async {
                          final user = fbService.getCurrentUser();
                          if (user != null) {
                            await fbService.joinChallenge(user.uid, c);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Challenge joined!')),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('User not logged in!')),
                            );
                          }
                        },
                        // Edit: opens edit dialog
                        onEdit: () {
                          _showEditChallengeDialog(c);
                        },
                        // Delete: Firestore delete, feedback via SnackBar
                        onDelete: () async {
                          await fbService.removeChallenge(c);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Challenge deleted!')),
                          );
                          setState(() {});
                        },
                        showEdit: true,
                        showDelete: true,
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => SizedBox(height: 16),
                );
              },
            ),
          ),
          // Bottom Navigation
          CustomNavBar(selectedIndex: selectedIndex, onTap: _onNavTap),
        ],
      ),
    );
  }
}
