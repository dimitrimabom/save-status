import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_status/app/app.dart';
import 'package:save_status/app/theme/save_status_theme.dart';
import 'package:save_status/app/theme/tokens.dart';
import 'package:save_status/core/models/models.dart';
import 'package:save_status/core/services/settings.dart';
import 'package:save_status/core/services/status_service.dart';
import 'package:save_status/core/widgets/feedback.dart';
import 'package:save_status/core/widgets/media_widgets.dart';
import 'package:save_status/core/widgets/state_view.dart';
import 'package:save_status/features/import/shared_inbox_screen.dart';
import 'package:save_status/features/viewer/viewer_screen.dart';

import 'helpers.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  Future<TestEnv> boot(WidgetTester tester, {FakeBridge? bridge}) async {
    final env = (await tester.runAsync(
        () => TestEnv.create(prefs: {'onboardingDone': true}, bridge: bridge)))!;
    addTearDown(() => tester.runAsync(env.dispose));
    return env;
  }

  Future<void> pump(WidgetTester tester, TestEnv env) async {
    await tester.pumpWidget(ProviderScope(overrides: env.overrides, child: const SaveStatusApp()));
    await tester.pumpAndSettle();
  }

  group('shares on Android', () {
    testWidgets('a share that starts the app opens its screen', (tester) async {
      final env = await boot(tester, bridge: FakeBridge()..pendingShare = true);
      await pump(tester, env);
      expect(find.byType(SharedInboxScreen), findsOneWidget);
    });

    testWidgets('a share while the app is open opens it once; back returns', (tester) async {
      final env = await boot(tester);
      await pump(tester, env);
      expect(find.byType(SharedInboxScreen), findsNothing);
      for (var i = 0; i < 2; i++) {
        env.bridge.pendingShare = true;
        env.bridge.shares.add(null);
        await tester.pumpAndSettle();
        expect(find.byType(SharedInboxScreen, skipOffstage: false), findsOneWidget);
      }
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(SharedInboxScreen), findsNothing);
      expect(find.byType(NavigationDestination), findsNWidgets(2));
    });
  });

  testWidgets('shares left unsaved stay reachable from Downloads, and can be dropped',
      (tester) async {
    final env = await boot(tester);
    final file = File('${env.root.path}/inbox/1_photo.jpg');
    file.createSync(recursive: true);
    await pump(tester, env);
    await tester.tap(find.text('Downloads'));
    await tester.pumpAndSettle();
    expect(find.text('1 item to save'), findsOneWidget);
    await tester.tap(find.text('1 item to save'));
    await tester.pumpAndSettle();
    expect(find.byType(SharedInboxScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(file.existsSync(), isFalse);
    expect(find.byType(SharedInboxScreen), findsNothing);
    expect(find.text('1 item to save'), findsNothing);
  });

  testWidgets('photo viewer: a very fast flick changes photo, a pinch still zooms', (tester) async {
    final env = await boot(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: env.overrides,
      child: MaterialApp(
        theme: ssTheme(Brightness.dark),
        home: ViewerScreen(
          args: ViewerArgs(
            entries: [for (final i in ['1', '2', '3']) ViewerEntry.saved(fakeSaved(i))],
            index: 0,
            backLabel: 'x',
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('1 of 3'), findsOneWidget);
    final center = tester.getCenter(find.byType(PageView));
    final flick = await tester.startGesture(center + const Offset(200, 60));
    for (var i = 1; i <= 4; i++) {
      await flick.moveBy(const Offset(-90, 0), timeStamp: Duration(milliseconds: 16 * i));
    }
    await flick.up(timeStamp: const Duration(milliseconds: 80));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('2 of 3'), findsOneWidget);

    final a = await tester.startGesture(center - const Offset(30, 0));
    final b = await tester.startGesture(center + const Offset(30, 0));
    for (var i = 0; i < 6; i++) {
      await a.moveBy(const Offset(-15, 0));
      await b.moveBy(const Offset(15, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await a.up();
    await b.up();
    await tester.pump(const Duration(seconds: 1));
    final v = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer).first);
    expect(v.transformationController!.value.getMaxScaleOnAxis(), greaterThan(1.5));
    expect(find.textContaining('2 of 3'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the background scan follows the notifications setting', (tester) async {
    final env = await boot(tester);
    await pump(tester, env);
    expect(env.bridge.backgroundScan, isFalse);
    final ref = ProviderScope.containerOf(tester.element(find.byType(SaveStatusApp)));
    ref.read(settingsProvider.notifier).setNotifications(true);
    await tester.pumpAndSettle();
    expect(env.bridge.backgroundScan, isTrue);
  });

  for (final b in Brightness.values) {
    testWidgets('Delete and storage warnings are readable (${b.name})', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(MaterialApp(
        theme: ssTheme(b),
        home: Scaffold(body: Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        })),
      ));
      confirmDelete(ctx, 1);
      await tester.pumpAndSettle();
      final style = tester.widget<FilledButton>(find.byType(FilledButton)).style!;
      expect(_contrast(style.backgroundColor!.resolve({})!, style.foregroundColor!.resolve({})!),
          greaterThan(4.5));
      final surface = Theme.of(ctx).colorScheme.surface;
      final disc = Color.alphaBlend(warningTint(ctx), surface);
      expect(_contrast(disc, ctx.ss.warningText), greaterThan(4.5));
    });
  }

  testWidgets('a thumbnail being made shows a plain tile, then the glyph if there is none',
      (tester) async {
    final env = await boot(tester);
    final status = DetectedStatus(
      documentUri: 'content://a',
      source: StatusSource.whatsapp,
      kind: MediaKind.photo,
      name: 'a.jpg',
      sizeBytes: 1,
      modifiedAt: DateTime(2026),
    );
    await tester.pumpWidget(ProviderScope(
      overrides: env.overrides,
      child: MaterialApp(theme: ssTheme(Brightness.dark), home: StatusImage(status: status)),
    ));
    expect(find.byType(MediaLoading), findsOneWidget);
    expect(find.byType(MediaPlaceholder), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(MediaPlaceholder), findsOneWidget);

    // "Clear cache" drops the paths: tiles go back to the plain state while they are rebuilt.
    ProviderScope.containerOf(tester.element(find.byType(StatusImage)))
        .invalidate(statusMetaProvider);
    await tester.pump();
    expect(find.byType(MediaLoading), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
