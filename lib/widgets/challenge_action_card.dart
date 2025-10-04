/// challenge_action_card.dart
///
/// A wrapper widget for displaying a challenge and its available actions (remove, complete).
/// Used in joined/active challenge lists to provide quick actions for the user.
import 'package:flutter/material.dart';
import 'package:mbap_assignment_part_2/models/challenge.dart';
import 'package:mbap_assignment_part_2/widgets/challenge_card.dart';

/// Widget for displaying a challenge with remove and complete actions.
class ChallengeActionCard extends StatelessWidget {
  final Challenge challenge;
  final Future<void> Function()? onRemove;
  final Future<void> Function()? onComplete;

  /// Creates a ChallengeActionCard for a given challenge.
  /// [onRemove] and [onComplete] are callbacks for the respective actions.
  const ChallengeActionCard({
    Key? key,
    required this.challenge,
    this.onRemove,
    this.onComplete,
  }) : super(key: key);

  /// Builds the UI for the action card, including the challenge card and action buttons.
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ChallengeCard(
          title: challenge.title,
          code: challenge.code,
          date: challenge.date,
          time: challenge.time,
          points: challenge.points,
          carbonSaved: challenge.carbonSaved,
          wasteSaved: challenge.wasteSaved,
          waterSaved: challenge.waterSaved,
          buttonText: 'Remove Challenge',
          onPressed: onRemove,
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: onComplete,
            child: const Text('Complete Challenge'),
          ),
        ),
      ],
    );
  }
}
