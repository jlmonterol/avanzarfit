import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/app_info.dart';
import '../../../l10n/app_localizations.dart';

/// Acerca de: quién hace la app, cómo contactarlo y qué versión es.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMMd(lang).format(AppInfo.versionDate);

    Future<void> copy(String text) async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.aboutCopied(text))));
      }
    }

    Widget row(String key, IconData icon, String label, String value, {bool copyable = false}) => ListTile(
          key: Key('about.$key'),
          leading: Icon(icon),
          title: Text(label, style: theme.textTheme.bodySmall),
          subtitle: Text(value, style: theme.textTheme.bodyLarge),
          trailing: copyable
              ? IconButton(
                  key: Key('about.$key.copy'),
                  tooltip: l.aboutCopy,
                  icon: const Icon(Icons.copy),
                  onPressed: () => copy(value),
                )
              : null,
          onTap: copyable ? () => copy(value) : null,
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsAbout)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Image.asset('assets/images/icon_256.png', width: 128, height: 128),
                  const SizedBox(height: 12),
                  Text(AppInfo.name, style: theme.textTheme.headlineMedium),
                  Text(l.aboutVersionLine(AppInfo.version, date),
                      key: const Key('about.version'), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  Card(
                    key: const Key('about.message'),
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.format_quote, color: theme.colorScheme.onPrimaryContainer),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(l.aboutMessageTitle,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text.rich(
                              TextSpan(children: [
                                // Lo que va entre ** se muestra en negrita.
                                for (final (i, part) in l.aboutMessage.split('**').indexed)
                                  TextSpan(
                                      text: part,
                                      style: i.isOdd ? const TextStyle(fontWeight: FontWeight.bold) : null),
                              ]),
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: theme.colorScheme.onPrimaryContainer, height: 1.5)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        row('developer', Icons.person_outline, l.aboutDeveloper, AppInfo.developer),
                        row('email', Icons.mail_outline, l.aboutEmail, AppInfo.email, copyable: true),
                        row('location', Icons.place_outlined, l.aboutLocation, AppInfo.location),
                        row('repository', Icons.code, l.aboutRepository, AppInfo.repository,
                            copyable: true),
                        row('version', Icons.info_outline, l.aboutVersion, AppInfo.version),
                        row('date', Icons.event_outlined, l.aboutVersionDate, date),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    key: const Key('about.privacy'),
                    icon: const Icon(Icons.privacy_tip_outlined),
                    label: Text(l.aboutPrivacy),
                    onPressed: () => context.push(Routes.privacy),
                  ),
                  TextButton.icon(
                    key: const Key('about.licenses'),
                    icon: const Icon(Icons.description_outlined),
                    label: Text(l.aboutLicenses),
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: AppInfo.name,
                      applicationVersion: AppInfo.version,
                      applicationIcon: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Image.asset('assets/images/icon_256.png', width: 64, height: 64),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
