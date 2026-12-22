import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Permission for the optional Android notification "{n} new statuses", off until the user turns
/// it on in Settings (Android 13+ asks for POST_NOTIFICATIONS at that moment).
///
/// The notification itself is sent by `StatusScanWorker.kt`, which looks at the folders while the
/// app is closed. With the app open the new statuses are already on screen, so nothing is sent.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  /// Returns false when the user refused the permission.
  Future<bool> enable() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final android =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());
