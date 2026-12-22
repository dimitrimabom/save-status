import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../app/platform.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/actions.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/services/settings.dart';
import '../../core/services/status_service.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/media_widgets.dart';
import '../../core/l10n/l10n.dart';

/// Arguments passed through the router: the list the viewer was opened from, in its current
/// order and filter, and the tapped item.
class ViewerArgs {
  ViewerArgs({
    required this.entries,
    required this.index,
    String? backLabel,
  // ignore: prefer_initializing_formals
  }) : _backLabel = backLabel;
  final List<ViewerEntry> entries;
  final int index;
  final String? _backLabel;
  String get backLabel => _backLabel ?? tr('Back');
}

/// Always-dark media viewer (spec 01 §3.10). Photos: pinch 1–4×, double-tap, swipe, swipe down to
/// close. Tap toggles the controls.
class ViewerScreen extends ConsumerStatefulWidget {
  const ViewerScreen({super.key, required this.args});
  final ViewerArgs args;

  @override
  ConsumerState<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends ConsumerState<ViewerScreen> {
  late final PageController _pages = PageController(
    initialPage: widget.args.index,
  );
  late int _index = widget.args.index;
  bool _controls = true;
  bool _zoomed = false;

  /// Fingers currently down. Two or more = a pinch: paging and swipe-to-close must stand aside.
  int _pointers = 0;
  bool get _locked => _zoomed || _pointers >= 2;
  double _dragY = 0;

  List<ViewerEntry> get _entries => widget.args.entries;
  ViewerEntry get _entry => _entries[_index];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  SavedItem? _savedFor(ViewerEntry e, List<SavedItem> lib) {
    if (e.saved != null) {
      for (final i in lib) {
        if (i.id == e.saved!.id) return i;
      }
      return null;
    }
    final s = e.status;
    if (s != null) {
      final key = statusKey(s.name, s.sizeBytes);
      for (final i in lib) {
        if (i.sourceKey == key) return i;
      }
    }
    return null;
  }

  Future<void> _save() async {
    final lib = ref.read(libraryProvider).value ?? const [];
    final saved = _savedFor(_entry, lib);
    if (saved != null) {
      await showInfoDialog(
        context,
        tr('Already saved'),
        tr('This item is already in Downloads.'),
      );
      return;
    }
    if (_entry.status != null) {
      await saveStatuses(context, ref, [_entry.status!]);
    } else if (_entry.inbox != null) {
      await saveInbox(context, ref, [_entry.inbox!]);
    }
  }

  Future<void> _share() async {
    final libSvc = ref.read(libraryServiceProvider);
    final lib = ref.read(libraryProvider).value ?? const [];
    final saved = _savedFor(_entry, lib);
    try {
      if (saved != null) {
        await libSvc.share([saved]);
      } else if (_entry.status != null) {
        final s = _entry.status!;
        final dest = '${libSvc.root.path}/cache/share/${s.name}';
        await ref.read(platformBridgeProvider).copyTo(s.documentUri, dest);
        await libSvc.share([
          SavedItem(
            id: 'tmp',
            kind: s.kind,
            origin: s.source.origin,
            fileName: s.name,
            localPath: dest,
            sha1: '',
            sizeBytes: s.sizeBytes,
            savedAt: DateTime.now(),
          ),
        ]);
      }
    } catch (_) {
      if (mounted) showInfoSnack(context, tr('Couldn’t share this item'));
    }
  }

  Future<void> _delete(SavedItem saved) async {
    if (!await confirmDelete(context, 1)) return;
    await ref.read(libraryServiceProvider).delete(saved);
    if (!mounted) return;
    if (_entries.length <= 1) {
      context.pop();
    } else {
      context.pop();
    }
  }

  Future<void> _export(SavedItem saved) async {
    final ok = await ref.read(libraryServiceProvider).exportToGallery([saved]);
    if (!mounted) return;
    showInfoSnack(
      context,
      ok
          ? tr('Exported to your gallery')
          : tr('Allow Save Status to add to Photos in Settings.'),
    );
  }

  void _showInfo(SavedItem? saved) {
    final e = _entry;
    final rows = <(String, String)>[];
    if (saved != null) {
      rows
        ..add((tr('Name'), saved.fileName))
        ..add((tr('Size'), formatBytes(saved.sizeBytes)))
        ..add(('Type', saved.isVideo ? tr('Video') : 'Photo'));
      if (saved.width > 0) {
        rows.add(('Dimensions', '${saved.width} × ${saved.height}'));
      }
      if (saved.durationMs != null) {
        rows.add((tr('Duration'), formatDuration(saved.durationMs)));
      }
      rows
        ..add(('Source', originLabel(saved.origin)))
        ..add((tr('Date saved'), relativeTime(saved.savedAt)));
    } else if (e.status != null) {
      final s = e.status!;
      rows
        ..add((tr('Name'), s.name))
        ..add((tr('Size'), formatBytes(s.sizeBytes)))
        ..add(('Type', s.kind == MediaKind.video ? tr('Video') : 'Photo'))
        ..add(('Source', s.source.label))
        ..add((tr('Status date'), relativeTime(s.modifiedAt)));
    } else if (e.inbox != null) {
      rows
        ..add((tr('Name'), e.inbox!.name))
        ..add(('Source', tr('Shared to Save Status')));
    }
    final c = context.ss;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SsSpace.l,
            SsSpace.s,
            SsSpace.l,
            SsSpace.l,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('File information'),
                style: SsText.titleL.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: SsSpace.s),
              for (final (k, v) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 112,
                        child: Text(
                          k,
                          style: SsText.bodyS.copyWith(color: c.textSecondary),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          v,
                          style: SsText.bodyS.copyWith(color: c.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMore(SavedItem? saved) {
    final c = context.ss;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.info_outline_rounded, color: c.textSecondary),
              title: Text(tr('File information')),
              onTap: () {
                Navigator.pop(ctx);
                _showInfo(saved);
              },
            ),
            if (_entry.status != null)
              ListTile(
                leading: Icon(
                  Icons.visibility_off_outlined,
                  color: c.textSecondary,
                ),
                title: Text(tr('Hide this status')),
                subtitle: Text(
                  tr('Removes it from your lists. Nothing is deleted.'),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  hideStatuses(context, ref, [_entry.status!]);
                  context.pop();
                },
              ),
            if (saved != null)
              ListTile(
                leading: Icon(
                  Icons.photo_library_outlined,
                  color: c.textSecondary,
                ),
                title: Text(tr('Export to gallery')),
                onTap: () {
                  Navigator.pop(ctx);
                  _export(saved);
                },
              ),
            if (saved != null)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: c.error),
                title: Text(tr('Delete'), style: TextStyle(color: c.error)),
                onTap: () {
                  Navigator.pop(ctx);
                  _delete(saved);
                },
              ),
          ],
        ),
      ),
    );
  }

  String _title(ViewerEntry e, SavedItem? saved) {
    if (e.status != null) return e.status!.source.label;
    if (saved != null) return originLabel(saved.origin);
    return tr('Shared to Save Status');
  }

  IconData _titleIcon(ViewerEntry e, SavedItem? saved) {
    if (e.status != null) return originIcon(e.status!.source.origin);
    if (saved != null) return originIcon(saved.origin);
    return originIcon(MediaOrigin.shareSheet);
  }

  DateTime? _date(ViewerEntry e, SavedItem? saved) =>
      e.status?.modifiedAt ?? saved?.savedAt ?? e.saved?.savedAt;

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryProvider).value ?? const <SavedItem>[];
    final saved = _savedFor(_entry, lib);
    final ios = isIosUi;
    final media = MediaQuery.of(context);
    final fade = (1 - (_dragY.abs() / 300)).clamp(0.3, 1.0);

    return Scaffold(
      backgroundColor: ios
          ? SsViewerColors.iosBackground
          : SsViewerColors.background,
      body: Stack(
        children: [
          Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => setState(() => _pointers++),
            onPointerUp: (_) =>
                setState(() => _pointers = (_pointers - 1).clamp(0, 10)),
            onPointerCancel: (_) =>
                setState(() => _pointers = (_pointers - 1).clamp(0, 10)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _controls = !_controls),
              onVerticalDragUpdate: _locked
                  ? null
                  : (d) => setState(() => _dragY += d.delta.dy),
              onVerticalDragEnd: _locked
                  ? null
                  : (d) {
                      if (_dragY.abs() > 120 ||
                          d.primaryVelocity != null &&
                              d.primaryVelocity!.abs() > 900) {
                        context.pop();
                      } else {
                        setState(() => _dragY = 0);
                      }
                    },
              child: Opacity(
                opacity: fade,
                child: Transform.translate(
                  offset: Offset(0, _dragY),
                  child: PageView.builder(
                    controller: _pages,
                    physics: _locked
                        ? const NeverScrollableScrollPhysics()
                        : const PageScrollPhysics(),
                    itemCount: _entries.length,
                    onPageChanged: (i) => setState(() {
                      _index = i;
                      _zoomed = false;
                    }),
                    itemBuilder: (_, i) => _Page(
                      key: ValueKey(
                        '$i-${_entries[i].status?.documentUri ?? _entries[i].saved?.id ?? _entries[i].inbox?.path}',
                      ),
                      entry: _entries[i],
                      active: i == _index,
                      onZoomChanged: (z) {
                        if (i == _index && z != _zoomed) {
                          setState(() => _zoomed = z);
                        }
                      },
                      controlsVisible: _controls,
                      ios: ios,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Side arrows (Android, photos).
          if (!ios && _controls && !_entry.isVideo && _entries.length > 1) ...[
            if (_index > 0)
              Positioned(
                left: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _arrow(Icons.chevron_left_rounded, tr('Previous'), -1),
                ),
              ),
            if (_index < _entries.length - 1)
              Positioned(
                right: 12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _arrow(Icons.chevron_right_rounded, tr('Next'), 1),
                ),
              ),
          ],
          // First-use hint.
          if (_controls &&
              !_entry.isVideo &&
              !ref.watch(settingsProvider.select((x) => x.zoomHintShown)))
            Positioned(
              left: 0,
              right: 0,
              bottom: media.padding.bottom + 132,
              child: Center(child: _hint()),
            ),
          // Top bar.
          AnimatedPositioned(
            duration: SsMotion.selection,
            top: _controls ? 0 : -140,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                top: media.padding.top + 4,
                left: 4,
                right: 8,
                bottom: 12,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xCC000000), Color(0x00000000)],
                ),
              ),
              child: ios ? _iosTop(saved) : _androidTop(saved),
            ),
          ),
          // Bottom actions.
          AnimatedPositioned(
            duration: SsMotion.selection,
            bottom: _controls ? 0 : -260,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                bottom: media.padding.bottom + 12,
                top: 8,
              ),
              color: Colors.transparent,
              child: ios ? _iosBottom(saved) : _androidBottom(saved),
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrow(IconData icon, String label, int dir) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: () => _pages.animateToPage(
        _index + dir,
        duration: SsMotion.page,
        curve: SsMotion.standard,
      ),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.45),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white),
      ),
    ),
  );

  bool _hintTimer = false;

  Widget _hint() {
    if (!_hintTimer) {
      _hintTimer = true;
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) ref.read(settingsProvider.notifier).zoomHintSeen();
      });
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(SsRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.zoom_in_rounded, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            tr('Pinch to zoom'),
            style: SsText.caption.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ---- Android chrome -------------------------------------------------------------------------

  Widget _androidTop(SavedItem? saved) {
    final e = _entry;
    return Row(
      children: [
        IconButton(
          tooltip: tr('Back'),
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_titleIcon(e, saved), size: 14, color: Colors.white),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _title(e, saved),
                      overflow: TextOverflow.ellipsis,
                      style: SsText.label.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                tr('{when} · {i} of {total}', {'when': relativeTime(_date(e, saved)), 'i': _index + 1, 'total': _entries.length}),
                style: SsText.caption.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: tr('More'),
          icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
          onPressed: () => _showMore(saved),
        ),
      ],
    );
  }

  Widget _circleAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool filled = false,
    bool active = false,
  }) {
    return Semantics(
      button: true,
      label: label,
      // Only the round icon reacts (ripple, hover, focus); the caption is plain text.
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: filled
                  ? SsViewerColors.accent
                  : SsViewerColors.controlFill,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(
                    icon,
                    color: filled
                        ? const Color(0xFF06150D)
                        : (active ? SsViewerColors.accent : Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            ExcludeSemantics(
              child: Text(
                label,
                style: SsText.caption.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _androidBottom(SavedItem? saved) {
    final isSaved = saved != null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _circleAction(
          icon: isSaved ? Icons.check_rounded : Icons.download_rounded,
          label: isSaved ? tr('Saved') : tr('Save'),
          filled: true,
          onTap: _save,
        ),
        _circleAction(
          icon: Icons.ios_share_rounded,
          label: tr('Share'),
          onTap: _share,
        ),
        _circleAction(
          icon: Icons.more_vert_rounded,
          label: tr('More'),
          onTap: () => _showMore(saved),
        ),
      ],
    );
  }

  // ---- iOS chrome -----------------------------------------------------------------------------

  Widget _iosTop(SavedItem? saved) {
    final e = _entry;
    return Row(
      children: [
        TextButton.icon(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.chevron_left_rounded,
            color: Colors.white,
            size: 28,
          ),
          label: Text(
            widget.args.backLabel,
            style: SsText.body.copyWith(color: Colors.white),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                relativeTime(_date(e, saved)),
                style: SsText.label.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                _title(e, saved),
                style: SsText.caption.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(width: 88),
      ],
    );
  }

  Widget _iosBottom(SavedItem? saved) {
    final isSaved = saved != null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: tr('Share'),
          icon: const Icon(Icons.ios_share_rounded, color: Colors.white),
          onPressed: _share,
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: SsViewerColors.accent,
            foregroundColor: const Color(0xFF06150D),
            minimumSize: const Size(96, 44),
          ),
          onPressed: _save,
          child: Text(isSaved ? tr('Saved') : tr('Save')),
        ),
        IconButton(
          tooltip: tr('Info'),
          icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
          onPressed: () => _showInfo(saved),
        ),
        IconButton(
          tooltip: tr('Delete'),
          icon: Icon(
            Icons.delete_outline_rounded,
            color: saved != null ? Colors.white : Colors.white30,
          ),
          onPressed: saved == null ? null : () => _delete(saved),
        ),
      ],
    );
  }
}

/// One page of the viewer: a zoomable photo or a video with its own controls.
class _Page extends ConsumerStatefulWidget {
  const _Page({
    super.key,
    required this.entry,
    required this.active,
    required this.onZoomChanged,
    required this.controlsVisible,
    required this.ios,
  });

  final ViewerEntry entry;
  final bool active;
  final ValueChanged<bool> onZoomChanged;
  final bool controlsVisible;
  final bool ios;

  @override
  ConsumerState<_Page> createState() => _PageState();
}

class _PageState extends ConsumerState<_Page> {
  final _tc = TransformationController();
  Future<Uint8List?>? _bytes;
  VideoPlayerController? _video;
  bool _videoError = false;
  bool _zoomedIn = false;

  /// While the thumb is being dragged: the value shown, and whether to resume playing afterwards.
  double? _scrub;
  bool _resumeAfterScrub = false;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    if (e.isVideo) {
      _initVideo();
    } else if (e.status != null) {
      _bytes = ref
          .read(platformBridgeProvider)
          .readBytes(e.status!.documentUri);
    }
    _tc.addListener(() {
      final z = _tc.value.getMaxScaleOnAxis() > 1.02;
      if (z != _zoomedIn && mounted) setState(() => _zoomedIn = z);
      widget.onZoomChanged(z);
    });
  }

  Future<void> _initVideo() async {
    final e = widget.entry;
    try {
      final VideoPlayerController c;
      if (e.status != null) {
        c = VideoPlayerController.contentUri(Uri.parse(e.status!.documentUri));
      } else if (e.saved != null) {
        c = VideoPlayerController.file(File(e.saved!.localPath));
      } else {
        c = VideoPlayerController.file(File(e.inbox!.path));
      }
      _video = c;
      await c.initialize();
      await c.setLooping(true); // statuses are short clips: loop them
      c.addListener(() {
        if (mounted) setState(() {});
      });
      if (widget.active) c.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _videoError = true);
    }
  }

  @override
  void didUpdateWidget(covariant _Page old) {
    super.didUpdateWidget(old);
    if (old.active && !widget.active) {
      _video?.pause();
      _tc.value = Matrix4.identity();
    } else if (!old.active && widget.active) {
      // Already loaded as a neighbour page. Otherwise _initVideo starts it once it is ready.
      final v = _video;
      if (v != null && v.value.isInitialized) v.play();
    }
  }

  @override
  void dispose() {
    _video?.dispose();
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    if (e.isVideo) return _videoView(context);
    final media = MediaQuery.of(context);
    return Center(
      // Pinch to zoom (1×–5×); drag to pan once zoomed. Single-finger swipes at 1× go to the pager:
      // the endless drag slop stops the zoom area from grabbing a fast flick (pinch is unaffected).
      child: MediaQuery(
        data: _zoomedIn
            ? media
            : media.copyWith(
                gestureSettings: const DeviceGestureSettings(touchSlop: double.infinity)),
        child: InteractiveViewer(
          transformationController: _tc,
          minScale: 1,
          maxScale: 5,
          panEnabled: _zoomedIn,
          child: Center(child: _photo()),
        ),
      ),
    );
  }

  Widget _photo() {
    final e = widget.entry;
    if (e.saved != null) {
      return Image.file(
        File(e.saved!.localPath),
        fit: BoxFit.contain,
        errorBuilder: _broken,
      );
    }
    if (e.inbox != null) {
      return Image.file(
        File(e.inbox!.path),
        fit: BoxFit.contain,
        errorBuilder: _broken,
      );
    }
    return FutureBuilder<Uint8List?>(
      future: _bytes,
      builder: (_, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const CircularProgressIndicator(color: Colors.white54);
        }
        final b = snap.data;
        if (b == null) return _broken(context, null, null);
        return Image.memory(b, fit: BoxFit.contain, errorBuilder: _broken);
      },
    );
  }

  Widget _broken(BuildContext context, Object? error, StackTrace? stack) =>
      Icon(
        Icons.broken_image_outlined,
        color: Colors.white38,
        size: 56,
        semanticLabel: tr('This media can’t be shown'),
      );

  Widget _videoView(BuildContext context) {
    final v = _video;
    if (_videoError) return Center(child: _broken(context, null, null));
    if (v == null || !v.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white54),
      );
    }
    final pos = _scrub != null
        ? Duration(milliseconds: _scrub!.round())
        : v.value.position;
    final dur = v.value.duration;
    final playing = v.value.isPlaying;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: v.value.aspectRatio,
            child: VideoPlayer(v),
          ),
        ),
        if (widget.controlsVisible) ...[
          Semantics(
            button: true,
            label: playing ? 'Pause' : tr('Play'),
            child: GestureDetector(
              onTap: () async {
                if (playing) {
                  await v.pause();
                  return;
                }
                // After the end, Play starts again from the top.
                final end =
                    v.value.duration - const Duration(milliseconds: 200);
                if (v.value.position >= end) await v.seekTo(Duration.zero);
                await v.play();
              },
              child: Container(
                width: widget.ios ? 64 : 72,
                height: widget.ios ? 64 : 72,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: bottomInset + 130,
            child: Column(
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    activeTrackColor: Colors.white,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: Colors.white,
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    min: 0,
                    max: dur.inMilliseconds.toDouble().clamp(
                      1,
                      double.infinity,
                    ),
                    value: pos.inMilliseconds.toDouble().clamp(
                      0,
                      dur.inMilliseconds.toDouble(),
                    ),
                    // Seek once, when the finger lifts: seeking on every move floods the decoder
                    // and the video freezes. Playback pauses while scrubbing, then resumes.
                    onChangeStart: (_) {
                      _resumeAfterScrub = v.value.isPlaying;
                      if (_resumeAfterScrub) v.pause();
                    },
                    onChanged: (x) => setState(() => _scrub = x),
                    onChangeEnd: (x) async {
                      await v.seekTo(Duration(milliseconds: x.round()));
                      if (mounted) setState(() => _scrub = null);
                      if (_resumeAfterScrub) await v.play();
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatDuration(pos.inMilliseconds),
                      style: SsText.caption.copyWith(color: Colors.white70),
                    ),
                    Text(
                      widget.ios
                          ? '-${formatDuration((dur - pos).inMilliseconds)}'
                          : formatDuration(dur.inMilliseconds),
                      style: SsText.caption.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
