import 'package:flutter/material.dart';

import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../l10n/l10n.dart';

abstract final class BrandAssets {
  static const mark = 'assets/brand/save-status-mark-512.png';
  static const markOnDark = 'assets/brand/save-status-mark-on-dark-512.png';
  static const altplus = 'assets/altplus/altplus-logo.png';
  static const altplusOnDark = 'assets/altplus/altplus-logo-on-dark.png';
}

class SaveStatusMark extends StatelessWidget {
  const SaveStatusMark({super.key, required this.size, this.onDark});

  final double size;

  /// Defaults to the current theme brightness.
  final bool? onDark;

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      dark ? BrandAssets.markOnDark : BrandAssets.mark,
      width: size,
      height: size,
      semanticLabel: tr('Save Status logo'),
    );
  }
}

class SaveStatusWordmarkHeader extends StatelessWidget {
  const SaveStatusWordmarkHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SaveStatusMark(size: 24),
        const SizedBox(width: SsSpace.s),
        Text('Save Status', style: SsText.wordmark.copyWith(color: context.ss.textPrimary)),
      ],
    );
  }
}

class AltplusCredit extends StatelessWidget {
  const AltplusCredit({super.key, this.onDark, this.stacked = false});

  final bool? onDark;

  /// "Developed by" above the logo instead of beside it.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: tr('Developed by Altplus'),
      excludeSemantics: true,
      child: Flex(
        direction: stacked ? Axis.vertical : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            tr('Developed by'),
            style: ssStyle(SsFonts.ui, FontWeight.w500, 12, 16,
                letterSpacing: 12 * 0.04,
                color: dark ? SsBrandColors.splashSubtle : context.ss.textSecondary),
          ),
          const SizedBox.square(dimension: SsSpace.xs),
          Image.asset(dark ? BrandAssets.altplusOnDark : BrandAssets.altplus,
              height: stacked ? 20 : 22),
        ],
      ),
    );
  }
}
