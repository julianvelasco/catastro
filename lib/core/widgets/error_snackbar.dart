import 'package:flutter/material.dart';

class ErrorSnackbar extends StatelessWidget {
  final String message;
  const ErrorSnackbar({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red);
  }
}
