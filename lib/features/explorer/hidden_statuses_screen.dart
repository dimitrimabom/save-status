import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/models/models.dart';
import '../../core/services/hidden_statuses.dart';
import '../../core/services/status_service.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/media_widgets.dart';
import '../../core/widgets/state_view.dart';
import '../../core/l10n/l10n.dart';

/// Lists the statuses the user hid and lets them bring them back, one by one or all at once.
class HiddenStatusesScreen extends ConsumerStatefulWidget {
  const HiddenStatusesScreen({super.key});

  @override
  ConsumerState<HiddenStatusesScreen> createState() =>
      _HiddenStatusesScreenState();
}

class _HiddenStatusesScreenState extends ConsumerState<HiddenStatusesScreen> {
  final Set<String> _selected = {};

  String _key(DetectedStatus s) => statusKey(s.name, s.sizeBytes);

  void _restore(List<String> keys, {required String message}) {
    ref.read(hiddenStatusesProvider.notifier).unhide(keys);
    setState(_selected.clear);
    showInfoSnack(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    final items = ref.watch(hiddenStatusListProvider);
    final cols = SsLayout.gridColumns(MediaQuery.of(context).size.width);
    final margin = SsLayout.margin(MediaQuery.of(context).size.width);
    final selecting = _selected.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          selecting ? selectedLabel(_selected.length) : tr('Hidden statuses'),
        ),
        actions: [
          if (items.isNotEmpty && !selecting)
            TextButton(
              onPressed: () => _restore(
                [for (final s in items) _key(s)],
                message:
                    items.length == 1 ? tr('Restored 1 status') : tr('Restored {n} statuses', {'n': items.length}),
              ),
              child: Text(tr('Restore all')),
            ),
          if (selecting)
            TextButton(
              onPressed: () => _restore(
                _selected.toList(),
                message:
                    _selected.length == 1 ? tr('Restored 1 status') : tr('Restored {n} statuses', {'n': _selected.length}),
              ),
              child: Text(tr('Restore')),
            ),
          const SizedBox(width: SsSpace.xs),
        ],
      ),
      body: items.isEmpty
          ? StateView(
              icon: Icons.visibility_outlined,
              tone: StateTone.neutral,
              title: tr('Nothing hidden'),
              message: tr('Press and hold a status, then choose the eye icon to hide it from your list.'),
            )
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    margin,
                    SsSpace.xs,
                    margin,
                    SsSpace.xs,
                  ),
                  child: Text(
                    tr('Tap statuses to select them, then Restore. Hidden statuses are only removed from this app’s lists: they stay in WhatsApp until it expires them (about 24 hours).'),
                    style: SsText.bodyS.copyWith(color: c.textSecondary),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.fromLTRB(
                      margin,
                      0,
                      margin,
                      SsSpace.x2l,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: SsLayout.gridGapAndroid,
                      crossAxisSpacing: SsLayout.gridGapAndroid,
                      childAspectRatio: SsLayout.mediaTileAspect,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final s = items[i];
                      final k = _key(s);
                      void toggle() => setState(() {
                        if (!_selected.remove(k)) _selected.add(k);
                      });
                      return MediaTile(
                        semanticLabel:
                            tr('Hidden {source} {kind}', {'source': s.source.label, 'kind': s.kind == MediaKind.video ? tr('video') : tr('photo')}),
                        image: StatusImage(status: s, index: i),
                        selectionMode: selecting,
                        selected: _selected.contains(k),
                        onTap: toggle,
                        onLongPress: toggle,
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
