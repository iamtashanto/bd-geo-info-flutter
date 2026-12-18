import 'dart:convert';

import 'data/districts.dart';
import 'data/divisions.dart';
import 'data/postcodes.dart';
import 'data/unions.dart';
import 'data/upazilas.dart';
import 'models.dart';

typedef _Row = Map<String, dynamic>;

List<T> _decodeRows<T>(String payload, String key, T Function(_Row) read) {
  final data = jsonDecode(payload) as _Row;
  return List.unmodifiable((data[key] as List).cast<_Row>().map(read));
}

Map<String, List<T>> _decodeGroups<T>(String payload, T Function(_Row) read) {
  final data = jsonDecode(payload) as _Row;
  return {
    for (final entry in data.entries)
      entry.key: List.unmodifiable(
        (entry.value as List).cast<_Row>().map(read),
      ),
  };
}

Coordinates _coordinates(_Row row) => (
  latitude: double.parse(row['lat'] as String),
  longitude: double.parse(row['long'] as String),
);

final divisions = _decodeRows(
  divisionsJson,
  'divisions',
  (row) => Division(
    id: row['id'] as String,
    name: row['name'] as String,
    bnName: row['bn_name'] as String,
    url: row['url'] as String?,
    coordinates: _coordinates(row),
  ),
);

final districts = _decodeRows(
  districtsJson,
  'districts',
  (row) => District(
    id: row['id'] as String,
    name: row['name'] as String,
    bnName: row['bn_name'] as String,
    url: row['url'] as String?,
    divisionId: row['division_id'] as String,
    coordinates: _coordinates(row),
  ),
);

final upazilasByDistrict = _decodeGroups(
  upazilasJson,
  (row) => Upazila(
    id: row['id'] as String,
    name: row['name'] as String,
    bnName: row['bn_name'] as String,
    url: row['url'] as String?,
    districtId: row['district_id'] as String,
  ),
);

final unionsByUpazila = _decodeGroups(
  unionsJson,
  (row) => Union(
    id: row['id'] as String,
    name: row['name'] as String,
    bnName: row['bn_name'] as String,
    url: row['url'] as String?,
    upazilaId: row['upazilla_id'] as String,
  ),
);

final postcodes = _decodeRows(
  postcodesJson,
  'postcodes',
  (row) => PostCode(
    divisionId: row['division_id'] as String,
    districtId: row['district_id'] as String?,
    district: row['district'] as String?,
    upazila: row['upazila'] as String,
    postOffice: row['postOffice'] as String,
    postCode: row['postCode'] as String,
  ),
);

final divisionById = {for (final area in divisions) area.id: area};
final districtById = {for (final area in districts) area.id: area};
final upazilaById = {
  for (final areas in upazilasByDistrict.values)
    for (final area in areas) area.id: area,
};
final unionById = {
  for (final areas in unionsByUpazila.values)
    for (final area in areas) area.id: area,
};
