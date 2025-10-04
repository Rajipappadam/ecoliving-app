/// challenge_card.dart
///
/// A reusable widget that displays challenge details, such as title, points, and action buttons.
/// Used throughout the app for displaying, editing, joining, and deleting challenges.

import 'package:flutter/material.dart';

/// Card widget for displaying a challenge and its actions.
///
/// Used to show challenge details and provide join, edit, and delete actions.
class ChallengeCard extends StatelessWidget {
  final String title;
  final String code;
  final String date;
  final String time;
  final int points;
  final double carbonSaved;
  final double wasteSaved;
  final double waterSaved;
  final String buttonText;
  final VoidCallback? onPressed;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showEdit;
  final bool showDelete;

  /// Creates a challenge card for displaying and acting on a challenge.
  const ChallengeCard({
    required this.title,
    required this.code,
    required this.date,
    required this.time,
    required this.points,
    required this.carbonSaved,
    required this.wasteSaved,
    required this.waterSaved,
    this.buttonText = 'Join Challenge',
    this.onPressed,
    this.onEdit,
    this.onDelete,
    this.showEdit = false,
    this.showDelete = false,
  });

  /// Builds the UI for the challenge card, including details and action buttons.
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Text(code, style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '$date    $time',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text('Points: $points'),
          Text('Carbon saved: ${carbonSaved.toStringAsFixed(2)} kg'),
          Text('Waste saved: ${wasteSaved.toStringAsFixed(2)} kg'),
          Text('Water saved: ${waterSaved.toStringAsFixed(2)} L'),
          SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF0B7A46),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: onPressed ?? () {},
              child: Text(buttonText),
            ),
          ),
          if (showEdit || showDelete)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (showEdit)
                  Expanded(
                    child: TextButton.icon(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      label: Text('Edit', style: TextStyle(color: Colors.blue)),
                      onPressed: onEdit,
                    ),
                  ),
                if (showEdit && showDelete) SizedBox(width: 8),
                if (showDelete)
                  Expanded(
                    child: TextButton.icon(
                      icon: Icon(Icons.delete, color: Colors.red),
                      label: Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                      onPressed: onDelete,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
