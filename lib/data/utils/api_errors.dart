/// Shared parsing for Django REST Framework + SimpleJWT error bodies.

String parseDjangoRestError(dynamic data, {String fallback = 'Request failed'}) {
  if (data == null) return fallback;
  if (data is String) return data.isEmpty ? fallback : data;
  if (data is Map) {
    final err = data['error'];
    if (err != null) return err.toString();
    final detail = data['detail'];
    if (detail is List && detail.isNotEmpty) {
      return detail.first.toString();
    }
    if (detail != null) return detail.toString();
    final message = data['message'];
    if (message != null) return message.toString();
    final nfe = data['non_field_errors'];
    if (nfe is List && nfe.isNotEmpty) return nfe.first.toString();
    final chassis = data['chassis_number'];
    if (chassis is List && chassis.isNotEmpty) return chassis.first.toString();
    if (chassis is String && chassis.isNotEmpty) return chassis;
    final plateErr = data['plate_number'];
    if (plateErr is List && plateErr.isNotEmpty) return plateErr.first.toString();
    if (plateErr is String && plateErr.isNotEmpty) return plateErr;
    for (final e in data.entries) {
      final v = e.value;
      if (v is List && v.isNotEmpty) {
        return '${e.key}: ${v.first}';
      }
      if (v is Map && v.isNotEmpty) {
        final first = v.values.first;
        if (first is List && first.isNotEmpty) {
          return '${e.key}: ${first.first}';
        }
      }
      if (v is String && v.isNotEmpty) {
        return '${e.key}: $v';
      }
    }
  }
  return fallback;
}

/// Volvo API: `{ "status": true, "data": [ ... ] }`
List<dynamic>? parseVolvoDataArray(dynamic responseBody) {
  if (responseBody is! Map) return null;
  final d = responseBody['data'];
  return d is List ? d : null;
}

/// Single object under `data`.
Map<String, dynamic>? parseVolvoDataMap(dynamic responseBody) {
  if (responseBody is! Map) return null;
  final d = responseBody['data'];
  return d is Map ? Map<String, dynamic>.from(d) : null;
}

List<T> mapVolvoDataList<T>(
  dynamic responseBody,
  T Function(Map<String, dynamic>) fromJson,
) {
  final rows = parseVolvoDataArray(responseBody);
  if (rows == null) return [];
  final out = <T>[];
  for (final e in rows) {
    if (e is Map) {
      try {
        out.add(fromJson(Map<String, dynamic>.from(e)));
      } catch (_) {}
    }
  }
  return out;
}
