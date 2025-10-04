/// weekly_summary_screen.dart
/// Shows a summary of the user's weekly eco activities, including charts and profile information.

import 'package:flutter/material.dart';

class WeeklySummaryScreen extends StatelessWidget {
  static String routeName = '/weekly-summary';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: Row(
          children: [
            // Left side: Profile & charts
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile info
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.green,
                          ),
                        ),
                        SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Name',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            Text(
                              'EcoLiving User',
                              style: TextStyle(
                                color: Colors.grey[700],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                      ],
                    ),
                    SizedBox(height: 32),
                    // Glucose (Carbon Saved) chart
                    Text(
                      'Carbon Saved',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          '12 Kg',
                          style: TextStyle(
                            fontSize: 28,
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    // Weight (Water Saved) chart
                    Text(
                      'Water Saved',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          '5 litres',
                          style: TextStyle(
                            fontSize: 28,
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    // Blood Pressure (Waste Saved) chart
                    Text(
                      'Waste Saved',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          '23 Kg',
                          style: TextStyle(
                            fontSize: 28,
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Right side: Details
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 32.0,
                  horizontal: 24.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tabs
                    Row(
                      children: [
                        Text(
                          'OVERVIEW',
                          style: TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32),
                    // Diagnosis
                    Text(
                      'SUMMARY',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'This week you saved 12 Kg of carbon, 5 litres of water, and 23 Kg of waste. Keep up the great work and try to beat your record next week!',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    SizedBox(height: 24),
                    // Symptoms
                    Text(
                      'HIGHLIGHTS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• Most carbon saved in a single day: 3 Kg\n• Most water saved in a single day: 2 litres\n• Most waste saved in a single day: 7 Kg',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    SizedBox(height: 24),
                    // Appointments (Challenges completed)
                    Text(
                      'CHALLENGES COMPLETED',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    DataTable(
                      columns: [
                        DataColumn(label: Text('Challenge')),
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Points')),
                        DataColumn(label: Text('Status')),
                      ],
                      rows: [
                        DataRow(
                          cells: [
                            DataCell(Text('Bring your own bag')),
                            DataCell(Text('27/10/2023')),
                            DataCell(Text('4')),
                            DataCell(
                              Icon(Icons.check_circle, color: Colors.green),
                            ),
                          ],
                        ),
                        DataRow(
                          cells: [
                            DataCell(Text('Bring your own bottle')),
                            DataCell(Text('27/10/2023')),
                            DataCell(Text('10')),
                            DataCell(
                              Icon(Icons.check_circle, color: Colors.green),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    // Attachments (documents)
                    Text(
                      'ATTACHMENTS',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.insert_drive_file, color: Colors.deepPurple),
                        SizedBox(width: 8),
                        Text(
                          'EcoLiving_Report.pdf',
                          style: TextStyle(color: Colors.deepPurple),
                        ),
                        SizedBox(width: 32),
                        Icon(Icons.insert_drive_file, color: Colors.deepPurple),
                        SizedBox(width: 8),
                        Text(
                          'Weekly_Stats.xlsx',
                          style: TextStyle(color: Colors.deepPurple),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
