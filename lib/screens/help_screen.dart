import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants.dart';
import '../l10n/l10n.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HelpSection(Icons.wifi, l10n.helpConnectTitle, l10n.helpConnectBody),
          _HelpSection(Icons.photo_library_outlined, l10n.demoMode, l10n.helpDemoBody),
          _HelpSection(Icons.download_outlined, l10n.downloadFiles, l10n.helpDownloadBody),
          _HelpSection(Icons.help_outline, l10n.helpTroubleshootTitle, l10n.helpTroubleshootBody),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpSection extends StatelessWidget {
  const _HelpSection(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Card(
    child: ExpansionTile(
      leading: Icon(icon),
      title: Text(title),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(body),
          ),
        ),
      ],
    ),
  );
}

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late final Future<String> _policy = rootBundle.loadString('docs/privacy.md');

  Future<void> _openOnline() async {
    try {
      final opened = await launchUrl(
        Uri.parse(privacyPolicyUrl),
        mode: LaunchMode.externalApplication,
      );
      if (opened) return;
    } catch (_) {
      // The bundled policy remains available when the browser cannot open.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.helpLinkFailed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy)),
      body: FutureBuilder<String>(
        future: _policy,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.helpLinkFailed));
          }
          final policy = snapshot.data;
          if (policy == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final paragraphs = policy.trim().split(RegExp(r'\r?\n\s*\r?\n'));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.helpPolicyEnglish),
              const SizedBox(height: 12),
              for (final paragraph in paragraphs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SelectableText(
                    paragraph.replaceFirst(RegExp(r'^(#{1,2}|>) '), '')
                        .replaceAll('**', '').replaceAll('`', ''),
                    style: paragraph.startsWith('#')
                        ? Theme.of(context).textTheme.titleLarge
                        : Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: OutlinedButton.icon(
            onPressed: _openOnline,
            icon: const Icon(Icons.open_in_new),
            label: Text(l10n.helpOnlinePolicy),
          ),
        ),
      ),
    );
  }
}
