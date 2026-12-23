import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/privacy_policy.dart';

/// Política de privacidad en el idioma de la app.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final body = theme.textTheme.bodyLarge?.copyWith(height: 1.5);

    Widget text(String line, TextStyle? style) => Text.rich(
          TextSpan(children: [
            for (final (i, part) in line.split('**').indexed)
              TextSpan(text: part, style: i.isOdd ? const TextStyle(fontWeight: FontWeight.bold) : null),
          ]),
          style: style,
        );

    Widget block(String line) {
      if (line.startsWith('## ')) {
        return Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Semantics(
            header: true,
            child: text(line.substring(3), theme.textTheme.titleMedium?.copyWith(color: colors.primary)),
          ),
        );
      }
      if (line.startsWith('> ')) {
        return Card(
          margin: const EdgeInsets.only(top: 16),
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: text(line.substring(2), body?.copyWith(color: colors.onPrimaryContainer)),
          ),
        );
      }
      if (line.startsWith('- ')) {
        return Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('•  ', style: body),
              Expanded(child: text(line.substring(2), body)),
            ],
          ),
        );
      }
      return Padding(padding: const EdgeInsets.only(bottom: 8), child: text(line, body));
    }

    final lines = const LineSplitter().convert(privacyPolicy(Localizations.localeOf(context).languageCode).trim());
    return Scaffold(
      appBar: AppBar(title: Text(l.aboutPrivacy)),
      body: SelectionArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final line in lines) block(line)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
