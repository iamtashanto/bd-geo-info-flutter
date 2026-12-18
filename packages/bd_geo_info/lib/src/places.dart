import 'dart:convert';

import 'data/places.dart';
import 'dataset.dart' as data;
import 'models.dart';
import 'normalization.dart';

final _places = jsonDecode(placesJson) as Map<String, dynamic>;

/// Attribution for data returned by [getPlaces].
const placesAttribution =
    'Place names and coordinates from GeoNames '
    '(https://www.geonames.org/), CC BY 4.0, supplemented by the upstream '
    'bd-geo-info project. Some Bangla names are transliterated.';

final _byUpazila = _places['byUpazila'] as Map<String, dynamic>;
final _byDistrict = _places['byDistrict'] as Map<String, dynamic>;

/// Finds villages, towns, markets, islands, beaches and areas. The results
/// are sorted by match quality and name. [limit] is capped at 500.
List<Place> getPlaces({
  String? query,
  String? upazilaId,
  String? districtId,
  PlaceKind? kind,
  int limit = 50,
}) {
  if (limit <= 0) return const [];
  final normalized = foldName(query ?? '');
  if (query != null && query.trim().isNotEmpty && normalized.isEmpty) {
    return const [];
  }
  final matches = <({int rank, Place place, int order})>[];

  void take(Object? rows, String district, String? upazila) {
    if (rows == null) return;
    for (final row in (rows as List).cast<List>()) {
      final type = (row[2] as String).toLowerCase();
      if (kind != null && kind.name != type) continue;
      final name = row[0] as String;
      final storedBangla = row[1] as String;
      final bnName = storedBangla.isEmpty ? name : storedBangla;
      var rank = 0;
      if (normalized.isNotEmpty) {
        final en = foldName(name);
        final bn = foldName(bnName);
        if (en == normalized || bn == normalized) {
          rank = 0;
        } else if (en.startsWith(normalized) || bn.startsWith(normalized)) {
          rank = 1;
        } else if (en.contains(normalized) || bn.contains(normalized)) {
          rank = 2;
        } else {
          continue;
        }
      }
      matches.add((
        rank: rank,
        order: matches.length,
        place: Place(
          name: name,
          bnName: bnName,
          kind: PlaceKind.values.byName(type),
          coordinates: (
            latitude: (row[3] as num).toDouble(),
            longitude: (row[4] as num).toDouble(),
          ),
          districtId: district,
          upazilaId: upazila,
        ),
      ));
    }
  }

  if (upazilaId != null) {
    final upazila = data.upazilaById[upazilaId];
    if (upazila == null ||
        (districtId != null && districtId != upazila.districtId)) {
      return const [];
    }
    take(_byUpazila[upazilaId], upazila.districtId, upazila.id);
  } else if (districtId != null) {
    for (final upazila
        in data.upazilasByDistrict[districtId] ?? const <Upazila>[]) {
      take(_byUpazila[upazila.id], districtId, upazila.id);
    }
    take(_byDistrict[districtId], districtId, null);
  } else {
    for (final entry in _byUpazila.entries) {
      final upazila = data.upazilaById[entry.key]!;
      take(entry.value, upazila.districtId, upazila.id);
    }
    for (final entry in _byDistrict.entries) {
      take(entry.value, entry.key, null);
    }
  }

  matches.sort((a, b) {
    final rank = a.rank.compareTo(b.rank);
    if (rank != 0) return rank;
    final length = a.place.name.length.compareTo(b.place.name.length);
    if (length != 0) return length;
    final name = a.place.name.toLowerCase().compareTo(
      b.place.name.toLowerCase(),
    );
    return name == 0 ? a.order.compareTo(b.order) : name;
  });
  return List.unmodifiable(
    matches.take(limit.clamp(1, 500)).map((match) => match.place),
  );
}
