import 'dart:convert';

import 'package:egm/constants/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:loader_overlay/loader_overlay.dart';

void httpErrorHandler(
    {required http.Response response,
    required BuildContext context,
    required VoidCallback onSuccess}) {
  // Always attempt to hide the overlay for any response so the UI doesn't get stuck
  // We'll try to decode the response body safely for messages, but fallback to a
  // generic message when decoding fails.
  String? message;
  try {
    final decoded = jsonDecode(response.body);
    if (decoded is Map && decoded.containsKey('message')) {
      message = decoded['message']?.toString();
    } else if (decoded is List &&
        decoded.isNotEmpty &&
        decoded[0] is Map &&
        decoded[0].containsKey('responseMessage')) {
      message = decoded[0]['responseMessage']?.toString();
    }
  } catch (_) {
    // ignore JSON decode errors - we'll use a fallback message below
  }

  // Ensure loader is hidden for all cases
  try {
    context.loaderOverlay.hide();
  } catch (_) {
    // If hiding fails for any reason, swallow the error to avoid crashing the app
  }

  switch (response.statusCode) {
    case 200:
      onSuccess();
      break;
    case 400:
      debugPrint(response.body);
      showToast(context, message ?? "Bad request. Please try again.");
      break;
    case 401:
      debugPrint(response.body);
      showToast(context, message ?? "Unauthorized. Please check your credentials.");
      break;
    case 404:
      debugPrint(response.body);
      showToast(context, message ?? "Resource not found.");
      break;
    case 500:
      debugPrint(response.body);
      showToast(context, message ?? "An error occurred, please try again later.");
      break;
    default:
      debugPrint('HTTP ${response.statusCode}: ${response.body}');
      showToast(context,
          message ?? "Unexpected server response (${response.statusCode}).");
  }
}
