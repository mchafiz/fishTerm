import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../credentials/credential_provider.dart';
import 'host.dart';
import 'host_provider.dart';

class AddEditHostScreen extends ConsumerStatefulWidget {
  final Host? existing;
  const AddEditHostScreen({super.key, this.existing});

  @override
  ConsumerState<AddEditHostScreen> createState() => _State();
}

class _State extends ConsumerState<AddEditHostScreen> {
  late final _aliasCtrl = TextEditingController(text: widget.existing?.alias);
  late final _hostCtrl = TextEditingController(text: widget.existing?.hostname);
  late final _portCtrl =
      TextEditingController(text: (widget.existing?.port ?? 22).toString());
  late final _userCtrl = TextEditingController(text: widget.existing?.username);
  String? _selectedCredentialId;

  @override
  void initState() {
    super.initState();
    _selectedCredentialId = widget.existing?.credentialId;
  }

  @override
  void dispose() {
    _aliasCtrl.dispose();
    _hostCtrl.dispose();
    _portCtrl.dispose();
    _userCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final creds = ref.watch(credentialsProvider);
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Host' : 'Add Host')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: _aliasCtrl,
                decoration: const InputDecoration(labelText: 'Alias')),
            const SizedBox(height: 12),
            TextField(
                controller: _hostCtrl,
                decoration: const InputDecoration(labelText: 'Hostname / IP')),
            const SizedBox(height: 12),
            TextField(
              controller: _portCtrl,
              decoration: const InputDecoration(labelText: 'Port'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
                controller: _userCtrl,
                decoration: const InputDecoration(labelText: 'Username')),
            const SizedBox(height: 12),
            creds.when(
              loading: () => const CircularProgressIndicator(),
              error: (e, _) => Text('Error loading credentials: $e'),
              data: (list) => DropdownButtonFormField<String>(
                initialValue: _selectedCredentialId,
                decoration: const InputDecoration(labelText: 'Credential'),
                items: list
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.label)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedCredentialId = v),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Update' : 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_aliasCtrl.text.trim().isEmpty ||
        _hostCtrl.text.trim().isEmpty ||
        _userCtrl.text.trim().isEmpty ||
        _selectedCredentialId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('All fields required')));
      return;
    }
    final host = widget.existing != null
        ? widget.existing!.copyWith(
            alias: _aliasCtrl.text.trim(),
            hostname: _hostCtrl.text.trim(),
            port: int.tryParse(_portCtrl.text) ?? 22,
            username: _userCtrl.text.trim(),
            credentialId: _selectedCredentialId!,
          )
        : Host.create(
            alias: _aliasCtrl.text.trim(),
            hostname: _hostCtrl.text.trim(),
            port: int.tryParse(_portCtrl.text) ?? 22,
            username: _userCtrl.text.trim(),
            credentialId: _selectedCredentialId!,
          );
    await ref.read(hostRepositoryProvider).save(host);
    if (mounted) Navigator.of(context).pop();
  }
}
