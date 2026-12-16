import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Injected at startup (and overridden in tests).
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

enum LibraryLayout { grid, list }

enum DownloadsSort { dateSaved, dateOfStatus, size }

class AppSettings {
  const AppSettings({
    this.onboardingDone = false,
    this.themeMode = ThemeMode.system,
    this.notifications = false,
    this.autoScan = true,
    this.language = 'system',
    this.layout = LibraryLayout.grid,
    this.sort = DownloadsSort.dateSaved,
    this.bannerDismissed = false,
    this.zoomHintShown = false,
    this.lastVisit,
  });

  final bool onboardingDone;
  final ThemeMode themeMode;
  final bool notifications;
  final bool autoScan;
  final String language;
  final LibraryLayout layout;
  final DownloadsSort sort;
  final bool bannerDismissed;
  final bool zoomHintShown;
  final DateTime? lastVisit;

  AppSettings copyWith({
    bool? onboardingDone,
    ThemeMode? themeMode,
    bool? notifications,
    bool? autoScan,
    String? language,
    LibraryLayout? layout,
    DownloadsSort? sort,
    bool? bannerDismissed,
    bool? zoomHintShown,
    DateTime? lastVisit,
  }) =>
      AppSettings(
        onboardingDone: onboardingDone ?? this.onboardingDone,
        themeMode: themeMode ?? this.themeMode,
        notifications: notifications ?? this.notifications,
        autoScan: autoScan ?? this.autoScan,
        language: language ?? this.language,
        layout: layout ?? this.layout,
        sort: sort ?? this.sort,
        bannerDismissed: bannerDismissed ?? this.bannerDismissed,
        zoomHintShown: zoomHintShown ?? this.zoomHintShown,
        lastVisit: lastVisit ?? this.lastVisit,
      );
}

class SettingsController extends Notifier<AppSettings> {
  SharedPreferences get _p => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final p = ref.watch(sharedPrefsProvider);
    final last = p.getInt('lastVisit');
    return AppSettings(
      onboardingDone: p.getBool('onboardingDone') ?? false,
      themeMode: ThemeMode.values[(p.getInt('themeMode') ?? 0).clamp(0, 2)],
      notifications: p.getBool('notifications') ?? false,
      autoScan: p.getBool('autoScan') ?? true,
      language: AppLanguage.parse(p.getString('language')).name,
      layout: LibraryLayout.values[(p.getInt('layout') ?? 0).clamp(0, 1)],
      sort: DownloadsSort.values[(p.getInt('sort') ?? 0).clamp(0, 2)],
      bannerDismissed: p.getBool('bannerDismissed') ?? false,
      zoomHintShown: p.getBool('zoomHintShown') ?? false,
      lastVisit: last == null ? null : DateTime.fromMillisecondsSinceEpoch(last),
    );
  }

  void completeOnboarding() {
    _p.setBool('onboardingDone', true);
    state = state.copyWith(onboardingDone: true);
  }

  void setTheme(ThemeMode m) {
    _p.setInt('themeMode', m.index);
    state = state.copyWith(themeMode: m);
  }

  void setNotifications(bool v) {
    _p.setBool('notifications', v);
    state = state.copyWith(notifications: v);
  }

  void setAutoScan(bool v) {
    _p.setBool('autoScan', v);
    state = state.copyWith(autoScan: v);
  }

  void setLanguage(String v) {
    _p.setString('language', v);
    state = state.copyWith(language: v);
  }

  void setLayout(LibraryLayout v) {
    _p.setInt('layout', v.index);
    state = state.copyWith(layout: v);
  }

  void setSort(DownloadsSort v) {
    _p.setInt('sort', v.index);
    state = state.copyWith(sort: v);
  }

  void dismissBanner() {
    _p.setBool('bannerDismissed', true);
    state = state.copyWith(bannerDismissed: true);
  }

  void zoomHintSeen() {
    _p.setBool('zoomHintShown', true);
    state = state.copyWith(zoomHintShown: true);
  }

  /// Remembers the visit so Home can say "{n} new statuses since your last visit".
  void markVisit() {
    final now = DateTime.now();
    _p.setInt('lastVisit', now.millisecondsSinceEpoch);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
