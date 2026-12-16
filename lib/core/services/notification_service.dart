import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings.dart';
import '../l10n/l10n.dart';

/// Optional Android notification: "{n} new statuses", at most once per hour, off until the
/// user turns it on in Settings (Android 13+ asks for POST_NOTIFICATIONS at that moment).
abstract class Notifier2 {
  Future<bool> enable();
  Future<void> newStatuses(int count);
}

class NotificationService implements Notifier2 {
  NotificationService(this._ref);
  final Ref _ref;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get _android => defaultTargetPlatform == TargetPlatform.android;

  Future<void> _init() async {
    if (_ready || !_android) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      ),
    );
    _ready = true;
  }

  /// Returns false when the user refused the permission.
  @override
  Future<bool> enable() async {
    if (!_android) return false;
    try {
      await _init();
      final android =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> newStatuses(int count) async {
    if (!_android || count <= 0) return;
    final prefs = _ref.read(sharedPrefsProvider);
    if (!_ref.read(settingsProvider).notifications) return;
    final last = prefs.getInt('lastNotified') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - last < const Duration(hours: 1).inMilliseconds) return;
    try {
      await _init();
      await _plugin.show(
        id: 1,
        title: 'Save Status',
        body: count == 1 ? tr('{n} new status', {'n': count}) : tr('{n} new statuses', {'n': count}),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'new_statuses',
            tr('New statuses'),
            channelDescription: tr('Tells you when a scan finds new statuses.'),
          ),
        ),
      );
      await prefs.setInt('lastNotified', now);
    } catch (_) {}
  }
}

final notificationServiceProvider = Provider<Notifier2>((ref) => NotificationService(ref));
