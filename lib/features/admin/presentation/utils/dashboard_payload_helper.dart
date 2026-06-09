import 'package:rafiq_app/core/services/signalr_service.dart';

/// Extract root payload from API response
Map<String, dynamic> rootPayload(Map<String, dynamic> source) {
  final nested = readMap(source, const ['data', 'payload', 'result']);
  return nested.isNotEmpty ? nested : source;
}

/// Read recent activities from dashboard data
List<String> readRecentActivities({
  required Map<String, dynamic> dashboardRoot,
  required Map<String, dynamic> monitoringData,
  required int totalUsers,
  required int totalParents,
  required int totalSpecialists,
  required int totalChildren,
}) {
  final candidateLists = <List<dynamic>>[
    readList(
      monitoringData,
      const ['recentEvents', 'recentActivities', 'activities', 'events'],
    ),
    readList(
      dashboardRoot,
      const ['recentEvents', 'recentActivities', 'activities', 'events'],
    ),
  ];

  for (final candidate in candidateLists) {
    final items = activityItems(candidate);
    if (items.isNotEmpty) {
      return items.take(4).toList(growable: false);
    }
  }

  return <String>[
    'إجمالي المستخدمين: $totalUsers',
    'إجمالي أولياء الأمور: $totalParents',
    'إجمالي الأخصائيين: $totalSpecialists',
    'إجمالي الأطفال: $totalChildren',
  ];
}

/// Resolve API health status
String resolveApiHealth({
  required Map<String, dynamic> monitoringData,
  required Map<String, dynamic> dashboardRoot,
  required int activeIssues,
}) {
  final explicitStatus = readStringAcross(
    [monitoringData, dashboardRoot],
    const ['apiHealth', 'apiStatus', 'healthStatus', 'status'],
  );
  if (explicitStatus != null) {
    return explicitStatus;
  }

  final healthyFlag = readBoolAcross(
    [monitoringData, dashboardRoot],
    const ['isHealthy', 'healthy', 'apiHealthy'],
  );
  if (healthyFlag != null) {
    return healthyFlag ? 'مستقر' : 'تحذير';
  }

  return activeIssues > 0 ? 'تحذير' : 'مستقر';
}

/// Resolve SignalR connection state
String resolveSignalRState({
  required SignalRService signalRService,
  required Map<String, dynamic> monitoringData,
  required Map<String, dynamic> dashboardRoot,
}) {
  if (signalRService.isConnected) {
    return 'متصل';
  }
  if (signalRService.isConnecting) {
    return 'جاري الاتصال';
  }

  return readStringAcross(
        [monitoringData, dashboardRoot],
        const ['signalRState', 'signalRStatus', 'hubStatus'],
      ) ??
      'مغلق';
}

/// Resolve queue jobs count
String resolveQueueJobs({
  required Map<String, dynamic> monitoringData,
  required Map<String, dynamic> dashboardRoot,
}) {
  final count = readIntAcross(
    [monitoringData, dashboardRoot],
    const ['queueJobs', 'pendingJobs', 'backgroundJobs', 'totalMessages'],
    fallback: 0,
  );

  return '$count';
}

/// Resolve active issues count
int resolveActiveIssues({
  required Map<String, dynamic> alerts,
  required Map<String, dynamic> monitoringData,
  required Map<String, dynamic> dashboardRoot,
}) {
  final explicitCount = readIntAcross(
    [alerts, monitoringData, dashboardRoot],
    const ['activeIssues', 'issuesCount', 'alertCount', 'warningsCount'],
    fallback: -1,
  );
  if (explicitCount >= 0) {
    return explicitCount;
  }

  final alertItems = countAlertEntries(alerts);
  if (alertItems > 0) {
    return alertItems;
  }

  return countAlertEntries(
    readMap(
      monitoringData,
      const ['alerts', 'issues', 'warnings'],
    ),
  );
}

/// Count alert entries in a map
int countAlertEntries(Map<String, dynamic> source) {
  var count = 0;

  for (final value in source.values) {
    final numericValue = toInt(value);
    if (numericValue != null && numericValue > 0) {
      count++;
      continue;
    }

    final booleanValue = toBool(value);
    if (booleanValue == true) {
      count++;
      continue;
    }

    final stringValue = toCleanString(value)?.toLowerCase();
    if (stringValue != null &&
        (stringValue.contains('warning') ||
            stringValue.contains('critical') ||
            stringValue.contains('error') ||
            stringValue.contains('failed') ||
            stringValue.contains('تحذير') ||
            stringValue.contains('حرج'))) {
      count++;
    }
  }

  return count;
}

/// Count today's appointments from dashboard data
int countTodayAppointments(Map<String, dynamic> dashboardRoot) {
  final now = DateTime.now();
  final appointments = readMapList(
    dashboardRoot,
    const ['upcomingAppointments', 'todayAppointments'],
  );

  return appointments.where((appointment) {
    final date = readDateTimeAcross(
      [appointment],
      const ['scheduledAtUtc', 'date', 'appointmentDate'],
    );
    return date != null &&
        date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }).length;
}

/// Convert a dynamic value to activity items
List<String> activityItems(List<dynamic> rawItems) {
  final items = <String>[];

  for (final item in rawItems) {
    if (item is String && item.trim().isNotEmpty) {
      items.add(item.trim());
      continue;
    }

    final map = coerceMap(item);
    if (map.isEmpty) {
      continue;
    }

    final label = readStringAcross(
      [map],
      const ['message', 'title', 'label', 'description', 'name'],
    );
    if (label != null && label.isNotEmpty) {
      items.add(label);
    }
  }

  return items;
}

/// Coerce a value into a `Map<String, dynamic>`
Map<String, dynamic> coerceMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map(
      (key, item) => MapEntry(key.toString(), item),
    );
  }
  return <String, dynamic>{};
}

/// Read a map value from source using a list of keys
Map<String, dynamic> readMap(
  Map<String, dynamic> source,
  List<String> keys, {
  Map<String, dynamic> fallback = const <String, dynamic>{},
}) {
  final value = readValue(source, keys);
  final mapped = coerceMap(value);
  return mapped.isNotEmpty ? mapped : fallback;
}

/// Read a list of maps from source using a list of keys
List<Map<String, dynamic>> readMapList(
  Map<String, dynamic> source,
  List<String> keys,
) {
  final value = readValue(source, keys);
  if (value is! List) {
    return const <Map<String, dynamic>>[];
  }

  return value.map(coerceMap).where((item) => item.isNotEmpty).toList();
}

/// Read a list value from source using a list of keys
List<dynamic> readList(
  Map<String, dynamic> source,
  List<String> keys,
) {
  final value = readValue(source, keys);
  return value is List ? value : const <dynamic>[];
}

/// Read a value from source using a list of possible keys
dynamic readValue(
  Map<String, dynamic> source,
  List<String> keys,
) {
  if (source.isEmpty) {
    return null;
  }

  final normalizedSource = <String, dynamic>{
    for (final entry in source.entries) normalizeKey(entry.key): entry.value,
  };

  for (final key in keys) {
    if (source.containsKey(key)) {
      return source[key];
    }

    final normalizedKey = normalizeKey(key);
    if (normalizedSource.containsKey(normalizedKey)) {
      return normalizedSource[normalizedKey];
    }
  }

  return null;
}

/// Read an int across multiple sources
int readIntAcross(
  Iterable<Map<String, dynamic>> sources,
  List<String> keys, {
  required int fallback,
}) {
  for (final source in sources) {
    final parsed = toInt(readValue(source, keys));
    if (parsed != null) {
      return parsed;
    }
  }
  return fallback;
}

/// Read a string across multiple sources
String? readStringAcross(
  Iterable<Map<String, dynamic>> sources,
  List<String> keys,
) {
  for (final source in sources) {
    final parsed = toCleanString(readValue(source, keys));
    if (parsed != null && parsed.isNotEmpty) {
      return parsed;
    }
  }
  return null;
}

/// Read a bool across multiple sources
bool? readBoolAcross(
  Iterable<Map<String, dynamic>> sources,
  List<String> keys,
) {
  for (final source in sources) {
    final parsed = toBool(readValue(source, keys));
    if (parsed != null) {
      return parsed;
    }
  }
  return null;
}

/// Read a DateTime across multiple sources
DateTime? readDateTimeAcross(
  Iterable<Map<String, dynamic>> sources,
  List<String> keys,
) {
  for (final source in sources) {
    final parsed = toDateTime(readValue(source, keys));
    if (parsed != null) {
      return parsed;
    }
  }
  return null;
}

/// Convert a value to int
int? toInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}

/// Convert a value to bool
bool? toBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') {
      return true;
    }
    if (normalized == 'false' || normalized == '0') {
      return false;
    }
  }
  if (value is num) {
    return value != 0;
  }
  return null;
}

/// Convert a value to String
String? toCleanString(dynamic value) {
  if (value == null) {
    return null;
  }
  final stringValue = value.toString().trim();
  return stringValue.isEmpty ? null : stringValue;
}

/// Convert a value to DateTime
DateTime? toDateTime(dynamic value) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value);
  }
  return null;
}

/// Normalize a key for comparison (remove special chars, lowercase)
String normalizeKey(String value) {
  return value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
}
