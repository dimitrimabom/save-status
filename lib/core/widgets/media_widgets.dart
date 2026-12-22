import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../models/models.dart';
import '../services/status_service.dart';
import '../l10n/l10n.dart';

/// Tinted tile with an image glyph: the media has no thumbnail, or it can't be read.
class MediaPlaceholder extends StatelessWidget {
  const MediaPlaceholder({super.key, this.index = 0});
  final int index;

  @override
  Widget build(BuildContext context) {
    final tones = SsBrandColors.mediaPlaceholderTones;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tone = tones[index % tones.length];
    return ColoredBox(
      // Same hues in dark mode, dimmed so the tiles do not glare on the black background.
      color: dark ? Color.alphaBlend(Colors.black.withValues(alpha: 0.74), tone) : tone,
      child: Center(
        child: Icon(Icons.landscape_rounded,
            size: 34, color: (dark ? Colors.white : Colors.black).withValues(alpha: 0.18)),
      ),
    );
  }
}

/// Plain tile shown while a thumbnail loads: same colour as the skeleton, so nothing flashes.
class MediaLoading extends StatelessWidget {
  const MediaLoading({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(color: context.ss.surfaceSecondary);
}

/// A thumbnail file: plain tile until it is decoded, then a short fade (none if already decoded).
class _ThumbFile extends StatelessWidget {
  const _ThumbFile({required this.path, required this.index, this.cacheWidth = 400});
  final String path;
  final int index;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) => Image.file(
        File(path),
        fit: BoxFit.cover,
        gaplessPlayback: true,
        cacheWidth: cacheWidth,
        frameBuilder: (context, child, frame, sync) {
          if (sync) return child;
          return Stack(fit: StackFit.expand, children: [
            const MediaLoading(),
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: MediaQuery.of(context).disableAnimations
                  ? Duration.zero
                  : SsMotion.selection,
              child: child,
            ),
          ]);
        },
        errorBuilder: (_, _, _) => MediaPlaceholder(index: index),
      );
}

class _Badge extends StatelessWidget {
  const _Badge({required this.child, this.color});
  final Widget child;
  final Color? color;
  static const double size = 24;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color ?? Colors.white, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: child,
      );
}

/// Round white badge with the source glyph (top-left of a status tile).
class SourceBadge extends StatelessWidget {
  const SourceBadge({super.key, required this.icon, this.semantics});
  final IconData icon;
  final String? semantics;

  @override
  Widget build(BuildContext context) => Semantics(
        label: semantics,
        child: _Badge(child: Icon(icon, size: 14, color: const Color(0xFF14201A))),
      );
}

IconData originIcon(MediaOrigin o) => switch (o) {
      MediaOrigin.whatsapp => Icons.chat_bubble_outline_rounded,
      MediaOrigin.whatsappBusiness => Icons.work_outline_rounded,
      MediaOrigin.photos => Icons.photo_outlined,
      MediaOrigin.files => Icons.insert_drive_file_outlined,
      MediaOrigin.shareSheet => Icons.move_to_inbox_outlined,
    };

String originLabel(MediaOrigin o) => switch (o) {
      MediaOrigin.whatsapp => 'WhatsApp',
      MediaOrigin.whatsappBusiness => 'WhatsApp Business',
      MediaOrigin.photos => 'Photos',
      MediaOrigin.files => tr('Files'),
      MediaOrigin.shareSheet => tr('Share sheet'),
    };

class DurationPill extends StatelessWidget {
  const DurationPill({super.key, required this.ms});
  final int? ms;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(SsRadius.full),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.play_arrow_rounded, size: 12, color: Colors.white),
          if (ms != null) ...[
            const SizedBox(width: 2),
            Text(formatDuration(ms),
                style: SsText.caption.copyWith(color: Colors.white, fontSize: 11)),
          ],
        ]),
      );
}

/// A grid tile: image + overlays + selection. Every overlay is optional.
class MediaTile extends StatelessWidget {
  const MediaTile({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.topLeft,
    this.topRight,
    this.bottomLeft,
    this.bottomRight,
    this.selectionMode = false,
    this.selected = false,
    this.onTap,
    this.onLongPress,
    this.radius = 8,
  });

  final Widget image;
  final String semanticLabel;
  final Widget? topLeft;
  final Widget? topRight;
  final Widget? bottomLeft;
  final Widget? bottomRight;
  final bool selectionMode;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Semantics(
      label: semanticLabel,
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(fit: StackFit.expand, children: [
            image,
            if (topLeft != null) Positioned(top: 6, left: 6, child: topLeft!),
            if (topRight != null && !selectionMode) Positioned(top: 6, right: 6, child: topRight!),
            if (bottomLeft != null) Positioned(bottom: 6, left: 6, child: bottomLeft!),
            if (bottomRight != null && !selectionMode)
              Positioned(bottom: 6, right: 6, child: bottomRight!),
            if (selectionMode) ...[
              if (selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: c.primary700, width: 3),
                      borderRadius: BorderRadius.circular(radius),
                    ),
                  ),
                ),
              Positioned(
                top: 6,
                right: 6,
                child: AnimatedContainer(
                  duration: SsMotion.selection,
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: selected ? c.primary700 : Colors.black.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: selected
                      ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                      : null,
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

/// Small green "saved" badge with a download glyph (top-right of a detected status).
class DownloadedBadge extends StatelessWidget {
  const DownloadedBadge({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
        label: tr('Already saved'),
        child: const _Badge(
          color: SsBrandColors.savedBadge,
          child: Icon(Icons.download_rounded, size: 14, color: Colors.white),
        ),
      );
}


/// Round quick-save button on Home status tiles.
class QuickSaveButton extends StatelessWidget {
  const QuickSaveButton({super.key, required this.onPressed, this.size = 40});
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: tr('Save'),
        child: GestureDetector(
          onTap: onPressed,
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(Icons.download_rounded, size: 20, color: context.ss.primary700),
          ),
        ),
      );
}

/// Detected status thumbnail (generated natively, cached on disk).
class StatusImage extends ConsumerWidget {
  const StatusImage({super.key, required this.status, this.index = 0});
  final DetectedStatus status;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meta = ref.watch(statusMetaProvider((
      uri: status.documentUri,
      video: status.kind == MediaKind.video,
      modified: status.modifiedAt.millisecondsSinceEpoch,
    )));
    // Also true while thumbnails are rebuilt after "Clear cache": the old file is gone by then.
    if (meta.isLoading) return const MediaLoading();
    final path = meta.value?.thumbnailPath;
    if (path == null) return MediaPlaceholder(index: index);
    return _ThumbFile(path: path, index: index);
  }
}

/// Duration of a detected video, read lazily next to its thumbnail.
class StatusDuration extends ConsumerWidget {
  const StatusDuration({super.key, required this.status});
  final DetectedStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (status.kind != MediaKind.video) return const SizedBox.shrink();
    final meta = ref.watch(statusMetaProvider((
      uri: status.documentUri,
      video: true,
      modified: status.modifiedAt.millisecondsSinceEpoch,
    )));
    return DurationPill(ms: meta.value?.durationMs);
  }
}

/// Saved copy: the file itself for photos, a cached frame for videos.
class SavedImage extends StatelessWidget {
  const SavedImage({super.key, required this.item, this.index = 0, this.cacheWidth = 400});
  final SavedItem item;
  final int index;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final path = item.isVideo ? item.thumbnailPath : item.localPath;
    if (path == null) return MediaPlaceholder(index: index);
    return _ThumbFile(path: path, index: index, cacheWidth: cacheWidth);
  }
}

class InboxImage extends StatelessWidget {
  const InboxImage({super.key, required this.item, this.index = 0});
  final InboxItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (item.kind == MediaKind.video) return MediaPlaceholder(index: index);
    return _ThumbFile(path: item.path, index: index);
  }
}

/// Skeleton tiles shown while a scan or import is running (state 7).
class SkeletonGrid extends StatefulWidget {
  const SkeletonGrid(
      {super.key, this.columns = 3, this.gap = 4, this.count = 12, this.padding});
  final int columns;
  final double gap;
  final int count;

  /// Give the real grid's padding so tiles do not move when the media arrives.
  final EdgeInsets? padding;

  @override
  State<SkeletonGrid> createState() => _SkeletonGridState();
}

class _SkeletonGridState extends State<SkeletonGrid> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: SsMotion.skeletonPulse)..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    final reduce = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: tr('Looking for statuses…'),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: widget.padding ?? EdgeInsets.all(widget.gap + 12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: widget.columns,
          mainAxisSpacing: widget.gap,
          crossAxisSpacing: widget.gap,
          childAspectRatio: SsLayout.mediaTileAspect,
        ),
        itemCount: widget.count,
        itemBuilder: (_, i) => AnimatedBuilder(
          animation: _c,
          builder: (_, _) => Opacity(
            opacity: reduce ? 0.7 : 0.45 + 0.4 * _c.value,
            child: Container(
              decoration: BoxDecoration(
                color: c.surfaceSecondary,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
