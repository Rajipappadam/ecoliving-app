/// challenge_filter_dialog.dart
///
/// Dialog widget for advanced challenge filtering and sorting.
/// Used in the challenge list screen to build Firestore queries with multiple criteria.
import 'package:flutter/material.dart';
import 'package:mbap_assignment_part_2/models/challenge_filter.dart';

/// ChallengeFilterDialog is a reusable dialog widget that allows users to
/// specify advanced filtering and sorting options for challenges. It is
/// typically used in the challenge list screen, where users can open this
/// dialog to set criteria such as title, code, points, carbon/waste/water
/// saved, and sorting preferences. When the user taps "Apply", the dialog
/// returns a ChallengeFilter object with the selected options, which can
/// then be used to build Firestore queries or filter5
/// Dialog for selecting advanced filter and sort options for challenges.
class ChallengeFilterDialog extends StatefulWidget {
  final ChallengeFilter? initialFilter;

  /// Creates a filter dialog with optional initial filter values.
  const ChallengeFilterDialog({Key? key, this.initialFilter}) : super(key: key);

  @override
  _ChallengeFilterDialogState createState() => _ChallengeFilterDialogState();
}

class _ChallengeFilterDialogState extends State<ChallengeFilterDialog> {
  late TextEditingController _titleController;
  late TextEditingController _codeController;
  late TextEditingController _minPointsController;
  late TextEditingController _maxPointsController;
  late TextEditingController _minCarbonController;
  late TextEditingController _maxCarbonController;
  late TextEditingController _minWasteController;
  late TextEditingController _maxWasteController;
  late TextEditingController _minWaterController;
  late TextEditingController _maxWaterController;
  String? _sortBy;
  bool _sortDescending = false;

  /// Initializes controllers with initial filter values if provided.
  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.initialFilter?.title ?? '',
    );
    _codeController = TextEditingController(
      text: widget.initialFilter?.code ?? '',
    );
    _minPointsController = TextEditingController(
      text: widget.initialFilter?.minPoints?.toString() ?? '',
    );
    _maxPointsController = TextEditingController(
      text: widget.initialFilter?.maxPoints?.toString() ?? '',
    );
    _minCarbonController = TextEditingController(
      text: widget.initialFilter?.minCarbonSaved?.toString() ?? '',
    );
    _maxCarbonController = TextEditingController(
      text: widget.initialFilter?.maxCarbonSaved?.toString() ?? '',
    );
    _minWasteController = TextEditingController(
      text: widget.initialFilter?.minWasteSaved?.toString() ?? '',
    );
    _maxWasteController = TextEditingController(
      text: widget.initialFilter?.maxWasteSaved?.toString() ?? '',
    );
    _minWaterController = TextEditingController(
      text: widget.initialFilter?.minWaterSaved?.toString() ?? '',
    );
    _maxWaterController = TextEditingController(
      text: widget.initialFilter?.maxWaterSaved?.toString() ?? '',
    );
    _sortBy = widget.initialFilter?.sortBy;
    _sortDescending = widget.initialFilter?.sortDescending ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _codeController.dispose();
    _minPointsController.dispose();
    _maxPointsController.dispose();
    _minCarbonController.dispose();
    _maxCarbonController.dispose();
    _minWasteController.dispose();
    _maxWasteController.dispose();
    _minWaterController.dispose();
    _maxWaterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Filter & Sort'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Title contains',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _codeController,
              decoration: InputDecoration(
                labelText: 'Code (exact match)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minPointsController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Min Points',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _maxPointsController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Max Points',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minCarbonController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Min Carbon Saved',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _maxCarbonController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Max Carbon Saved',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minWasteController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Min Waste Saved',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _maxWasteController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Max Waste Saved',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _minWaterController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Min Water Saved',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _maxWaterController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Max Water Saved',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _sortBy,
              decoration: InputDecoration(
                labelText: 'Sort by',
                border: OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: null, child: Text('None')),
                DropdownMenuItem(value: 'title', child: Text('Title')),
                DropdownMenuItem(value: 'points', child: Text('Points')),
                DropdownMenuItem(value: 'date', child: Text('Date')),
                DropdownMenuItem(
                  value: 'carbonSaved',
                  child: Text('Carbon Saved'),
                ),
                DropdownMenuItem(
                  value: 'wasteSaved',
                  child: Text('Waste Saved'),
                ),
                DropdownMenuItem(
                  value: 'waterSaved',
                  child: Text('Water Saved'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _sortBy = value;
                });
              },
            ),
            Row(
              children: [
                Checkbox(
                  value: _sortDescending,
                  onChanged: (value) {
                    setState(() {
                      _sortDescending = value ?? false;
                    });
                  },
                ),
                Text('Sort descending'),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(
              context,
              ChallengeFilter(
                title:
                    _titleController.text.isNotEmpty
                        ? _titleController.text
                        : null,
                code:
                    _codeController.text.isNotEmpty
                        ? _codeController.text
                        : null,
                minPoints:
                    _minPointsController.text.isNotEmpty
                        ? int.tryParse(_minPointsController.text)
                        : null,
                maxPoints:
                    _maxPointsController.text.isNotEmpty
                        ? int.tryParse(_maxPointsController.text)
                        : null,
                minCarbonSaved:
                    _minCarbonController.text.isNotEmpty
                        ? double.tryParse(_minCarbonController.text)
                        : null,
                maxCarbonSaved:
                    _maxCarbonController.text.isNotEmpty
                        ? double.tryParse(_maxCarbonController.text)
                        : null,
                minWasteSaved:
                    _minWasteController.text.isNotEmpty
                        ? double.tryParse(_minWasteController.text)
                        : null,
                maxWasteSaved:
                    _maxWasteController.text.isNotEmpty
                        ? double.tryParse(_maxWasteController.text)
                        : null,
                minWaterSaved:
                    _minWaterController.text.isNotEmpty
                        ? double.tryParse(_minWaterController.text)
                        : null,
                maxWaterSaved:
                    _maxWaterController.text.isNotEmpty
                        ? double.tryParse(_maxWaterController.text)
                        : null,
                sortBy: _sortBy,
                sortDescending: _sortDescending,
              ),
            );
          },
          child: Text('Apply'),
        ),
      ],
    );
  }
}
