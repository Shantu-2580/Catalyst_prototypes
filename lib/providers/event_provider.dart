import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/mock_data_service.dart';

class EventProvider with ChangeNotifier {
  List<Event> _events = [];
  Event? _selectedEvent;

  List<Event> get events => _events;
  Event? get selectedEvent => _selectedEvent;

  EventProvider() {
    loadEvents();
  }

  void loadEvents() {
    _events = MockDataService.getEvents();
    notifyListeners();
  }

  void selectEvent(Event event) {
    _selectedEvent = event;
    notifyListeners();
  }
}
