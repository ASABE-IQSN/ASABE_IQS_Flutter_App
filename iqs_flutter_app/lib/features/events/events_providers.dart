import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dio_provider.dart';
import 'events_api.dart';
import 'events_models.dart';

final eventsApiProvider = Provider<EventsApi>((ref) {
  return EventsApi(ref.watch(dioProvider));
});

final eventsListProvider = FutureProvider<List<EventSummary>>((ref) async {
  return ref.watch(eventsApiProvider).listEvents();
});

final teamsListProvider = FutureProvider<List<TeamSummary>>((ref) async {
  return ref.watch(eventsApiProvider).listTeams();
});

final eventTeamsRawProvider = FutureProvider.family<List<EventTeamEntry>, int>((ref, eventId) async {
  return ref.watch(eventsApiProvider).listEventTeamsRaw(eventId);
});

final todayScheduleProvider = FutureProvider<List<ScheduleItem>>((ref) async {
  return ref.watch(eventsApiProvider).todaySchedule();
});
