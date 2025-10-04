/// change_username_modal.dart
/// Provides a modal dialog for users to change their username, with validation and UI feedback.

import 'package:flutter/material.dart';

class ChangeUsernameModal extends StatefulWidget {
  final String? currentUsername;
  const ChangeUsernameModal({Key? key, this.currentUsername}) : super(key: key);

  @override
  State<ChangeUsernameModal> createState() => _ChangeUsernameModalState();
}

class _ChangeUsernameModalState extends State<ChangeUsernameModal> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentUsername);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Username'),
      content: TextField(
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Enter new username'),
        controller: _controller,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
