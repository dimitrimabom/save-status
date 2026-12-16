import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/widgets/brand.dart';
import '../../core/l10n/l10n.dart';

class InfoPage {
  const InfoPage(this.title, this.sections, {this.showCredit = false});
  final String title;
  final List<(String, String)> sections;
  final bool showCredit;
}

/// In-app text pages. Store, privacy and support URLs are an open owner decision, so these pages
/// say what the app does and does not do, locally, with no network.
abstract final class InfoPages {
  static InfoPage get privacy => InfoPage(tr('Privacy policy'), [
    (tr('Nothing leaves your phone'),
        tr('Save Status has no account, no backend and no analytics. The photos and videos you save or import stay on this device.')),
    (tr('What the app reads'),
        tr('On Android, only the status folders you pick yourself with the system folder picker, plus the files you choose to import. On iPhone, only what you share to the app or pick from Photos or Files.')),
    (tr('What the app stores'),
        tr('Saved copies, small thumbnails and your settings, all in the app’s private storage. You can clear the cache or delete saved media at any time in Settings › Storage.')),
    (tr('Network'),
        tr('The app does not upload anything. It only opens a web page when you ask for the privacy policy, support or a store page.')),
  ]);

  static InfoPage get local => InfoPage(tr('Local storage'), [
    (tr('Media never leaves this phone'),
        tr('Everything you save goes to your phone’s gallery, and Save Status keeps its own copy for the Downloads page. Removing an item from Downloads deletes only that copy.')),
    (tr('Original statuses'),
        tr('A status shown in the Status tab is only a reference to a file WhatsApp keeps. It can disappear at any time, which is why saving makes a copy.')),
  ]);

  static InfoPage get about => InfoPage(tr('About Save Status'), [
    (tr('Keep what matters.'),
        tr('Save Status finds statuses, keeps the ones that matter and helps you find them again later. Fast, private, offline.')),
    (tr('Independent app'),
        tr('Save Status is an independent app and is not affiliated with WhatsApp or Meta.')),
  ], showCredit: true);

  static InfoPage get support => InfoPage(tr('Support'), [
    (tr('I can’t see any statuses'),
        tr('Open Connect sources, grant access to each .Statuses folder once, then pull to refresh. Statuses appear after you view them in WhatsApp.')),
    (tr('Access was turned off'),
        tr('Android removed folder access, usually after clearing app data or an update. Grant it again from Connect sources.')),
    ('Contact',
        tr('Support details will be listed here once the owner publishes the support address. Browsing and saving always work offline.')),
  ]);
}

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.page});
  final InfoPage page;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: tr('Back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(page.title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.xs, SsLayout.screenMargin, SsSpace.x2l),
        children: [
          if (page.showCredit) ...[
            const Center(child: SaveStatusMark(size: 72)),
            const SizedBox(height: SsSpace.m),
          ],
          for (final (h, b) in page.sections) ...[
            Semantics(header: true, child: Text(h, style: SsText.title.copyWith(color: c.textPrimary))),
            const SizedBox(height: SsSpace.xxs),
            Text(b, style: SsText.body.copyWith(color: c.textSecondary)),
            const SizedBox(height: SsSpace.l),
          ],
          if (page.showCredit) const AltplusCredit(),
        ],
      ),
    );
  }
}
