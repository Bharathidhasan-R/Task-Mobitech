import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../config/app_utils.dart';

class ErrorHandlerService {
  static ErrorHandlerService? _instance;
  static ErrorHandlerService get instance => _instance ??= ErrorHandlerService._();

  ErrorHandlerService._();

  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Set up Flutter error handling
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        _reportError(details.exception, details.stack, details.context?.toString());
      };

      // Set up async error handling
      PlatformDispatcher.instance.onError = (error, stack) {
        _reportError(error, stack, 'Async Error');
        return true;
      };
      _isInitialized = true;
      debugPrint('Error handler service initialized');
    } catch (e) {
      debugPrint('Error initializing error handler service: $e');
    }
  }

  static void _reportError(dynamic error, StackTrace? stackTrace, String? context) {
    try {
      final errorInfo = _extractErrorInfo(error, stackTrace, context);

      // Log to console in debug mode
      if (kDebugMode) {
        debugPrint('=== ERROR REPORT ===');
        debugPrint('Error: ${errorInfo['error']}');
        debugPrint('Type: ${errorInfo['type']}');
        debugPrint('Context: ${errorInfo['context']}');
        debugPrint('Stack: ${errorInfo['stackTrace']}');
        debugPrint('==================');
      }
    } catch (e) {
      debugPrint('Error in error reporting: $e');
    }
  }

  static Map<String, dynamic> _extractErrorInfo(
      dynamic error,
      StackTrace? stackTrace,
      String? context,
      ) {
    return {
      'error': error.toString(),
      'type': error.runtimeType.toString(),
      'context': context ?? 'Unknown',
      'stackTrace': stackTrace?.toString() ?? 'No stack trace available',
      'timestamp': DateTime.now().toIso8601String(),
      'platform': Platform.operatingSystem,
      'isNetworkError': AppUtils.isNetworkError(error),
    };
  }



  // Report custom errors
  static void reportError(
      dynamic error, {
        StackTrace? stackTrace,
        String? context,
        Map<String, dynamic>? additionalData,
      }) {
    try {
      _reportError(error, stackTrace, context);
    } catch (e) {
      debugPrint('Error in reportError: $e');
    }
  }

  // Report network errors specifically
  static void reportNetworkError(
      dynamic error, {
        String? url,
        int? statusCode,
        String? method,
      }) {
    final context = 'Network Error - ${method ?? 'Unknown'} ${url ?? 'Unknown URL'}';
    final additionalData = {
      'url': url,
      'statusCode': statusCode,
      'method': method,
      'isNetworkError': true,
    };

    reportError(error, context: context, additionalData: additionalData);
  }

  // Report authentication errors
  static void reportAuthError(dynamic error, {String? userId}) {
    final additionalData = {
      'userId': userId ?? 'Unknown',
      'errorType': 'Authentication',
    };

    reportError(error, context: 'Authentication Error', additionalData: additionalData);
  }

  // Report UI errors
  static void reportUIError(dynamic error, {String? widgetName, String? action}) {
    final context = 'UI Error - ${widgetName ?? 'Unknown Widget'} - ${action ?? 'Unknown Action'}';
    final additionalData = {
      'widgetName': widgetName,
      'action': action,
      'errorType': 'UI',
    };

    reportError(error, context: context, additionalData: additionalData);
  }


  // Handle specific error types and show appropriate UI feedback
  static void handleErrorWithUI(
      BuildContext context,
      dynamic error, {
        String? customMessage,
        VoidCallback? onRetry,
      }) {
    try {
      String message = customMessage ?? _getErrorMessage(error);

      // Report the error
      reportError(error, context: 'UI Error Handler');

      // Show appropriate UI feedback
      if (AppUtils.isNetworkError(error)) {
        _showNetworkErrorDialog(context, message, onRetry);
      } else {
        AppUtils.showErrorSnackBar(context, message);
      }
    } catch (e) {
      debugPrint('Error in handleErrorWithUI: $e');
      AppUtils.showErrorSnackBar(context, 'An unexpected error occurred');
    }
  }

  static String _getErrorMessage(dynamic error) {
    if (AppUtils.isNetworkError(error)) {
      return 'Network connection error. Please check your internet connection.';
    }

    if (error is FormatException) {
      return 'Invalid data format received.';
    }

    if (error is TimeoutException) {
      return 'Request timed out. Please try again.';
    }

    if (error is HttpException) {
      return 'Server error occurred. Please try again later.';
    }

    // Generic error message
    return 'An error occurred. Please try again.';
  }

  static void _showNetworkErrorDialog(
      BuildContext context,
      String message,
      VoidCallback? onRetry,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.orange),
            SizedBox(width: 8),
            Text('Network Error'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          if (onRetry != null)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                onRetry();
              },
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }

  // Test crash reporting (for debugging purposes)
  static void testCrashReporting() {
    if (kDebugMode) {
      debugPrint('Testing crash reporting...');
      throw Exception('Test crash for debugging purposes');
    }
  }

}