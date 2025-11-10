import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:myapp/state/auth_state.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _userCtrl;
  late final TextEditingController _birthdayCtrl;
  late final TextEditingController _locationCtrl;
  bool _saving = false;

  @override
  @override
  void initState() {
    super.initState();
    final u = context.read<AuthState>().user;
    _nameCtrl = TextEditingController(text: u?.name ?? '');
    _userCtrl = TextEditingController(text: u?.username ?? '');
    _birthdayCtrl = TextEditingController(
      text: u?.birthday != null
          ? '${u!.birthday!.day.toString().padLeft(2, '0')}/${u.birthday!.month.toString().padLeft(2, '0')}/${u.birthday!.year}'
          : '',
    );
    _locationCtrl = TextEditingController(text: u?.location ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _birthdayCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _userCtrl,
                decoration: const InputDecoration(labelText: 'Usuario'),
                validator: (v) {
                  if (v == null || v.isEmpty) return null; // opcional
                  final ok = RegExp(r'^[a-zA-Z0-9_.-]{3,}$').hasMatch(v);
                  return ok ? null : 'Mín. 3, sin espacios';
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _birthdayCtrl,
                decoration: const InputDecoration(labelText: 'Cumpleaños (DD/MM/AAAA)'),
                validator: (v) => _validateOptionalDate(v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Ubicación'),
                validator: (v) {
                  if (v == null || v.isEmpty) return null; // opcional
                  return v.trim().length < 3 ? 'Muy corto' : null;
                },
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Guardar cambios'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  String? _validateOptionalDate(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final parts = v.split('/');
    if (parts.length != 3) return 'Formato DD/MM/AAAA';
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d == null || m == null || y == null) return 'Fecha inválida';
    try {
      DateTime(y, m, d);
      return null;
    } catch (_) {
      return 'Fecha inválida';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      DateTime? bday;
      if (_birthdayCtrl.text.trim().isNotEmpty) {
        final p = _birthdayCtrl.text.trim().split('/');
        bday = DateTime(int.parse(p[2]), int.parse(p[1]), int.parse(p[0]));
      }
      await context.read<AuthState>().updateProfile(
            name: _nameCtrl.text.trim(),
            username: _userCtrl.text.trim().isEmpty ? null : _userCtrl.text.trim(),
            location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
            birthday: bday,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
