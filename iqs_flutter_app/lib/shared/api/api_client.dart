import 'package:dio/dio.dart';
import '../models/models.dart';

/// Client for the Django REST API at /api/v1/
class ApiClient {
  ApiClient(this._dio);
  final Dio _dio;

  // ── Events ──────────────────────────────────────────────────────

  Future<List<EventSummary>> listEvents() async {
    final res = await _dio.get('/events/');
    return (res.data as List)
        .map((e) => EventSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getEventDetail(int eventId) async {
    final res = await _dio.get('/events/$eventId/');
    return res.data as Map<String, dynamic>;
  }

  Future<List<EventTeamEntry>> getEventTeams(int eventId) async {
    final res = await _dio.get('/events/$eventId/teams/');
    return (res.data as List)
        .map((e) => EventTeamEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ScheduleItem>> getEventSchedule(int eventId) async {
    final res = await _dio.get('/events/$eventId/schedule/');
    return (res.data as List)
        .map((e) => ScheduleItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getEventResults(int eventId) async {
    final res = await _dio.get('/events/$eventId/results/');
    return res.data as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getEventPulls(int eventId) async {
    final res = await _dio.get('/events/$eventId/pulls/');
    return (res.data as List).cast<Map<String, dynamic>>();
  }

  Future<List<DurabilityRunSummary>> getEventDurability(int eventId) async {
    final res = await _dio.get('/events/$eventId/durability/');
    return (res.data as List)
        .map((e) => DurabilityRunSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ManeuverabilityRunSummary>> getEventManeuverability(int eventId) async {
    final res = await _dio.get('/events/$eventId/maneuverability/');
    return (res.data as List)
        .map((e) => ManeuverabilityRunSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Teams ───────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> listTeams() async {
    final res = await _dio.get('/teams/');
    return (res.data as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getTeamDetail(int teamId) async {
    final res = await _dio.get('/teams/$teamId/');
    return res.data as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getTeamEvents(int teamId) async {
    final res = await _dio.get('/teams/$teamId/events/');
    return (res.data as List).cast<Map<String, dynamic>>();
  }

  // ── Team-Event ─────────────────────────────────────────────────

  Future<Map<String, dynamic>> getTeamEventDetail(int eventId, int teamId) async {
    final res = await _dio.get('/team-events/$eventId/$teamId/');
    return res.data as Map<String, dynamic>;
  }

  // ── Tractors ───────────────────────────────────────────────────

  Future<List<TractorSummary>> listTractors() async {
    final res = await _dio.get('/tractors/');
    return (res.data as List)
        .map((e) => TractorSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> getTractorDetail(int tractorId) async {
    final res = await _dio.get('/tractors/$tractorId/');
    return res.data as Map<String, dynamic>;
  }

  // ── Performance Data ───────────────────────────────────────────

  Future<Map<String, dynamic>> getPullDetail(int pullId) async {
    final res = await _dio.get('/pulls/$pullId/');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getDurabilityRunDetail(int runId) async {
    final res = await _dio.get('/durability-runs/$runId/');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getManeuverabilityRunDetail(int runId) async {
    final res = await _dio.get('/maneuverability-runs/$runId/');
    return res.data as Map<String, dynamic>;
  }

  // ── Tech Inspection ────────────────────────────────────────────

  Future<Map<String, dynamic>> getTechinOverview(int eventId) async {
    final res = await _dio.get('/events/$eventId/techin/');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getTechinTeamDetail(int eventId, int teamId) async {
    final res = await _dio.get('/events/$eventId/techin/$teamId/');
    return res.data as Map<String, dynamic>;
  }

  // ── Photos ─────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getPhotoGallery({int? eventId, int? teamId, int page = 1}) async {
    final params = <String, dynamic>{'page': page};
    if (eventId != null) params['event_id'] = eventId;
    if (teamId != null) params['team_id'] = teamId;
    final res = await _dio.get('/photos/', queryParameters: params);
    return res.data as Map<String, dynamic>;
  }
}

/// Client for the Flask Live SSE API
class LiveApiClient {
  LiveApiClient(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> pullInfo() async {
    final res = await _dio.get('/pull/info');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> pullStatus() async {
    final res = await _dio.get('/pull/status');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> pullData() async {
    final res = await _dio.get('/pull/data');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> durabilityStatus() async {
    final res = await _dio.get('/durability/status');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> durabilityInfo() async {
    final res = await _dio.get('/durability/info');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> maneuverabilityStatus() async {
    final res = await _dio.get('/maneuverability/status');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> maneuverabilityInfo() async {
    final res = await _dio.get('/maneuverability/info');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> scheduleToday() async {
    final res = await _dio.get('/schedule/today');
    return res.data as Map<String, dynamic>;
  }
}
