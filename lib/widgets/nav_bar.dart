/// nav_bar.dart
///
/// Custom bottom navigation bar widget for main app navigation between screens.
/// Used throughout the app for navigation between Home, Challenges, and Profile screens.

import 'package:flutter/material.dart';

/// Custom bottom navigation bar for the app.
///
/// Provides navigation between Home, Challenges, and Profile screens.
class CustomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  /// Creates a navigation bar with the given selected index and tap handler.
  const CustomNavBar({Key? key, this.selectedIndex = 0, required this.onTap})
    : super(key: key);

  /// Builds the navigation bar UI with three main navigation buttons.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.home,
              size: 32,
              color: selectedIndex == 0 ? Colors.green : Colors.black54,
            ),
            onPressed: () => onTap(0),
          ),
          IconButton(
            icon: Icon(
              Icons.favorite_border,
              size: 32,
              color: selectedIndex == 1 ? Colors.green : Colors.black54,
            ),
            onPressed: () => onTap(1),
          ),
          IconButton(
            icon: Icon(
              Icons.person_outline,
              size: 32,
              color: selectedIndex == 2 ? Colors.green : Colors.black54,
            ),
            onPressed: () => onTap(2),
          ),
        ],
      ),
    );
  }
}
