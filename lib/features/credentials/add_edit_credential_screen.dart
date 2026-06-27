import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'credential.dart';
import 'credential_provider.dart';

class AddEditCredentialScreen extends ConsumerStatefulWidget {
  final Credential? existing;
  const AddEditCredentialScreen({super.key, this.existing});

  @override
  ConsumerState<AddEditCredentialScreen> createState() => _State();
}

class _State extends ConsumerState<AddEditCredentialScreen> {
  late final _labelCtrl = TextEditingController(text: widget.existing?.label);
  late final _userCtrl = TextEditingController(text: widget.existing?.username);
  late final _passCtrl = TextEditingController(text: widget.existing?.password);
  bool _obscure = true;

  @override
  void dispose() {
    _labelCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Credential' : 'Add Credential')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: _labelCtrl,
                decoration: const InputDecoration(labelText: 'Label')),
            const SizedBox(height: 12),
            TextField(
                controller: _userCtrl,
                decoration: const InputDecoration(labelText: 'Username')),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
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
    if (_labelCtrl.text.trim().isEmpty ||
        _userCtrl.text.trim().isEmpty ||
        _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All fields required')));
      return;
    }
    final cred = widget.existing != null
        ? widget.existing!.copyWith(
            label: _labelCtrl.text.trim(),
            username: _userCtrl.text.trim(),
            password: _passCtrl.text,
          )
        : Credential.create(
            label: _labelCtrl.text.trim(),
            username: _userCtrl.text.trim(),
            password: _passCtrl.text,
          );
    await ref.read(credentialRepositoryProvider).save(cred);
    if (mounted) Navigator.of(context).pop();
  }
}
