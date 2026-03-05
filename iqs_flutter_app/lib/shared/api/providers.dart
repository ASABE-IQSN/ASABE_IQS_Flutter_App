import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dio_provider.dart';
import 'api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});

final liveApiClientProvider = Provider<LiveApiClient>((ref) {
  return LiveApiClient(ref.watch(liveDioProvider));
});

// ── Event providers ──────────────────────────────────────────────

final eventsListProvider = FutureProvider<List>((ref) {
  return ref.watch(apiClientProvider).listEvents();
});

final eventDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, eventId) {
  return ref.watch(apiClientProvider).getEventDetail(eventId);
});

final eventTeamsProvider = FutureProvider.family<List, int>((ref, eventId) {
  return ref.watch(apiClientProvider).getEventTeams(eventId);
});

final eventScheduleProvider = FutureProvider.family<List, int>((ref, eventId) {
  return ref.watch(apiClientProvider).getEventSchedule(eventId);
});

final eventResultsProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, eventId) {
  return ref.watch(apiClientProvider).getEventResults(eventId);
});

final eventPullsProvider = FutureProvider.family<List<Map<String, dynamic>>, int>((ref, eventId) {
  return ref.watch(apiClientProvider).getEventPulls(eventId);
});

final eventDurabilityProvider = FutureProvider.family<List, int>((ref, eventId) {
  return ref.watch(apiClientProvider).getEventDurability(eventId);
});

// ── Team providers ───────────────────────────────────────────────

final teamsListProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(apiClientProvider).listTeams();
});

final teamDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, teamId) {
  return ref.watch(apiClientProvider).getTeamDetail(teamId);
});

// ── Tractor providers ────────────────────────────────────────────

final tractorsListProvider = FutureProvider<List>((ref) {
  return ref.watch(apiClientProvider).listTractors();
});

final tractorDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, tractorId) {
  return ref.watch(apiClientProvider).getTractorDetail(tractorId);
});

// ── Performance data providers ───────────────────────────────────

final pullDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, pullId) {
  return ref.watch(apiClientProvider).getPullDetail(pullId);
});

final durabilityRunDetailProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, runId) {
  return ref.watch(apiClientProvider).getDurabilityRunDetail(runId);
});
