import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/connection_history.dart';

class QrScanScreen extends StatefulWidget {
  final String? initialSsid;
  final String? initialPassword;

  const QrScanScreen({super.key, this.initialSsid, this.initialPassword});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final _ssid = TextEditingController();
  final _password = TextEditingController();
  List<SavedConnection> _history = [];
  String _status = '';

  @override
  void initState() {
    super.initState();
    _ssid.text = widget.initialSsid ?? '';
    _password.text = widget.initialPassword ?? '';
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final history = await ConnectionHistory.load();
    if (mounted) setState(() => _history = history);
  }

  Future<void> _showInstructions() async {
    final ssid = _ssid.text.trim();
    if (ssid.isEmpty) return;

    setState(() {
      _status = context.l10n.connectInstructions(ssid);
    });
  }

  @override
  void dispose() {
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.connectCamera)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(context.l10n.browserWifiExplanation),
          if (_history.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              context.l10n.savedCameras,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            ..._history.map(
              (item) => ListTile(
                leading: const Icon(Icons.wifi),
                title: Text(item.ssid),
                subtitle: Text(item.lastConnectedStr),
                onTap: () {
                  _ssid.text = item.ssid;
                  _password.text = item.password;
                },
              ),
            ),
          ],
          const SizedBox(height: 20),
          TextField(
            controller: _ssid,
            decoration: const InputDecoration(labelText: 'SSID'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: InputDecoration(labelText: context.l10n.password),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _showInstructions,
            child: Text(context.l10n.showInstructions),
          ),
          if (_status.isNotEmpty) ...[
            const SizedBox(height: 20),
            SelectableText(_status, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.done),
            ),
          ],
        ],
      ),
    );
  }
}
