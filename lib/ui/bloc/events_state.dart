import '../../domain/entities/event.dart';

sealed class EventsState {}

class EventsLoadInProgress extends EventsState {}

class EventsLoadSuccess extends EventsState {
  EventsLoadSuccess(this.events);
  final List<Event> events;
}

class EventsLoadFailure extends EventsState {
  EventsLoadFailure(this.message);
  final String message;
}