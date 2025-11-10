import 'package:flutter/foundation.dart';
import 'package:myapp/models/event.dart';
import 'package:myapp/data/events.dart' as seed;

class EventsState extends ChangeNotifier {
  final List<Event> _events = List<Event>.from(seed.kEvents);

  List<Event> get events => List.unmodifiable(_events);

  Event? findById(String id) {
    try {
      return _events.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  void addEvent(Event event) {
    _events.insert(0, event); // add to top of feed
    notifyListeners();
  }
}
