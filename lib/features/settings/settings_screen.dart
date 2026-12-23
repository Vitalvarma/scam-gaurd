import 'package:flutter/material.dart';

import '../../core/theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'Privacy & settings',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            Text(
              'What this build can do',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            SizedBox(height: 8),
            Text(
              'This is a local prototype. The status below describes what is '
              'implemented; it is not a set of configuration switches.',
              style: TextStyle(color: AppTheme.muted, height: 1.5),
            ),
            SizedBox(height: 20),
            _Info(title: 'Transcript analysis', value: 'On-device phrase matching'),
            _Info(title: 'Speech recognition', value: 'Not connected'),
            _Info(title: 'Validated scam model', value: 'Not available'),
            _Info(title: 'Audio upload', value: 'Not implemented'),
            _Info(title: 'Contact storage', value: 'Local, not encrypted'),
            _Info(title: 'Saved scan history', value: 'Not implemented'),
            _Info(title: 'Automatic family alerts', value: 'Not implemented'),
            SizedBox(height: 18),
            Text(
              'Do not share OTPs, PINs, passwords, or remote-access codes with '
              'callers. If a call seems suspicious, hang up and contact the '
              'organization using a number you verified independently. Phrase '
              'matching is not proof that a call is safe or fraudulent.',
              style: TextStyle(color: AppTheme.muted, height: 1.5),
            ),
          ],
        ),
      );
}

class _Info extends StatelessWidget {
  const _Info({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(color: AppTheme.muted, fontSize: 12),
        ),
      );
}
