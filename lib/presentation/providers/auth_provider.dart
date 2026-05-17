import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  /// Stores the currently authenticated user's username.
  String? _username;
  final TextEditingController textController = TextEditingController();

  /// Returns the currently authenticated username, or null if not set.
  String? get username => _username;

  /// Returns the current text in the input controller.
  String get currentText => textController.text;

  /// Sets the username and notifies all listeners of the change.
  ///
  /// Parameters:
  ///   - [username]: The new username to set
  void setUsername(String username) {
    _username = username;
    notifyListeners();
  }

  /// Clears the text in the input controller and notifies listeners.
  void clearText() {
    textController.clear();
    notifyListeners();
  }

  /// Validates and submits the username for authentication.
  ///
  /// Validates that the input is not empty. If valid, sets the username
  /// and navigates to the WorldBossPage. If invalid, shows an error snackbar.
  ///
  /// Parameters:
  ///   - [context]: The build context used for navigation and showing snackbars
  void submit(BuildContext context) {
    final String text = textController.text.trim();
    if (text.isNotEmpty) {
      setUsername(text);
      Navigator.pushReplacementNamed(context, '/world');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a username')));
    }
  }

  /// Cleans up resources when the provider is disposed.
  ///
  /// Disposes the text controller to prevent memory leaks.
  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }
}
