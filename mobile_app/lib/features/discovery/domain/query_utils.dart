/// Pure helpers for building search queries. No Flutter or Supabase imports,
/// so they can be unit-tested directly.
final _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Removes characters that have meaning in PostgREST filter syntax
/// (commas, parentheses, wildcards, quotes and backslashes) and caps the length.
String sanitizeSearchTerm(String raw) {
  final cleaned = raw
      .replaceAll(RegExp(r'[,()*%\\"\n\r\t]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.length > 60 ? cleaned.substring(0, 60).trim() : cleaned;
}

/// Keeps only values that look like UUIDs, so they are safe to embed in a filter.
List<String> onlyUuids(Iterable<String> ids) => ids.where(_uuidPattern.hasMatch).toList();

/// Builds the PostgREST `or` expression for title or singer matches.
/// Returns an empty string when there is no term.
String buildFeedOrFilter(String term, List<String> singerIds) {
  if (term.isEmpty) return '';
  final parts = <String>['title.ilike.*$term*'];
  final ids = onlyUuids(singerIds);
  if (ids.isNotEmpty) {
    parts.add('singer_id.in.(${ids.join(',')})');
  }
  return parts.join(',');
}
