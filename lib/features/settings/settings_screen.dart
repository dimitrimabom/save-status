import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/platform.dart';
import '../../app/router.dart';
import '../../app/theme/save_status_theme.dart';
import '../../app/theme/tokens.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/settings.dart';
import '../../core/services/status_service.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/ss_page.dart';
import '../info/info_screen.dart';
import '../../core/l10n/l10n.dart';

const appVersion = '1.0.1';
const appBuild = '2';

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.xl, SsLayout.screenMargin, SsSpace.xs),
        child: Semantics(
          header: true,
          child: Text(title, style: SsText.label.copyWith(color: c.primary700, fontWeight: FontWeight.w700)),
        ),
      ),
      ...children,
      Divider(height: SsSpace.xl, indent: SsLayout.screenMargin, endIndent: SsLayout.screenMargin, color: c.outline),
    ]);
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.chevron = true,
    this.switchValue,
    this.onSwitch,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool chevron;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitch;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.ss;
    final isSwitch = switchValue != null;
    // The whole row toggles the switch; the row is not a separate button around it.
    final tap = isSwitch ? () => onSwitch?.call(!switchValue!) : onTap;
    return Semantics(
      container: true,
      toggled: isSwitch ? switchValue : null,
      button: !isSwitch && onTap != null,
      label: [title, ?subtitle].join(', '),
      excludeSemantics: true,
      onTap: tap,
      child: InkWell(
        onTap: tap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SsLayout.screenMargin, vertical: SsSpace.s),
            child: Row(children: [
              Icon(icon, color: iconColor ?? c.textSecondary, size: 24),
              const SizedBox(width: SsSpace.m),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: SsText.body.copyWith(color: c.textPrimary)),
                  if (subtitle != null)
                    Text(subtitle!, style: SsText.bodyS.copyWith(color: c.textSecondary)),
                ]),
              ),
              if (isSwitch)
                ExcludeSemantics(child: Switch(value: switchValue!, onChanged: onSwitch))
              else ...[
                ?trailing,
                if (chevron) Icon(Icons.chevron_right_rounded, color: c.textSecondary),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.ss;
    final ios = isIosUi;
    final settings = ref.watch(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    final lib = ref.watch(libraryProvider).value ?? const <SavedItem>[];
    final used = lib.fold<int>(0, (a, b) => a + b.sizeBytes);
    final st = ref.watch(statusSourcesProvider);
    final avail = ref.watch(availableSourcesProvider);
    final hiddenCount = ref.watch(hiddenStatusListProvider).length;

    final themeLabel = switch (settings.themeMode) {
      ThemeMode.system => tr('Follow system'),
      ThemeMode.light => tr('Light'),
      ThemeMode.dark => tr('Dark'),
    };

    Widget connected(SourceConnection conn) {
      final ok = conn.isConnected;
      return Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(ok ? Icons.check_circle_outline_rounded : Icons.link_off_rounded,
            size: 16, color: ok ? c.primary700 : c.textSecondary),
        const SizedBox(width: 4),
        Text(ok ? tr('Connected') : tr('Off'),
            style: SsText.label.copyWith(color: ok ? c.primary700 : c.textSecondary, fontSize: 13)),
        const SizedBox(width: 4),
      ]);
    }

    return SsPage(
      title: tr('Settings'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: SsSpace.x2l),
        children: [
          _Section(tr('General'), [
            _Row(
              icon: Icons.language_rounded,
              title: tr('Language'),
              subtitle: _languageLabel(AppLanguage.parse(settings.language)),
              onTap: () => _pickLanguage(context, ref),
            ),
            _Row(
              icon: Icons.dark_mode_outlined,
              title: ios ? tr('Appearance') : tr('Theme'),
              subtitle: themeLabel,
              onTap: () => _pickTheme(context, ref),
            ),
            _Row(
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              subtitle: ios ? tr('Not used on iPhone') : tr('New statuses after each scan'),
              switchValue: ios ? false : settings.notifications,
              onSwitch: ios
                  ? null
                  : (v) async {
                      if (v) {
                        final ok = await ref.read(notificationServiceProvider).enable();
                        if (!ok && context.mounted) {
                          showInfoSnack(context, tr('Notifications are turned off for Save Status in system settings.'));
                          return;
                        }
                      }
                      ctl.setNotifications(v);
                    },
            ),
          ]),
          if (!ios)
            _Section('Sources', [
              if (avail.contains(StatusSource.whatsapp))
              _Row(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'WhatsApp',
                subtitle: (st.of(StatusSource.whatsapp).lastScanAt == null ? tr('.Statuses folder') : tr('.Statuses folder · scanned {when}', {'when': relativeTime(st.of(StatusSource.whatsapp).lastScanAt)})),
                chevron: false,
                trailing: connected(st.of(StatusSource.whatsapp)),
                iconColor: st.of(StatusSource.whatsapp).isConnected ? c.primary700 : null,
                onTap: () => context.push(Routes.connect),
              ),
              if (avail.contains(StatusSource.whatsappBusiness))
              _Row(
                icon: Icons.work_outline_rounded,
                title: 'WhatsApp Business',
                subtitle: st.of(StatusSource.whatsappBusiness).isConnected
                    ? tr('.Statuses folder')
                    : tr('Grant folder access to show Business statuses'),
                chevron: false,
                trailing: connected(st.of(StatusSource.whatsappBusiness)),
                onTap: () => context.push(Routes.connect),
              ),
              _Row(
                icon: Icons.visibility_off_outlined,
                title: tr('Hidden statuses'),
                subtitle: hiddenCount == 0
                    ? tr('None hidden')
                    : tr('{n} hidden · tap to restore', {'n': hiddenCount}),
                onTap: () => context.push(Routes.hidden),
              ),
              _Row(
                icon: Icons.refresh_rounded,
                title: tr('Live updates'),
                subtitle: tr('New statuses appear as soon as they arrive'),
                switchValue: settings.autoScan,
                onSwitch: ctl.setAutoScan,
              ),
            ])
          else
            _Section(tr('Import'), [
              _Row(
                icon: Icons.photo_library_outlined,
                title: tr('Photos access'),
                subtitle: tr('Limited · only the items you pick'),
                onTap: () => showInfoDialog(context, tr('Photos access'),
                    tr('Save Status only sees the photos and videos you choose. To change what it can add to your library, open Settings › Save Status › Photos.')),
              ),
              _Row(
                icon: Icons.ios_share_rounded,
                title: tr('Share extension'),
                subtitle: 'On',
                onTap: () => context.push(Routes.addStatuses),
              ),
              _Row(
                icon: Icons.folder_outlined,
                title: tr('Files'),
                subtitle: tr('Ask each time'),
                chevron: false,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.xxs, SsLayout.screenMargin, 0),
                child: Text(
                  tr('iPhone doesn’t let apps read WhatsApp’s storage. Statuses arrive only when you share or import them.'),
                  style: SsText.caption.copyWith(color: c.textSecondary),
                ),
              ),
            ]),
          _Section(tr('Data & privacy'), [
            _Row(
              icon: Icons.storage_rounded,
              title: tr('Storage'),
              subtitle: tr('{size} used by saved media', {'size': formatBytes(used)}),
              onTap: () => context.push(Routes.storage),
            ),
            _Row(
              icon: Icons.shield_outlined,
              title: tr('Privacy policy'),
              onTap: () => context.push(Routes.info, extra: InfoPages.privacy),
            ),
            _Row(
              icon: Icons.lock_outline_rounded,
              title: ios ? tr('On-device storage') : tr('Local storage'),
              subtitle: tr('Media never leaves this phone'),
              onTap: () => context.push(Routes.info, extra: InfoPages.local),
            ),
          ]),
          _Section('Application', [
            _Row(
              icon: Icons.info_outline_rounded,
              title: tr('About Save Status'),
              subtitle: tr('Version {v} ({b})', {'v': appVersion, 'b': appBuild}),
              onTap: () => context.push(Routes.info, extra: InfoPages.about),
            ),
            _Row(
              icon: Icons.help_outline_rounded,
              title: tr('Support'),
              subtitle: tr('Help center and contact'),
              onTap: () => context.push(Routes.info, extra: InfoPages.support),
            ),
            _Row(
              icon: Icons.star_outline_rounded,
              title: ios ? tr('Rate on the App Store') : tr('Rate the app'),
              subtitle: ios ? tr('Opens the App Store') : tr('Opens Google Play'),
              onTap: () => showInfoDialog(context, tr('Rate the app'),
                  tr('The store page will open here once Save Status is published.')),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(SsLayout.screenMargin, SsSpace.s, SsLayout.screenMargin, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const AltplusCredit(),
                const SizedBox(height: SsSpace.s),
                Text(
                  tr('Save Status is an independent app and is not affiliated with WhatsApp or Meta.'),
                  textAlign: TextAlign.center,
                  style: SsText.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTheme(BuildContext context, WidgetRef ref) async {
    final current = ref.read(settingsProvider).themeMode;
    final picked = await showModalBottomSheet<ThemeMode>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final (m, label) in [
            (ThemeMode.system, tr('Follow system')),
            (ThemeMode.light, tr('Light')),
            (ThemeMode.dark, tr('Dark')),
          ])
            ListTile(
              title: Text(label),
              trailing: m == current ? Icon(Icons.check_rounded, color: ctx.ss.primary700) : null,
              onTap: () => Navigator.pop(ctx, m),
            ),
        ]),
      ),
    );
    if (picked != null) ref.read(settingsProvider.notifier).setTheme(picked);
  }

  String _languageLabel(AppLanguage l) => switch (l) {
        AppLanguage.system => tr('System default'),
        AppLanguage.en => 'English',
        AppLanguage.fr => 'Français',
      };

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final current = AppLanguage.parse(ref.read(settingsProvider).language);
    final picked = await showModalBottomSheet<AppLanguage>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final l in AppLanguage.values)
            ListTile(
              title: Text(_languageLabel(l)),
              trailing: l == current ? Icon(Icons.check_rounded, color: ctx.ss.primary700) : null,
              onTap: () => Navigator.pop(ctx, l),
            ),
        ]),
      ),
    );
    if (picked != null) ref.read(settingsProvider.notifier).setLanguage(picked.name);
  }
}
