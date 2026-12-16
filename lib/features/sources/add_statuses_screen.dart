import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/widgets/ss_card.dart';
import '../import/import_actions.dart';
import '../../core/l10n/l10n.dart';

/// iOS "Add your statuses": says plainly that media is sent in, never discovered (spec 3.4).
class AddStatusesScreen extends ConsumerWidget {
  const AddStatusesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ss;
    const b = TextStyle(fontWeight: FontWeight.w700);

    Widget step(int n, String title, String body) => Padding(
          padding: const EdgeInsets.symmetric(vertical: SsSpace.xs),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.surfaceSecondary, shape: BoxShape.circle),
              child: Text('$n', style: SsText.label.copyWith(color: c.primary700, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: SsSpace.s),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: SsText.title.copyWith(color: c.textPrimary)),
                const SizedBox(height: 2),
                Text(body, style: SsText.body.copyWith(color: c.textSecondary)),
              ]),
            ),
          ]),
        );

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => context.go(Routes.start),
              child: Text(tr('Not now')),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, 0, SsLayout.screenMargin, SsSpace.m),
              children: [
                Text(tr('Add your statuses'), style: SsText.iosLargeTitle.copyWith(color: c.textPrimary)),
                const SizedBox(height: SsSpace.xs),
                Text(
                  tr('iPhone keeps WhatsApp’s files private, so Save Status can’t browse them. Instead, you send media here in a few taps.'),
                  style: SsText.body.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: SsSpace.m),
                step(1, tr('Find the status in WhatsApp'),
                    tr('Open the photo or video and use Share or Save where WhatsApp offers it.')),
                step(2, tr('Send it to Save Status'),
                    tr('In the share sheet tap Save Status. Not listed? Scroll the app row and tap More to turn it on.')),
                step(3, tr('Or import it here'),
                    tr('Already in Photos or Files? Pick it straight from Save Status.')),
                const SizedBox(height: SsSpace.m),
                InfoStrip(
                  icon: Icons.photo_library_outlined,
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: tr('Choose ')),
                    TextSpan(text: tr('Limited Access'), style: b),
                    TextSpan(text: tr(' to share only the items you pick.')),
                  ])),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, 0, SsLayout.screenMargin, SsSpace.s),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed: () => importFromPhotos(context, ref), child: Text(tr('Import from Photos'))),
              ),
              const SizedBox(height: SsSpace.xs),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                    onPressed: () => importFromFiles(context, ref), child: Text(tr('Browse Files'))),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
