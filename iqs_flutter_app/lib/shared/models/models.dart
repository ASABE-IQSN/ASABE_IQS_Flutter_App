/// All shared data models consumed from the REST API.

class EventSummary {
  EventSummary({
    required this.eventId,
    required this.eventName,
    required this.eventActive,
    this.eventDatetime,
  });

  final int eventId;
  final String eventName;
  final bool eventActive;
  final DateTime? eventDatetime;

  factory EventSummary.fromJson(Map<String, dynamic> j) {
    DateTime? dt;
    final raw = j['event_datetime'];
    if (raw is String && raw.isNotEmpty) dt = DateTime.tryParse(raw);

    return EventSummary(
      eventId: (j['event_id'] as num).toInt(),
      eventName: (j['event_name'] as String?) ?? 'Unnamed Event',
      eventActive: j['event_active'] == true || j['event_active'] == 1,
      eventDatetime: dt,
    );
  }
}

class TeamSummary {
  TeamSummary({
    required this.teamId,
    required this.teamName,
    this.teamNumber,
    this.teamAbbreviation,
    this.teamClass,
    this.nickname,
  });

  final int teamId;
  final String teamName;
  final String? teamNumber;
  final String? teamAbbreviation;
  final Map<String, dynamic>? teamClass;
  final String? nickname;

  factory TeamSummary.fromJson(Map<String, dynamic> j) {
    return TeamSummary(
      teamId: (j['team_id'] as num).toInt(),
      teamName: (j['team_name'] as String?) ?? 'Unnamed Team',
      teamNumber: j['team_number']?.toString(),
      teamAbbreviation: j['team_abbreviation'] as String?,
      teamClass: j['team_class'] as Map<String, dynamic>?,
      nickname: j['nickname'] as String?,
    );
  }
}

class EventTeamEntry {
  EventTeamEntry({
    required this.eventTeamId,
    required this.eventId,
    required this.teamId,
    this.totalScore,
    this.teamName,
    this.teamNumber,
    this.teamAbbreviation,
    this.teamClass,
  });

  final int eventTeamId;
  final int eventId;
  final int teamId;
  final num? totalScore;
  final String? teamName;
  final String? teamNumber;
  final String? teamAbbreviation;
  final Map<String, dynamic>? teamClass;

  factory EventTeamEntry.fromJson(Map<String, dynamic> j) {
    return EventTeamEntry(
      eventTeamId: (j['event_team_id'] as num).toInt(),
      eventId: (j['event_id'] as num).toInt(),
      teamId: (j['team_id'] as num).toInt(),
      totalScore: j['total_score'] as num?,
      teamName: j['team_name'] as String?,
      teamNumber: j['team_number']?.toString(),
      teamAbbreviation: j['team_abbreviation'] as String?,
      teamClass: j['team_class'] as Map<String, dynamic>?,
    );
  }
}

class ScheduleItem {
  ScheduleItem({required this.name, this.datetime, this.typeName, this.teamName});

  final String name;
  final DateTime? datetime;
  final String? typeName;
  final String? teamName;

  factory ScheduleItem.fromJson(Map<String, dynamic> j) {
    DateTime? dt;
    final raw = j['datetime'] ?? j['starts_at'];
    if (raw is String) dt = DateTime.tryParse(raw);

    return ScheduleItem(
      name: (j['name'] as String?) ?? 'Untitled',
      datetime: dt,
      typeName: j['type_name'] as String?,
      teamName: j['team_name'] as String?,
    );
  }
}

class PullSummary {
  PullSummary({
    required this.pullId,
    this.finalDistance,
    this.teamName,
    this.teamId,
    this.hookName,
    this.hookId,
    this.tractorName,
  });

  final int pullId;
  final double? finalDistance;
  final String? teamName;
  final int? teamId;
  final String? hookName;
  final int? hookId;
  final String? tractorName;

  factory PullSummary.fromJson(Map<String, dynamic> j) {
    return PullSummary(
      pullId: (j['pull_id'] as num).toInt(),
      finalDistance: (j['final_distance'] as num?)?.toDouble(),
      teamName: j['team_name'] as String?,
      teamId: (j['team_id'] as num?)?.toInt(),
      hookName: j['hook_name'] as String?,
      hookId: (j['hook_id'] as num?)?.toInt(),
      tractorName: j['tractor_name'] as String?,
    );
  }
}

class DurabilityRunSummary {
  DurabilityRunSummary({
    required this.runId,
    this.runOrder,
    this.state,
    this.totalLaps,
    this.teamName,
    this.teamId,
    this.tractorName,
    this.rank,
  });

  final int runId;
  final int? runOrder;
  final String? state;
  final int? totalLaps;
  final String? teamName;
  final int? teamId;
  final String? tractorName;
  final int? rank;

  factory DurabilityRunSummary.fromJson(Map<String, dynamic> j) {
    return DurabilityRunSummary(
      runId: (j['durability_run_id'] as num).toInt(),
      runOrder: (j['run_order'] as num?)?.toInt(),
      state: j['state'] as String?,
      totalLaps: (j['total_laps'] as num?)?.toInt(),
      teamName: j['team_name'] as String?,
      teamId: (j['team_id'] as num?)?.toInt(),
      tractorName: j['tractor_name'] as String?,
      rank: (j['rank'] as num?)?.toInt(),
    );
  }
}

class ManeuverabilityRunSummary {
  ManeuverabilityRunSummary({
    required this.runId,
    this.runOrder,
    this.state,
    this.teamName,
    this.teamId,
  });

  final int runId;
  final int? runOrder;
  final String? state;
  final String? teamName;
  final int? teamId;

  factory ManeuverabilityRunSummary.fromJson(Map<String, dynamic> j) {
    return ManeuverabilityRunSummary(
      runId: (j['maneuverability_run_id'] as num).toInt(),
      runOrder: (j['run_order'] as num?)?.toInt(),
      state: j['state'] as String?,
      teamName: j['team_name'] as String?,
      teamId: (j['team_id'] as num?)?.toInt(),
    );
  }
}

class TractorSummary {
  TractorSummary({
    required this.tractorId,
    this.tractorName,
    this.year,
    this.originalTeamName,
    this.primaryPhotoUrl,
    this.nickname,
  });

  final int tractorId;
  final String? tractorName;
  final int? year;
  final String? originalTeamName;
  final String? primaryPhotoUrl;
  final String? nickname;

  String get displayName => nickname ?? tractorName ?? 'Tractor $tractorId';

  factory TractorSummary.fromJson(Map<String, dynamic> j) {
    return TractorSummary(
      tractorId: (j['tractor_id'] as num).toInt(),
      tractorName: j['tractor_name'] as String?,
      year: (j['year'] as num?)?.toInt(),
      originalTeamName: j['original_team_name'] as String?,
      primaryPhotoUrl: j['primary_photo_url'] as String?,
      nickname: j['nickname'] as String?,
    );
  }
}
