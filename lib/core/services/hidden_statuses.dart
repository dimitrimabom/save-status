import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import 'settings.dart';
import 'status_service.dart' show statusKey;

/// Statuses the user chose not to see in lists. Nothing is deleted from WhatsApp (the app only has
/// read access to its folder); hiding just removes the status from Save Status's own lists.
///
/// Stored as `statusKey → hidden-at` in shared_preferences. WhatsApp removes a status after 24 h,
/// so entries older than [retention] can never match a live file again and are pruned.
class HiddenStatuses extends Notifier<Map<String, int>> {
  static const _prefKey = 'hiddenStatuses';
  static const retention = Duration(days: 30);

  @override
  Map<String, int> build() {
    final p = ref.read(sharedPrefsProvider);
    final raw = p.getString(_prefKey);
    var map = <String, int>{};
    if (raw != null) {
      try {
        map = (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int));
      } catch (_) {
        // Corrupt value: start clean rather than crash the whole app.
      }
    }
    final cutoff = DateTime.now().subtract(retention).millisecondsSinceEpoch;
    final pruned = {
      for (final e in map.entries)
        if (e.value >= cutoff) e.key: e.value,
    };
    if (pruned.length != map.length) p.setString(_prefKey, jsonEncode(pruned));
    return pruned;
  }

  void _save(Map<String, int> next) {
    state = next;
    ref.read(sharedPrefsProvider).setString(_prefKey, jsonEncode(next));
  }

  void hide(Iterable<DetectedStatus> statuses) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _save({...state, for (final s in statuses) statusKey(s.name, s.sizeBytes): now});
  }

  void unhide(Iterable<String> keys) {
    final next = {...state}..removeWhere((k, _) => keys.contains(k));
    _save(next);
  }

  void clear() => _save({});
}

final hiddenStatusesProvider =
    NotifierProvider<HiddenStatuses, Map<String, int>>(HiddenStatuses.new);
