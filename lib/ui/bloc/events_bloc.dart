import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/events_repository.dart';
import '../../domain/entities/event.dart';
import 'events_event.dart';
import 'events_state.dart';

class EventsBloc extends Bloc<EventsEvent, EventsState> {
  EventsBloc(this._repository) : super(EventsLoadInProgress()) {
    on<EventsLoadRequested>(_onLoadRequested);
  }

  final EventsRepository _repository;

  Future<void> _onLoadRequested(
    EventsLoadRequested event,
    Emitter<EventsState> emit,
  ) async {
    emit(EventsLoadInProgress());
    await emit.forEach<List<Event>>(
      _repository.watchEvents(),
      onData: (events) => EventsLoadSuccess(events),
      onError: (error, stackTrace) =>
          EventsLoadFailure('Не удалось загрузить мероприятия'),
    );
  }
}