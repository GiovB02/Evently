import 'package:flutter/material.dart';
import 'services/api_client.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Evently (test conexión)',
      home: const _TestApiScreen(),
    );
  }
}

class _TestApiScreen extends StatefulWidget {
  const _TestApiScreen({super.key});

  @override
  State<_TestApiScreen> createState() => _TestApiScreenState();
}

class _TestApiScreenState extends State<_TestApiScreen> {
  final _api = ApiClient();
  String _status = 'Listo para probar';

  Future<void> _probar() async {
    setState(() => _status = 'Llamando al backend...');
    try {
      final data = await _api.get('/public');
      final msg = (data is Map && data['message'] is String)
          ? data['message'] as String
          : data.toString();
      setState(() => _status = 'Éxito: $msg');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Conexión exitosa')),
        );
      }
    } catch (e) {
      setState(() => _status = 'Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al conectar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prueba de conexión')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_status),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _probar,
              child: const Text('Probar /public'),
            ),
          ],
        ),
      ),
    );
  }
}


 
