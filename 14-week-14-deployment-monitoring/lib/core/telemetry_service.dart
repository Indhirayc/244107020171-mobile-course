import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Helper terpusat untuk mengirim event Analytics non-sensitif dan laporan
/// error Crashlytics secara aman (termasuk saat unit/widget test tanpa Firebase).
class TelemetryService {
  const TelemetryService._();

  static bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  /// Mencatat event `beta_feature_opened` dengan parameter non-PII.
  static Future<bool> logBetaFeatureOpened({
    required String screenName,
    required String featureName,
  }) async {
    if (!_isFirebaseReady) return false;
    try {
      await FirebaseAnalytics.instance.logEvent(
        name: 'beta_feature_opened',
        parameters: {'screen_name': screenName, 'feature_name': featureName},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mengirim satu error non-fatal buatan ke Crashlytics tanpa menghentikan aplikasi.
  static Future<bool> recordNonFatalTestError() async {
    if (!_isFirebaseReady) return false;
    try {
      await FirebaseCrashlytics.instance.recordError(
        StateError('Simulated non-fatal beta check'),
        StackTrace.current,
        reason: 'Manual beta telemetry verification',
        fatal: false,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
