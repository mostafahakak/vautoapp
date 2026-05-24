import 'package:volvo/data/utils/constants.dart';

/// Resolves an API [image] value to a full URL, or `null` if unusable.
/// Handles `http(s)://...`, and server-relative paths like `/media/...`.
String? carModelImageUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  final p = path.trim();
  if (p.startsWith('http://') || p.startsWith('https://')) return p;
  if (p.startsWith('assets/')) return null;
  final i = kBaseUrl.indexOf('/api');
  final origin = i >= 0 ? kBaseUrl.substring(0, i) : kBaseUrl;
  if (p.startsWith('/')) return '$origin$p';
  return '$origin/$p';
}
