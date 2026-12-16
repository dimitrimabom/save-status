import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/models/models.dart';
import '../../core/services/status_service.dart';
import '../../core/widgets/ss_card.dart';
import '../../core/l10n/l10n.dart';

String treePath(String? uri) {
  if (uri == null) return '';
  final d = Uri.decodeFull(uri);
  final i = d.indexOf('/tree/');
  var p = i >= 0 ? d.substring(i + 6) : d;
  final colon = p.indexOf(':');
  if (colon >= 0) p = p.substring(colon + 1);
  return p;
}

/// Android "Connect sources": pick each `.Statuses` folder once; Android remembers it (spec 3.3).
class ConnectSourcesScreen extends ConsumerStatefulWidget {
  const ConnectSourcesScreen({super.key});

  @override
  ConsumerState<ConnectSourcesScreen> createState() => _ConnectSourcesScreenState();
}

class _ConnectSourcesScreenState extends ConsumerState<ConnectSourcesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(statusSourcesProvider.notifier).refresh();
    });
  }

  Future<void> _connect(StatusSource s) async {
    final out = await ref.read(statusSourcesProvider.notifier).connect(s);
    if (!mounted) return;
    if (out == ConnectOutcome.wrongFolder) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(tr('That folder doesn’t hold statuses')),
          content: Text(tr('Pick the .Statuses folder that Android opens for you.')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel'))),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                _connect(s);
              },
              child: Text(tr('Pick again')),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    final st = ref.watch(statusSourcesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: tr('Back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.start),
        ),
        title: Text(tr('Connect sources')),
      ),
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, 0, SsLayout.screenMargin, SsSpace.m),
            children: [
              Text(
                tr('Save Status shows statuses that WhatsApp already keeps on this phone. Pick each folder once and Android remembers your choice.'),
                style: SsText.body.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: SsSpace.m),
              for (final s in ref.watch(availableSourcesProvider)) ...[
                _SourceCardLarge(conn: st.of(s), onConnect: () => _connect(s)),
                const SizedBox(height: SsSpace.s),
              ],
              const SizedBox(height: SsSpace.xs),
              const _HowItWorks(),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.xs, SsLayout.screenMargin,
              SsSpace.xs + MediaQuery.of(context).padding.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: () => context.go(Routes.start), child: Text(tr('Continue'))),
            ),
            TextButton(
                onPressed: () => context.go(Routes.start), child: Text(tr('I’ll do this later'))),
          ]),
        ),
      ]),
    );
  }
}

class _SourceCardLarge extends ConsumerWidget {
  const _SourceCardLarge({required this.conn, required this.onConnect});
  final SourceConnection conn;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ss;
    final s = conn.source;
    final business = s == StatusSource.whatsappBusiness;
    final icon = business ? Icons.work_outline_rounded : Icons.chat_bubble_outline_rounded;

    String status;
    IconData statusIcon;
    Color statusColor;
    String? help;
    switch (conn.state) {
      case SourceState.connected:
        final n = ref.watch(visibleCountProvider(s));
        status = (n == 1 ? tr('Connected · 1 status') : tr('Connected · {n} statuses', {'n': n}));
        statusIcon = Icons.check_circle_outline_rounded;
        statusColor = c.primary700;
      case SourceState.notInstalled:
        status = business ? tr('Business isn’t installed') : tr('WhatsApp isn’t installed');
        statusIcon = Icons.block_rounded;
        statusColor = c.textSecondary;
        help = business
            ? tr('You can still browse statuses from WhatsApp.')
            : tr('Install WhatsApp and view some statuses, then come back.');
      case SourceState.revoked:
        status = tr('Access was turned off');
        statusIcon = Icons.lock_outline_rounded;
        statusColor = c.error;
        help = tr('Android removed folder access. Grant it again to keep browsing.');
      case SourceState.folderMissing:
        status = tr('Folder not found');
        statusIcon = Icons.folder_off_outlined;
        statusColor = c.error;
        help = tr('WhatsApp may have moved it after an update. Pick it again.');
      case SourceState.notConnected || SourceState.unknown:
        status = tr('Not connected');
        statusIcon = Icons.link_off_rounded;
        statusColor = c.textSecondary;
    }

    final connected = conn.state == SourceState.connected;
    return SsCard(
      highlight: connected,
      dashed: !connected,
      semanticLabel: '${s.label}. $status',
      padding: const EdgeInsets.all(SsSpace.m),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconChip(
            icon: icon,
            color: connected ? c.primary700 : c.textSecondary,
            background: connected ? c.surfaceSecondary : c.fill,
          ),
          const SizedBox(width: SsSpace.s),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.label, style: SsText.title.copyWith(color: c.textPrimary)),
              Row(children: [
                Icon(statusIcon, size: 15, color: statusColor),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(status, style: SsText.label.copyWith(color: statusColor, fontSize: 13)),
                ),
              ]),
            ]),
          ),
        ]),
        if (connected) ...[
          const SizedBox(height: SsSpace.s),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: SsSpace.s, vertical: 10),
            decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(8)),
            child: Row(children: [
              Icon(Icons.folder_outlined, size: 16, color: c.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  treePath(conn.treeUri),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: c.textSecondary),
                ),
              ),
            ]),
          ),
          const SizedBox(height: SsSpace.s),
          Row(children: [
            OutlinedButton(onPressed: onConnect, child: Text(tr('Change folder'))),
            const SizedBox(width: SsSpace.xs),
            TextButton(
              onPressed: () => ref.read(statusSourcesProvider.notifier).disconnect(s),
              child: Text(tr('Disconnect')),
            ),
          ]),
        ] else ...[
          if (help != null) ...[
            const SizedBox(height: SsSpace.xs),
            Text(help, style: SsText.bodyS.copyWith(color: c.textSecondary)),
          ],
          const SizedBox(height: SsSpace.s),
          if (conn.state == SourceState.notInstalled)
            OutlinedButton(
              onPressed: () => ref.read(statusSourcesProvider.notifier).refresh(),
              child: Text(tr('Check again')),
            )
          else
            FilledButton.icon(
              onPressed: onConnect,
              icon: const Icon(Icons.folder_outlined, size: 18),
              label: Text(switch (conn.state) {
                SourceState.revoked => tr('Grant again'),
                SourceState.folderMissing => tr('Select folder'),
                _ => tr('Grant access'),
              }),
            ),
        ],
      ]),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    Widget step(int n, List<InlineSpan> spans) => Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
              child: Text('$n', style: SsText.caption.copyWith(color: c.primary700, fontWeight: FontWeight.w700)),
            ),
            SizedBox(width: SsSpace.s),
            Expanded(
              child: Text.rich(TextSpan(style: SsText.body.copyWith(color: c.textPrimary), children: spans)),
            ),
          ]),
        );
    final b = TextStyle(fontWeight: FontWeight.w700);
    return Container(
      padding: EdgeInsets.all(SsSpace.m),
      decoration: BoxDecoration(color: c.surfaceSecondary, borderRadius: BorderRadius.circular(SsRadius.card)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('How folder access works'), style: SsText.label.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700)),
        SizedBox(height: 4),
        step(1, [TextSpan(text: tr('Tap ')), TextSpan(text: tr('Grant access'), style: b), TextSpan(text: tr('. Android opens its folder picker.'))]),
        step(2, [TextSpan(text: tr('The ')), TextSpan(text: '.Statuses', style: b), TextSpan(text: tr(' folder is already selected for you.'))]),
        step(3, [TextSpan(text: tr('Tap ')), TextSpan(text: tr('Use this folder'), style: b), TextSpan(text: tr(', then ')), TextSpan(text: tr('Allow'), style: b), TextSpan(text: '.')]),
      ]),
    );
  }
}
