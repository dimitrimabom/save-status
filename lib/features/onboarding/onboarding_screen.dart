import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/platform.dart';
import '../../app/router.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/services/settings.dart';
import '../../core/widgets/media_widgets.dart';
import '../../core/l10n/l10n.dart';

/// Three steps, shown once, skippable (spec 01 §3.2). iOS never promises discovery.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;

  static List<String> get _titles => [tr('Discover statuses'), tr('Save what you love'), tr('Everything in one place')];

  List<String> get _bodies => [
        isIosUi
            ? tr('Bring in photos and videos from WhatsApp and other apps, and keep them in one clean gallery.')
            : tr('See photos and videos from your WhatsApp and WhatsApp Business statuses in one clean gallery.'),
        tr('Keep any photo or video with one tap. Saved copies stay even after the status expires.'),
        tr('Your saved media is sorted by type, always one tap away.'),
      ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(settingsProvider.notifier).completeOnboarding();
    context.go(isIosUi ? Routes.addStatuses : Routes.connect);
  }

  void _next() {
    if (_page == 2) {
      _finish();
    } else {
      _pages.nextPage(duration: SsMotion.page, curve: SsMotion.standard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: _finish, child: Text(tr('Skip'))),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: 3,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: SsLayout.screenMargin + 4),
                child: Column(children: [
                  const Spacer(),
                  // Shrinks on short screens instead of overflowing.
                  Flexible(
                    flex: 8,
                    child: FittedBox(fit: BoxFit.scaleDown, child: _Illustration(step: i)),
                  ),
                  const SizedBox(height: SsSpace.l),
                  Semantics(
                    header: true,
                    child: Text(_titles[i],
                        textAlign: TextAlign.center,
                        style: SsText.headline.copyWith(color: c.textPrimary)),
                  ),
                  const SizedBox(height: SsSpace.s),
                  Text(_bodies[i],
                      textAlign: TextAlign.center,
                      style: SsText.body.copyWith(color: c.textSecondary)),
                  const Spacer(flex: 2),
                ]),
              ),
            ),
          ),
          Semantics(
            label: tr('Step {n} of 3', {'n': _page + 1}),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < 3; i++)
                AnimatedContainer(
                  duration: SsMotion.selection,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _page ? c.primary700 : c.textDisabled,
                    borderRadius: BorderRadius.circular(SsRadius.full),
                  ),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin + 4, SsSpace.l, SsLayout.screenMargin + 4, 0),
            child: Row(children: [
              Icon(Icons.shield_outlined, size: 18, color: c.textSecondary),
              const SizedBox(width: SsSpace.xs),
              Expanded(
                child: Text(tr('Media is processed on your phone. Nothing is uploaded.'),
                    style: SsText.bodyS.copyWith(color: c.textSecondary)),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.s, SsLayout.screenMargin, SsSpace.m),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _next, child: Text(_page == 2 ? tr('Get started') : tr('Continue'))),
            ),
          ),
        ]),
      ),
    );
  }
}

/// A grid of statuses for step 1, a save moment for step 2, a sorted library for step 3.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.step});
  final int step;

  static Widget _photo(String name, {required double radius, List<Widget> over = const []}) =>
      AspectRatio(
        aspectRatio: 3 / 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/onboarding/$name.jpg',
                fit: BoxFit.cover, cacheWidth: 480, excludeFromSemantics: true),
            ...over,
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => switch (step) {
        0 => _grid(context),
        1 => _stack(context),
        _ => _library(context),
      };

  Widget _grid(BuildContext context) {
    final c = context.ss;
    const chat = Icons.chat_bubble_outline_rounded;
    const biz = Icons.work_outline_rounded;
    Widget tile(String name, IconData badge, [String? duration]) =>
        _photo(name, radius: 10, over: [
          Positioned(top: 6, left: 6, child: SourceBadge(icon: badge)),
          if (duration != null)
            Positioned(
              bottom: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(SsRadius.full)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.play_arrow_rounded, size: 12, color: Colors.white),
                  const SizedBox(width: 2),
                  Text(duration, style: SsText.caption.copyWith(color: Colors.white, fontSize: 11)),
                ]),
              ),
            ),
        ]);

    Widget row(List<Widget> tiles) => Row(children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(child: tiles[i]),
          ],
        ]);

    return Container(
      width: 264,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(SsRadius.sheet),
        border: Border.all(color: c.outline),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        row([tile('confetti', chat), tile('dish', chat, '0:15'), tile('beach', biz)]),
        const SizedBox(height: 6),
        row([tile('model', biz, '0:30'), tile('friends', chat), tile('coffee', chat)]),
      ]),
    );
  }

  Widget _stack(BuildContext context) {
    final c = context.ss;
    const turn = 7 * 3.14159265 / 180;
    return SizedBox(
      width: 264,
      height: 290,
      child: Stack(children: [
        Positioned(
          left: 18,
          top: 30,
          width: 150,
          child: Transform.rotate(angle: -turn, child: _photo('concert', radius: 10)),
        ),
        Positioned(
          right: 18,
          top: 30,
          width: 150,
          child: Transform.rotate(angle: turn, child: _photo('road', radius: 10)),
        ),
        Positioned(
          left: 52,
          top: 8,
          width: 160,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(color: Color(0x2E142D24), blurRadius: 32, offset: Offset(0, 12))
              ],
            ),
            child: _photo('dish', radius: 14),
          ),
        ),
        Positioned(
          left: 104,
          bottom: 6,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: c.primary700, shape: BoxShape.circle),
            child: Icon(Icons.download_rounded,
                color: Theme.of(context).colorScheme.onPrimary, size: 28),
          ),
        ),
      ]),
    );
  }

  Widget _library(BuildContext context) {
    final c = context.ss;
    Widget row(IconData icon, String label, List<String> photos) => Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(SsRadius.sheet),
            border: Border.all(color: c.outline),
          ),
          child: Column(children: [
            Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: c.surfaceSecondary, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 20, color: c.primary700),
              ),
              const SizedBox(width: 12),
              Text(label, style: SsText.body.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              for (var i = 0; i < photos.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: _photo(photos[i], radius: 8)),
              ],
            ]),
          ]),
        );

    return SizedBox(
      width: 280,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        row(Icons.image_outlined, 'Photos', ['confetti', 'friends', 'pizza']),
        const SizedBox(height: 10),
        row(Icons.videocam_outlined, tr('Videos'), ['beach', 'concert', 'sprint']),
      ]),
    );
  }
}
