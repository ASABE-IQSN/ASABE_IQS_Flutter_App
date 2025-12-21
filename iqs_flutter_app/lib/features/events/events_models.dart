class EventSummary {
  EventSummary({
    required this.eventId,
    required this.eventName,
    required this.eventActive,
    this.eventDateTime,
  });

  final int eventId;
  final String eventName;
  final int eventActive; // 0/1
  final DateTime? eventDateTime;

  factory EventSummary.fromJson(Map<String, dynamic> j) {
    DateTime? dt;
    final raw = j['event_datetime'];
    if (raw is String && raw.isNotEmpty) {
      dt = DateTime.tryParse(raw);
    }

    return EventSummary(
      eventId: (j['event_id'] as num).toInt(),
      eventName: (j['event_name'] as String?) ?? 'Unnamed Event',
      eventActive: (j['event_active'] as num?)?.toInt() ?? 0,
      eventDateTime: dt,
    );
  }
}

class TeamSummary {
  TeamSummary({
    required this.teamId,
    required this.teamName,
    this.teamNumber,
    this.teamAbbreviation,
  });

  final int teamId;
  final String teamName;
  final String? teamNumber;
  final String? teamAbbreviation;

  factory TeamSummary.fromJson(Map<String, dynamic> j) {
    return TeamSummary(
      teamId: (j['team_id'] as num).toInt(),
      teamName: (j['team_name'] as String?) ?? 'Unnamed Team',
      teamNumber: j['team_number']?.toString(),
      teamAbbreviation: j['team_abbreviation'] as String?,
    );
  }
}

class EventTeamEntry {
  EventTeamEntry({
    required this.eventTeamId,
    required this.eventId,
    required this.teamId,
    this.rank,
    this.totalScore,
  });

  final int eventTeamId;
  final int eventId;
  final int teamId;
  final int? rank;
  final num? totalScore;

  factory EventTeamEntry.fromJson(Map<String, dynamic> j) {
    return EventTeamEntry(
      eventTeamId: (j['event_team_id'] as num).toInt(),
      eventId: (j['event_id'] as num).toInt(),
      teamId: (j['team_id'] as num).toInt(),
      rank: (j['rank'] as num?)?.toInt(),
      totalScore: j['total_score'] as num?,
    );
  }
}

class ScheduleItem {
  ScheduleItem({required this.name, this.startsAt, this.time});

  final String name;
  final DateTime? startsAt; // preferred
  final String? time;       // fallback

  factory ScheduleItem.fromJson(Map<String, dynamic> j) {
    DateTime? dt;
    final raw = j['starts_at'] ?? j['datetime'];
    if (raw is String) dt = DateTime.tryParse(raw);

    return ScheduleItem(
      name: (j['name'] as String?) ?? 'Untitled',
      time: j['time'] as String?,
      startsAt: dt,
    );
  }
}
