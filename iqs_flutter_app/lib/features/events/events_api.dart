import 'package:dio/dio.dart';
import 'events_models.dart';

class EventsApi {
  EventsApi(this._dio);
  final Dio _dio;

  Future<List<EventSummary>> listEvents() async {
    final res = await _dio.get('/events');
    final List data = res.data as List;
    return data.map((e) => EventSummary.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<EventTeamEntry>> listEventTeamsRaw(int eventId) async {
    final res = await _dio.get('/event/$eventId/teams');
    final List data = res.data as List;
    return data.map((e) => EventTeamEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<TeamSummary>> listTeams() async {
    final res = await _dio.get('/teams');
    final List data = res.data as List;
    return data.map((e) => TeamSummary.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, dynamic>> liveInfo() async {
    final res = await _dio.get('/pull/info');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> liveStatus() async {
    final res = await _dio.get('/pull/status');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> liveData() async {
    final res = await _dio.get('/pull/data');
    return res.data as Map<String, dynamic>;
  }

  Future<List<ScheduleItem>> todaySchedule() async {
    final res = await _dio.get('/schedule/today');
    final map = res.data as Map<String, dynamic>;
    final List items = (map['schedule_items'] as List?) ?? [];
    return items.map((e) => ScheduleItem.fromJson(e as Map<String, dynamic>)).toList();
  }
}
