import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'branch_slider.dart';

/// Lets a horizontal drag that goes *past* the first or last page continue into the neighbouring
/// bottom tab: the next screen follows the finger, then settles (or springs back if the drag was
/// short). Status (All · WhatsApp · Business) and Downloads (All · Photos · Videos) thus feel like
/// one row of pages.
class EdgeSwipe extends StatefulWidget {
  const EdgeSwipe({super.key, required this.child, this.onPastEnd, this.onPastStart});

  final Widget child;

  /// Committed a drag beyond the last page (to the next tab). Should switch the tab.
  final VoidCallback? onPastEnd;

  /// Committed a drag beyond the first page (to the previous tab). Should switch the tab.
  final VoidCallback? onPastStart;

  @override
  State<EdgeSwipe> createState() => _EdgeSwipeState();
}

class _EdgeSwipeState extends State<EdgeSwipe> {
  double _overscroll = 0;

  bool _onScroll(ScrollNotification n) {
    // Only the page row's own horizontal scroll, not the vertical grids inside it.
    if (n.depth != 0 || n.metrics.axis != Axis.horizontal) return false;
    final pager = BranchSlider.maybeOf(context);
    if (n is ScrollStartNotification) {
      _overscroll = 0;
    } else if (n is OverscrollNotification && n.dragDetails != null) {
      // Same sign as the scroll direction: > 0 = pulling past the last page.
      _overscroll += n.overscroll;
      final wantsNext = _overscroll > 0 && widget.onPastEnd != null;
      final wantsPrev = _overscroll < 0 && widget.onPastStart != null;
      pager?.drag(wantsNext || wantsPrev ? _overscroll : 0);
    } else if (n is ScrollEndNotification) {
      final total = _overscroll;
      _overscroll = 0;
      if (total == 0 || pager == null) return false;
      final velocity = n.dragDetails?.primaryVelocity ?? 0;
      final target = pager.release(velocity);
      if (target != null) {
        (total > 0 ? widget.onPastEnd : widget.onPastStart)?.call();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(onNotification: _onScroll, child: widget.child);
}

/// Bumped when Downloads is entered by swiping forward from Status: it then opens on its first page.
class DownloadsRewindController extends Notifier<int> {
  @override
  int build() => 0;
  void rewind() => state++;
}

final downloadsRewindProvider =
    NotifierProvider<DownloadsRewindController, int>(DownloadsRewindController.new);
