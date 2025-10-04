/// summary_card.dart
///
/// A reusable widget that displays a summary of an activity or achievement, including title and date/time.
/// Used in summary and history screens to show user progress or completed challenges.

import 'package:flutter/material.dart';

/// A card widget that displays a summary of an activity or achievement.
///
/// Shows the title, date, and time of the activity in a styled container.
/// Card widget for displaying a summary of an activity or achievement.
///
/// Used to show the title, date, and time of a completed challenge or activity.
class SummaryCard extends StatelessWidget {
  final String title;
  final String date;
  final String time;

  /// Creates a summary card for a challenge or activity.
  const SummaryCard({
    required this.title,
    required this.date,
    required this.time,
    Key? key,
  }) : super(key: key);

  /// Builds the UI for the summary card, including the title and updated date/time.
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
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Text(
                'Updated at: ',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(date, style: TextStyle(fontSize: 12, color: Colors.grey)),
              SizedBox(width: 8),
              Text(time, style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}
