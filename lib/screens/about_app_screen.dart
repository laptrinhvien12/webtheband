import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class AboutAppScreen extends StatelessWidget {
  static const route = '/about';
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('about_title')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.translate('about_title'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(loc.translate('about_description')),
            const SizedBox(height: 12),
            Text(loc.translate('version')),
            const SizedBox(height: 8),
            Text(loc.translate('author')),
          ],
        ),
      ),
    );
  }
}