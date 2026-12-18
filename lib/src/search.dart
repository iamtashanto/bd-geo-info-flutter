import 'dart:math' as math;

import 'dataset.dart' as data;
import 'geography.dart';
import 'models.dart';
import 'normalization.dart';

export 'normalization.dart' show normalizeLocationQuery;

typedef _IndexedLocation = ({
  LocationSearchResult location,
  Set<String> terms,
  int order,
});

Iterable<LocationSearchResult> _buildLocations() sync* {
  for (final entry in getLocationTree().divisions) {
    final division = entry.division;
    yield LocationSearchResult(
      id: division.id,
      type: LocationType.division,
      name: division.name,
      bnName: division.bnName,
      path: [division.name],
      coordinates: division.coordinates,
    );
    for (final child in entry.districts) {
      final district = child.district;
      final districtPath = [division.name, district.name];
      yield LocationSearchResult(
        id: district.id,
        type: LocationType.district,
        name: district.name,
        bnName: district.bnName,
        divisionId: division.id,
        path: districtPath,
        coordinates: district.coordinates,
      );
      for (final descendant in child.upazilas) {
        final upazila = descendant.upazila;
        final upazilaPath = [...districtPath, upazila.name];
        yield LocationSearchResult(
          id: upazila.id,
          type: LocationType.upazila,
          name: upazila.name,
          bnName: upazila.bnName,
          divisionId: division.id,
          districtId: district.id,
          path: upazilaPath,
        );
        for (final union in descendant.unions) {
          yield LocationSearchResult(
            id: union.id,
            type: LocationType.union,
            name: union.name,
            bnName: union.bnName,
            divisionId: division.id,
            districtId: district.id,
            upazilaId: upazila.id,
            path: [...upazilaPath, union.name],
          );
        }
      }
    }
  }
  for (final office in data.postcodes) {
    yield LocationSearchResult(
      id: office.postCode,
      type: LocationType.postcode,
      name: office.postOffice,
      bnName: office.postOffice,
      divisionId: office.divisionId,
      districtId: office.districtId,
      postCode: office.postCode,
      postOffice: office.postOffice,
      path: [
        if (data.divisionById[office.divisionId] case final division?)
          division.name,
        if (data.districtById[office.districtId] case final district?)
          district.name,
        office.upazila,
        office.postOffice,
      ],
    );
  }
}

final _index = [
  for (final (order, location) in _buildLocations().indexed)
    (
      location: location,
      terms: {
        for (final value in [location.name, location.bnName, location.id])
          normalizeAlias(value),
      },
      order: order,
    ),
];

bool _inDivision(LocationSearchResult location, String id) =>
    location.divisionId == id ||
    (location.type == LocationType.division && location.id == id);

bool _inDistrict(LocationSearchResult location, String id) =>
    location.districtId == id ||
    (location.type == LocationType.district && location.id == id);

int? _rank(Set<String> terms, String query) {
  if (terms.contains(query)) return 0;
  if (terms.any((term) => term.startsWith(query))) return 1;
  if (terms.any((term) => term.contains(query))) return 2;
  return null;
}

/// Searches names in either language, upstream IDs, and postal codes.
/// Exact matches rank above prefix and substring matches.
List<LocationSearchResult> searchLocations(
  String query, {
  Set<LocationType>? types,
  String? divisionId,
  String? districtId,
  int limit = 20,
}) {
  final normalized = normalizeAlias(query);
  if (normalized.isEmpty || limit <= 0) return const [];

  final matches = <({int rank, _IndexedLocation entry})>[];
  for (final entry in _index) {
    final location = entry.location;
    if ((types != null && !types.contains(location.type)) ||
        (divisionId != null && !_inDivision(location, divisionId)) ||
        (districtId != null && !_inDistrict(location, districtId))) {
      continue;
    }
    final rank = _rank(entry.terms, normalized);
    if (rank != null) matches.add((rank: rank, entry: entry));
  }
  matches.sort((a, b) {
    final left = a.entry.location;
    final right = b.entry.location;
    final rank = a.rank.compareTo(b.rank);
    if (rank != 0) return rank;
    final depth = left.path.length.compareTo(right.path.length);
    if (depth != 0) return depth;
    final name = left.name.toLowerCase().compareTo(right.name.toLowerCase());
    return name == 0 ? a.entry.order.compareTo(b.entry.order) : name;
  });
  return List.unmodifiable(
    matches.take(limit).map((match) => match.entry.location),
  );
}

/// Returns the highest-ranked location matching [query].
LocationSearchResult? findLocation(String query, {Set<LocationType>? types}) =>
    searchLocations(query, types: types, limit: 1).firstOrNull;

/// Validates provided address fields and their administrative relationships.
/// Administrative names must match exactly after normalization. Postal codes
/// are checked against the selected division and district when known.
AddressValidationResult validateAddress(Address address) {
  final errors = <AddressField, String>{};
  LocationSearchResult? selected;
  for (final (field, type, value) in [
    (AddressField.division, LocationType.division, address.division),
    (AddressField.district, LocationType.district, address.district),
    (AddressField.upazila, LocationType.upazila, address.upazila),
    (AddressField.union, LocationType.union, address.union),
  ]) {
    if (value == null || value.trim().isEmpty) continue;
    final query = normalizeAlias(value);
    final candidates = _index.where(
      (item) => item.location.type == type && item.terms.contains(query),
    );
    if (candidates.isEmpty) {
      errors[field] = 'Unknown ${type.name}: $value';
      continue;
    }
    final parent = selected;
    final match = candidates
        .map((item) => item.location)
        .where(
          (item) => switch (parent?.type) {
            LocationType.division => item.divisionId == parent!.id,
            LocationType.district => item.districtId == parent!.id,
            LocationType.upazila => item.upazilaId == parent!.id,
            _ => true,
          },
        )
        .firstOrNull;
    if (match == null) {
      errors[field] = '${type.name} does not belong to ${parent!.name}';
    } else {
      selected = match;
    }
  }

  final code = address.postCode;
  if (code != null && code.trim().isNotEmpty) {
    if (!validatePostCode(code)) {
      errors[AddressField.postCode] = 'Postcode must contain exactly 4 digits';
    } else {
      final offices = getPostCodes(postCode: code);
      final divisionId = selected?.type == LocationType.division
          ? selected?.id
          : selected?.divisionId;
      final districtId = selected?.type == LocationType.district
          ? selected?.id
          : selected?.districtId;
      if (offices.isEmpty) {
        errors[AddressField.postCode] = 'Unknown postcode: $code';
      } else if (!offices.any(
        (office) =>
            (divisionId == null || office.divisionId == divisionId) &&
            (districtId == null || office.districtId == districtId),
      )) {
        errors[AddressField.postCode] =
            'Postcode does not belong to ${selected!.name} area';
      }
    }
  }
  return AddressValidationResult(errors);
}

/// Calculates the great-circle distance in kilometers (Haversine formula).
double distanceBetween(Coordinates a, Coordinates b) {
  const toRadians = math.pi / 180;
  final lat = math.sin((b.latitude - a.latitude) * toRadians / 2);
  final lon = math.sin((b.longitude - a.longitude) * toRadians / 2);
  final arc =
      lat * lat +
      lon *
          lon *
          math.cos(a.latitude * toRadians) *
          math.cos(b.latitude * toRadians);
  return 12742 * math.asin(math.sqrt(arc.clamp(0.0, 1.0)));
}

/// Finds the closest representative division or district coordinate.
LocationSearchResult? findNearestLocation(
  Coordinates coordinates, {
  Set<LocationType> types = const {
    LocationType.division,
    LocationType.district,
  },
}) {
  if (!coordinates.latitude.isFinite ||
      !coordinates.longitude.isFinite ||
      coordinates.latitude.abs() > 90 ||
      coordinates.longitude.abs() > 180) {
    return null;
  }
  LocationSearchResult? nearest;
  var best = double.infinity;
  for (final location in _coordinateLocations) {
    if (!types.contains(location.type)) continue;
    final distance = distanceBetween(coordinates, location.coordinates!);
    if (distance < best) {
      nearest = location;
      best = distance;
    }
  }
  return nearest;
}

final _coordinateLocations = _buildLocations()
    .where((item) => item.coordinates != null)
    .toList();

/// Future-based counterpart of [searchLocations].
Future<List<LocationSearchResult>> searchLocationsAsync(
  String query, {
  Set<LocationType>? types,
  String? divisionId,
  String? districtId,
  int limit = 20,
}) async => searchLocations(
  query,
  types: types,
  divisionId: divisionId,
  districtId: districtId,
  limit: limit,
);

/// Future-based counterpart of [findLocation].
Future<LocationSearchResult?> findLocationAsync(
  String query, {
  Set<LocationType>? types,
}) async => findLocation(query, types: types);

/// Future-based counterpart of [validateAddress].
Future<AddressValidationResult> validateAddressAsync(Address address) async =>
    validateAddress(address);

/// Future-based counterpart of [distanceBetween].
Future<double> distanceBetweenAsync(Coordinates a, Coordinates b) async =>
    distanceBetween(a, b);

/// Future-based counterpart of [findNearestLocation].
Future<LocationSearchResult?> findNearestLocationAsync(
  Coordinates coordinates, {
  Set<LocationType> types = const {
    LocationType.division,
    LocationType.district,
  },
}) async => findNearestLocation(coordinates, types: types);
