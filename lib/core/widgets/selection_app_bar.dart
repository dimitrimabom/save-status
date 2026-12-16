import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../l10n/l10n.dart';

/// The one app bar shown while selecting media, on Status and Downloads alike:
/// close (✕) on the left, "N selected" as title, "Select all" / "Clear" on the right.
class SelectionAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SelectionAppBar({
    super.key,
    required this.count,
    required this.allSelected,
    required this.onCancel,
    required this.onToggleAll,
  });

  final int count;
  final bool allSelected;
  final VoidCallback onCancel;
  final VoidCallback onToggleAll;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
        leading: IconButton(
          tooltip: tr('Cancel selection'),
          icon: const Icon(Icons.close_rounded),
          onPressed: onCancel,
        ),
        title: Text(selectedLabel(count)),
        actions: [
          TextButton(onPressed: onToggleAll, child: Text(allSelected ? tr('Clear') : tr('Select all'))),
          const SizedBox(width: SsSpace.xs),
        ],
      );
}
