import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/providers.dart';
import '../core/services/settings.dart';
import 'router.dart';
import 'theme/save_status_theme.dart';
import 'theme/theme_mode_provider.dart';

class SaveStatusApp extends ConsumerStatefulWidget {
  const SaveStatusApp({super.key});

  @override
  ConsumerState<SaveStatusApp> createState() => _SaveStatusAppState();
}

class _SaveStatusAppState extends ConsumerState<SaveStatusApp> {
  StreamSubscription<void>? _shares;

  @override
  void initState() {
    super.initState();
    final bridge = ref.read(platformBridgeProvider);
    _shares = bridge.inboxChanged.listen((_) => _openShare());
    WidgetsBinding.instance.addPostFrameCallback((_) => _openShare());
    ref.listenManual(settingsProvider.select((s) => s.notifications),
        (_, on) => bridge.setBackgroundScan(on),
        fireImmediately: true);
  }

  @override
  void dispose() {
    _shares?.cancel();
    super.dispose();
  }

  /// Media just sent from another app: show it, wherever the user was.
  Future<void> _openShare() async {
    if (!await ref.read(platformBridgeProvider).takeShare() || !mounted) return;
    await ref.read(inboxProvider.notifier).refresh();
    if (!mounted) return;
    final router = ref.read(routerProvider);
    final open = router.routerDelegate.currentConfiguration.matches;
    if (open.isNotEmpty && open.last.matchedLocation == Routes.shared) return;
    router.push(Routes.shared);
  }

  @override
  Widget build(BuildContext context) {
    final pref = AppLanguage.parse(ref.watch(settingsProvider.select((s) => s.language)));
    // Resolve before building any screen so `tr()` already speaks the right language.
    L10n.code = L10n.resolve(pref);
    return MaterialApp.router(
      title: 'Save Status',
      debugShowCheckedModeBanner: false,
      theme: ssTheme(Brightness.light),
      darkTheme: ssTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(routerProvider),
      // null = follow the phone's language (English when it is neither English nor French).
      locale: pref == AppLanguage.system ? null : Locale(pref.name),
      supportedLocales: const [Locale('en'), Locale('fr')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (device, supported) {
        if (pref == AppLanguage.system) {
          L10n.code = L10n.resolve(pref, device?.languageCode);
        }
        return Locale(L10n.code);
      },
      // New language → rebuild every screen so all texts are re-read.
      builder: (context, child) =>
          KeyedSubtree(key: ValueKey(L10n.code), child: child ?? const SizedBox.shrink()),
    );
  }
}
