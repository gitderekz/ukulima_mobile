// lib/core/utils/error_handler.dart
import 'package:flutter/material.dart';
import '../../repositories/error_log_repository.dart';

class ErrorHandler {
  static final ErrorLogRepository _repository = ErrorLogRepository();

  static void logError(
      dynamic error,
      StackTrace? stackTrace, {
        String screen = 'Unknown',
        String action = 'Unknown',
      }) {
    _repository.logError(
      error: error.toString(),
      stackTrace: stackTrace?.toString(),
      screen: screen,
      action: action,
    );
  }

  static void showErrorSnackBar(
      BuildContext context,
      String message, {
        String screen = 'Unknown',
        String action = 'Unknown',
      }) {
    logError(message, null, screen: screen, action: action);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }
}