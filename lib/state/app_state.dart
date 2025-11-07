import 'package:flutter/foundation.dart';

class AppState extends ChangeNotifier {
  final Set<String> _attending = <String>{};
  final Set<String> _saved = <String>{};

  bool isAttending(String eventId) => _attending.contains(eventId);
  bool isSaved(String eventId) => _saved.contains(eventId);

  void toggleAttend(String eventId) {
    if (_attending.contains(eventId)) {
      _attending.remove(eventId);
    } else {
      _attending.add(eventId);
    }
    notifyListeners();
  }

  void toggleSaved(String eventId) {
    if (_saved.contains(eventId)) {
      _saved.remove(eventId);
    } else {
      _saved.add(eventId);
    }
    notifyListeners();
  }

  List<String> get attendingIds => _attending.toList(growable: false);
  List<String> get savedIds => _saved.toList(growable: false);

  Future<void> sendInvites({required String eventId, required List<String> contacts}) async {
    // Simulación de envío de invitaciones (p. ej., SMS/API)
    await Future<void>.delayed(const Duration(milliseconds: 600));
    // Aquí podrías integrar un backend o url_launcher para SMS reales.
  }
}
