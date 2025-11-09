import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';

class HelpInfoScreen extends StatelessWidget {
  static const route = '/help';
  const HelpInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final email = loc.translate('support_email');

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('help_title')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.translate('help_title'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(loc.translate('contact_support')),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => launchUrl(Uri.parse('mailto:$email')),
              child: Text(
                email,
                style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
              ),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                final Uri mail = Uri(
                  scheme: 'mailto',
                  path: email,
                  query: Uri.encodeFull('subject=${loc.translate('send_feedback')}'),
                );
                await launchUrl(mail);
              },
              child: Text(loc.translate('send_feedback')),
            ),
          ],
        ),
      ),
    );
  }
}