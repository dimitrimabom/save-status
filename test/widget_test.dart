import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:save_status/app/app.dart';
import 'package:save_status/app/theme/save_status_theme.dart';
import 'package:save_status/app/theme/tokens.dart';
import 'package:save_status/core/models/models.dart';
import 'package:save_status/core/services/library_service.dart';
import 'package:save_status/core/services/platform_bridge.dart';
import 'package:save_status/core/widgets/feedback.dart';

import 'helpers.dart';

/// Pumps the whole app on a Pixel-sized screen.
Future<void> pumpApp(WidgetTester tester, TestEnv env) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(overrides: env.overrides, child: const SaveStatusApp()));
  await tester.pumpAndSettle();
}

NativeEntry entry(String name, {bool video = false}) => NativeEntry(
      uri: 'content://tree/$name',
      name: name,
      mime: video ? 'video/mp4' : 'image/jpeg',
      size: 100,
      modified: DateTime.now(),
    );

void main() {
  late TestEnv env;
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  Future<void> boot(
    WidgetTester tester, {
    Map<String, Object>? prefs,
    FakeBridge? bridge,
    List<SavedItem> library = const [],
  }) async {
    env = (await tester.runAsync(() => TestEnv.create(
        prefs: {'onboardingDone': true, ...?prefs}, bridge: bridge, library: library)))!;
    addTearDown(() => tester.runAsync(env.dispose));
  }

  group('first launch and onboarding', () {
    testWidgets('state 1: welcome → three onboarding steps → connect sources', (tester) async {
      env = (await tester.runAsync(TestEnv.create))!;
      addTearDown(() => tester.runAsync(env.dispose));
      await pumpApp(tester, env);
      expect(find.text('Welcome to Save Status'), findsOneWidget);
      expect(find.text('Connect a source to see statuses already on this phone.'), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(find.text('Discover statuses'), findsOneWidget);
      expect(find.text('Media is processed on your phone. Nothing is uploaded.'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Save what you love'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Everything in one place'), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(find.text('How folder access works'), findsOneWidget);
      expect(env.prefs.getBool('onboardingDone'), isTrue);
    });

    testWidgets('skip goes to connect sources; "I\'ll do this later" opens Status', (tester) async {
      env = (await tester.runAsync(TestEnv.create))!;
      addTearDown(() => tester.runAsync(env.dispose));
      await pumpApp(tester, env);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('How folder access works'), findsOneWidget);
      await tester.tap(find.text('I’ll do this later'));
      await tester.pumpAndSettle();
      expect(find.text('Downloads'), findsWidgets); // main shell
    });

    testWidgets('iOS onboarding never promises discovery', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      env = (await tester.runAsync(TestEnv.create))!;
      addTearDown(() => tester.runAsync(env.dispose));
      await pumpApp(tester, env);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bring in photos and videos from WhatsApp and other apps, and keep them in one clean gallery.'),
        findsOneWidget,
      );
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('shell', () {
    testWidgets('the very first frame is the app itself: no animated splash in Flutter', (tester) async {
      await boot(tester);
      await tester.pumpWidget(ProviderScope(overrides: env.overrides, child: const SaveStatusApp()));
      expect(find.byType(NavigationDestination), findsNWidgets(2));
      await tester.pumpAndSettle();
    });

    testWidgets('Android: two tabs (Status, Downloads) and Settings behind the three dots', (tester) async {
      await boot(tester);
      await pumpApp(tester, env);
      expect(find.text('Status'), findsWidgets);
      expect(find.text('Downloads'), findsWidgets);
      for (final gone in ['Home', 'Import']) {
        expect(find.text(gone), findsNothing);
      }
      expect(find.byType(NavigationDestination), findsNWidgets(2));

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Sources'), findsOneWidget);
      expect(find.text('WhatsApp Business'), findsWidgets);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(NavigationDestination), findsNWidgets(2));
    });

    testWidgets('iOS: opens on Import, with Downloads as the other tab', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await boot(tester);
      await pumpApp(tester, env);
      expect(find.text('Import'), findsWidgets);
      expect(find.text('Status'), findsNothing);
      expect(find.text('Home'), findsNothing);
      expect(find.text('ADD FROM'), findsOneWidget);
      expect(
          find.text('iPhone doesn’t let apps read WhatsApp’s storage. Statuses arrive only when you share or import them.'),
          findsOneWidget);
      expect(find.byTooltip('Settings'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('status explorer states', () {
    Future<void> openStatus(WidgetTester tester) async {
      await tester.tap(find.text('Status').last);
      await tester.pumpAndSettle();
    }

    testWidgets('state 2: folder access needed', (tester) async {
      await boot(tester);
      await pumpApp(tester, env);
      await openStatus(tester);
      expect(find.text('Folder access needed'), findsOneWidget);
      expect(find.text('Grant access'), findsOneWidget);
    });

    testWidgets('state 3: WhatsApp not installed', (tester) async {
      await boot(tester, bridge: FakeBridge(installed: {}));
      await pumpApp(tester, env);
      await openStatus(tester);
      expect(find.text('WhatsApp isn’t installed'), findsOneWidget);
      expect(find.text('Check again'), findsWidgets);
    });

    testWidgets('only WhatsApp installed: no selector, no Business; installing Business adds it live',
        (tester) async {
      final fake = FakeBridge(installed: {'com.whatsapp'});
      await boot(tester, bridge: fake);
      await pumpApp(tester, env);
      await openStatus(tester);
      expect(find.text('Business'), findsNothing);
      expect(find.byType(TabBar), findsNothing);

      fake.installed.add('com.whatsapp.w4b'); // the user installs WhatsApp Business
      await tester.pump(const Duration(seconds: 4)); // next live check
      await tester.pumpAndSettle();
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('Business'), findsOneWidget);
    });

    testWidgets('only Business installed shows just Business', (tester) async {
      await boot(tester, bridge: FakeBridge(installed: {'com.whatsapp.w4b'}));
      await pumpApp(tester, env);
      await openStatus(tester);
      expect(find.byType(TabBar), findsNothing);
      expect(find.text('WhatsApp'), findsNothing);
    });

    testWidgets('the next tab follows the finger while dragging past the last page', (tester) async {
      const tree = 'content://tree/wa';
      await boot(tester,
          prefs: {'tree.whatsapp': tree},
          bridge: FakeBridge(persisted: [tree], entries: {tree: [entry('a.jpg')]}));
      await pumpApp(tester, env);
      await openStatus(tester);
      for (var i = 0; i < 2; i++) {
        await tester.drag(find.byType(TabBarView), const Offset(-400, 0));
        await tester.pumpAndSettle();
      }
      // Hold a drag past the last page: Downloads is partly on screen, Status still the active tab.
      final g = await tester.startGesture(tester.getCenter(find.byType(TabBarView)));
      await g.moveBy(const Offset(-60, 0));
      await tester.pump();
      await g.moveBy(const Offset(-60, 0));
      await tester.pump();
      expect(find.text('Nothing saved yet'), findsOneWidget);
      // Short drag, released: springs back to Status.
      await g.up();
      await tester.pumpAndSettle();
      expect(find.text('Nothing saved yet'), findsNothing);
    });

    testWidgets('swiping past the last page goes on to Downloads, and back again', (tester) async {
      const tree = 'content://tree/wa';
      await boot(tester,
          prefs: {'tree.whatsapp': tree},
          bridge: FakeBridge(persisted: [tree], entries: {tree: [entry('a.jpg')]}));
      await pumpApp(tester, env);
      await openStatus(tester);
      final selector = find.byType(TabBar);
      expect(selector, findsOneWidget);

      // All → WhatsApp → Business, then one more swipe leaves Status.
      for (var i = 0; i < 3; i++) {
        await tester.drag(find.byType(TabBarView), const Offset(-400, 0));
        await tester.pumpAndSettle();
      }
      expect(find.text('Downloads'), findsWidgets);
      expect(find.text('Business'), findsNothing); // we are on Downloads now
      expect(find.text('Nothing saved yet'), findsOneWidget);

      // Swiping right on Downloads' first page returns to the last Status page.
      await tester.drag(find.byType(TabBarView), const Offset(400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Business'), findsOneWidget);
      final bar = tester.widget<TabBar>(find.byType(TabBar));
      expect(bar.controller!.index, 2); // Business, the last Status page
    });

    testWidgets('state 5: no statuses yet', (tester) async {
      const tree = 'content://tree/wa';
      await boot(tester, 
        prefs: {'tree.whatsapp': tree},
        bridge: FakeBridge(persisted: [tree], entries: {tree: []}),
      );
      await pumpApp(tester, env);
      await openStatus(tester);
      expect(find.text('No statuses yet'), findsWidgets);
      expect(find.text('Open WhatsApp'), findsOneWidget);
    });

    testWidgets('state 12: source folder unavailable', (tester) async {
      const tree = 'content://tree/wa';
      await boot(tester, 
        prefs: {'tree.whatsapp': tree},
        bridge: FakeBridge(persisted: [tree], entries: {tree: null}),
      );
      await pumpApp(tester, env);
      await openStatus(tester);
      expect(find.text('Folder not found'), findsWidgets);
      expect(find.text('Select folder'), findsWidgets);
    });

    testWidgets('state 13: permission revoked', (tester) async {
      await boot(tester, prefs: {'tree.whatsapp': 'content://tree/wa'}, bridge: FakeBridge(persisted: []));
      await pumpApp(tester, env);
      await openStatus(tester);
      expect(find.text('Access was turned off'), findsWidgets);
      expect(find.text('Grant again'), findsWidgets);
    });

    testWidgets('detected statuses fill the grid; Select shows the contextual bar', (tester) async {
      const tree = 'content://tree/wa';
      await boot(tester, 
        prefs: {'tree.whatsapp': tree},
        bridge: FakeBridge(persisted: [tree], entries: {
          tree: [entry('a.jpg'), entry('b.mp4', video: true), entry('c.jpg')],
        }),
      );
      await pumpApp(tester, env);
      await openStatus(tester);
      expect(find.text('All 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Select'));
      await tester.pumpAndSettle();
      expect(find.text('0 selected'), findsOneWidget);
      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();
      expect(find.text('3 selected'), findsOneWidget);
      expect(find.text('Save 3 items'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
    });
  });

  group('hiding statuses', () {
    const tree = 'content://tree/wa';
    FakeBridge bridge() => FakeBridge(
        persisted: [tree], entries: {tree: [entry('a.jpg'), entry('b.mp4', video: true)]});

    Future<void> hideAll(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Select'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hide from list'));
      await tester.pumpAndSettle();
    }

    testWidgets('select → hide → undo, and the Hidden screen restores', (tester) async {
      await boot(tester, prefs: {'tree.whatsapp': tree}, bridge: bridge());
      await pumpApp(tester, env);
      await tester.tap(find.text('Status').last);
      await tester.pumpAndSettle();
      expect(find.text('All 2'), findsOneWidget);

      await hideAll(tester);
      expect(find.text('Hid 2 statuses'), findsOneWidget);
      expect(find.text('All statuses are hidden'), findsWidgets);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('All 2'), findsOneWidget);

      await hideAll(tester);
      await tester.tap(find.text('Show hidden statuses').first);
      await tester.pumpAndSettle();
      expect(find.text('Hidden statuses'), findsOneWidget);
      await tester.tap(find.text('Restore all'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing hidden'), findsOneWidget);
    });
  });

  group('downloads', () {
    Future<void> openDownloads(WidgetTester tester) async {
      await tester.tap(find.text('Downloads').last);
      await tester.pumpAndSettle();
    }

    testWidgets('state 14: empty downloads', (tester) async {
      await boot(tester);
      await pumpApp(tester, env);
      await openDownloads(tester);
      expect(find.text('Nothing saved yet'), findsOneWidget);
      expect(find.text('Explore statuses'), findsWidgets);
    });

    testWidgets('swiping moves All → Photos → Videos; there is no Favorites tab', (tester) async {
      await boot(tester, library: [fakeSaved('1')]);
      await pumpApp(tester, env);
      await openDownloads(tester);
      expect(find.text('1 saved · 1000 B on this phone'), findsOneWidget);
      expect(find.text('Favorites'), findsNothing);

      await tester.fling(find.byType(TabBarView), const Offset(-600, 0), 1500);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(TabBarView), const Offset(-600, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Nothing matches'), findsOneWidget); // Videos: the one item is a photo
    });
  });

  group('settings', () {
    testWidgets('theme picker switches to the dark tokens', (tester) async {
      await boot(tester);
      await pumpApp(tester, env);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      final ctx = tester.element(find.text('Settings').first);
      expect(Theme.of(ctx).brightness, Brightness.dark);
      expect(Theme.of(ctx).extension<SsColors>()!.background, SsColors.dark.background);
      expect(env.prefs.getInt('themeMode'), ThemeMode.dark.index);
    });

    testWidgets('the whole switch row toggles auto-scan; footer credits Altplus', (tester) async {
      await boot(tester);
      await pumpApp(tester, env);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Live updates'), 200);
      expect(env.prefs.getBool('autoScan'), isNull);
      await tester.tap(find.text('Live updates'));
      await tester.pumpAndSettle();
      expect(env.prefs.getBool('autoScan'), isFalse);

      await tester.scrollUntilVisible(find.text('Developed by'), 300);
      expect(find.text('Save Status is an independent app and is not affiliated with WhatsApp or Meta.'),
          findsOneWidget);
    });
  });

  group('dialogs and snackbars', () {
    Future<void> host(WidgetTester tester, Future<void> Function(BuildContext) run) async {
      await tester.pumpWidget(MaterialApp(
        theme: ssTheme(Brightness.light),
        home: Builder(
          builder: (ctx) => Scaffold(body: TextButton(onPressed: () => run(ctx), child: const Text('go'))),
        ),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('state 10: duplicate detected', (tester) async {
      DuplicateChoice? choice;
      await host(tester, (c) async => choice = await showDuplicateDialog(c, MediaKind.video));
      expect(find.text('Already saved'), findsOneWidget);
      expect(find.text('This video is already in Downloads. Save another copy?'), findsOneWidget);
      await tester.tap(find.text('Keep both'));
      await tester.pumpAndSettle();
      expect(choice, DuplicateChoice.keepBoth);
    });

    testWidgets('state 11: storage full offers photos only for a mixed selection', (tester) async {
      StorageFullChoice? choice;
      await host(
          tester,
          (c) async => choice = await showStorageFullDialog(c,
              neededBytes: 60 * 1024 * 1024, items: 3, canSavePhotosOnly: true));
      expect(find.text('Not enough space'), findsOneWidget);
      expect(find.text('Free at least 60 MB to save these 3 items.'), findsOneWidget);
      await tester.tap(find.text('Save photos only'));
      await tester.pumpAndSettle();
      expect(choice, StorageFullChoice.photosOnly);
    });

    testWidgets('toasts disappear by themselves after a couple of seconds', (tester) async {
      await host(tester, (c) async => showSavedSnack(c, 1, () {}));
      expect(find.text('Saved to your gallery'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.text('Saved to your gallery'), findsOneWidget); // long enough to be read
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Saved to your gallery'), findsNothing);
    });

    testWidgets('snackbar 8: saved, with View', (tester) async {
      var viewed = false;
      await host(tester, (c) async => showSavedSnack(c, 3, () => viewed = true));
      expect(find.text('3 items saved to your gallery'), findsOneWidget);
      await tester.tap(find.text('View'));
      expect(viewed, isTrue);
    });

    testWidgets('snackbar 9: failure stays until dismissed, with Retry', (tester) async {
      var retried = false;
      await host(tester, (c) async => showFailedSnack(c, 2, () => retried = true));
      expect(find.text('Couldn’t save 2 items'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });
  });

  test('grid columns follow the breakpoints', () {
    expect(SsLayout.gridColumns(360), 3);
    expect(SsLayout.gridColumns(600), 4);
    expect(SsLayout.gridColumns(840), 5);
  });
}
