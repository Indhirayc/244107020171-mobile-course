import 'package:flutter/foundation.dart';

/// Mencetak log hanya saat aplikasi berjalan pada debug mode.
void logDebug(String message) {
  if (kDebugMode) {
    debugPrint(message);
  }
}
