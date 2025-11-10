import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/state/events_state.dart';
import 'package:myapp/models/event.dart';

class PublishEventScreen extends StatefulWidget {
  const PublishEventScreen({super.key});

  @override
  State<PublishEventScreen> createState() => _PublishEventScreenState();
}

class _PublishEventScreenState extends State<PublishEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _category = ValueNotifier<String>('Arte');
  final _ticketLinkCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _locationCtrl.dispose();
    _ticketLinkCtrl.dispose();
    _imageUrlCtrl.dispose();
    _category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear evento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text('Crear evento', style: Theme.of(context).textTheme.titleLarge),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Título del evento'),
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descripción'),
                validator: (v) => (v == null || v.trim().length < 10)
                    ? 'Mínimo 10 caracteres'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dateCtrl,
                      decoration: const InputDecoration(labelText: 'Fecha (DD/MM/AAAA)'),
                      keyboardType: TextInputType.datetime,
                      validator: (v) => _validateDate(v),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _timeCtrl,
                      decoration: const InputDecoration(labelText: 'Hora (HH:MM)'),
                      keyboardType: TextInputType.datetime,
                      validator: (v) => _validateTime(v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Dirección del evento'),
                validator: (v) => (v == null || v.trim().length < 4)
                    ? 'Ingresa una dirección válida'
                    : null,
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<String>(
                valueListenable: _category,
                builder: (context, value, _) {
                  return DropdownButtonFormField<String>(
                    value: value,
                    items: const [
                      DropdownMenuItem(value: 'Arte', child: Text('Arte')),
                      DropdownMenuItem(value: 'Deporte', child: Text('Deporte')),
                      DropdownMenuItem(value: 'Talleres', child: Text('Talleres')),
                    ],
                    onChanged: (v) => _category.value = v ?? value,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                  );
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ticketLinkCtrl,
                decoration: const InputDecoration(
                  labelText: 'Link para comprar entradas (opcional)'
                ),
                validator: (v) => _validateOptionalUrl(v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imageUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'URL de la imagen',
                  hintText: 'https://...'
                ),
                validator: (v) => _validateRequiredUrl(v),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _submitting ? null : _handleSubmit,
                  child: _submitting
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Publicar'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  String? _validateDate(String? v) {
    if (v == null || v.trim().isEmpty) return 'Requerido';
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

  String? _validateTime(String? v) {
    if (v == null || v.trim().isEmpty) return 'Requerido';
    final parts = v.split(':');
    if (parts.length != 2) return 'Formato HH:MM';
    final hh = int.tryParse(parts[0]);
    final mm = int.tryParse(parts[1]);
    if (hh == null || mm == null) return 'Hora inválida';
    if (hh < 0 || hh > 23 || mm < 0 || mm > 59) return 'Hora inválida';
    return null;
  }

  String? _validateOptionalUrl(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final s = v.trim();
    final ok = s.startsWith('http://') || s.startsWith('https://');
    return ok ? null : 'URL inválida';
  }

  String? _validateRequiredUrl(String? v) {
    if (v == null || v.trim().isEmpty) return 'Requerido';
    return _validateOptionalUrl(v);
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final dt = _combineDateTime(_dateCtrl.text, _timeCtrl.text);
      final event = Event(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        date: dt,
        location: _locationCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        imageUrl: _imageUrlCtrl.text.trim(),
        category: _category.value,
        ticketUrl: _ticketLinkCtrl.text.trim().isEmpty ? null : _ticketLinkCtrl.text.trim(),
      );
      context.read<EventsState>().addEvent(event);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Evento creado')),
      );
      context.go('/explore');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  DateTime _combineDateTime(String dateStr, String timeStr) {
    final dp = dateStr.split('/');
    final tp = timeStr.split(':');
    final d = int.parse(dp[0]);
    final m = int.parse(dp[1]);
    final y = int.parse(dp[2]);
    final hh = int.parse(tp[0]);
    final mm = int.parse(tp[1]);
    return DateTime(y, m, d, hh, mm);
  }
}
