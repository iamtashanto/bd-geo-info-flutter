# BD Geo Info for Dart and Flutter

Look up Bangladesh administrative areas, post offices, and landmarks in Bangla and English. The library works offline on Dart VM and web, including Flutter. It ships its own snapshot of the data from [bd-geo-info 5.3.2 for npm](https://www.npmjs.com/package/bd-geo-info/v/5.3.2).

```sh
dart pub add bd_geo_info
```

Use `flutter pub add bd_geo_info` in a Flutter app, or install [bd_geo_info_flutter](https://pub.dev/packages/bd_geo_info_flutter) for ready-to-use Material widgets and the same Dart API.

```dart
import 'package:bd_geo_info/bd_geo_info.dart';

void main() {
  final dhaka = findLocation('ঢাকা', types: {LocationType.district})!;
  final upazilas = getUpazilas(dhaka.id);
  print(upazilas.map((area) => area.label(GeoLanguage.bn)).toList());

  final offices = getPostCodes(district: dhaka.id, postCode: '1205');
  print(offices.map((office) => office.postOffice).toList());

  final places = getPlaces(query: 'কুয়াকাটা', limit: 1);
  print(places.first.coordinates);
  print(placesAttribution);
}
```

[Official packages and examples](https://bdgeoinfo.tashanto.com/packages) · [Data and downloads](https://bdgeoinfo.tashanto.com/data)

## API

| Function | Use |
| --- | --- |
| `getDivisions()`, `getDistricts([divisionId])` | List all divisions or districts, or filter districts by division. |
| `getUpazilas(districtId)`, `getUnions(upazilaId)` | Traverse the next administrative level using upstream IDs. Call `label(GeoLanguage.bn)` to display Bangla. |
| `getPostCodes(divisionId:, district:, upazila:, postCode:)` | Filter postal-office entries, including by district ID or name and upazila name. An unfiltered call returns every entry. |
| `searchLocations(query, types:, divisionId:, districtId:, limit:)`, `findLocation(query, types:)` | Search by Bangla or English name, area ID, or postal code, with aliases and exact/prefix/substring ranking. |
| `getLocationTree()` | Read the complete division → district → upazila → union hierarchy. |
| `getPlaces(query:, districtId:, upazilaId:, kind:, limit:)` | Find named villages, towns, markets, islands, beaches, and areas, with coordinates. |
| `formatAddress(address, language:)` | Format all or part of an address. Use administrative IDs for this function. |
| `validateAddress(address)`, `validatePostCode(code)` | Validate area names or IDs, hierarchy, and postal code membership. The standalone postcode check validates the four-digit format. |
| `distanceBetween(a, b)`, `findNearestLocation(coordinates, types:)` | Calculate kilometers or find the nearest representative division or district point. |

The npm list and select functions map to typed Dart getters and `area.label()`. Both npm postal lookup functions map to `getPostCodes`. Search, tree, validation, distance and nearest-location calls also provide their npm-style `Async` counterparts for Future-based callers. The data is local and these Future wrappers run in the calling isolate.

## Data and attribution

See the [December 2026 data audit](https://github.com/iamtashanto/bd-geo-info/blob/main/audit/2026-12-18.md) for sources, corrections and known coverage gaps.

The embedded snapshot contains 8 divisions, 64 districts, 610 subdistrict records, including 503 official upazilas, 4,568 unions, 1,355 postal offices, and 49,831 named places. IDs are the original npm dataset keys. Numbers for administrative entries refer to this snapshot. Postal office labels are supplied in their source language.

Place names and positions include [GeoNames](https://www.geonames.org/) data under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) and curated additions from the npm project. Credit GeoNames when displaying the places. Some Bangla place names are transliterated and may differ from local spellings. The package code uses the MIT license.

## Development

Run `dart pub get`, `dart analyze`, and `dart test` from `packages/bd_geo_info`. In `packages/bd_geo_info_flutter`, run `flutter pub get`, `flutter analyze`, and `flutter test`. To test the widgets against local Dart changes, create a `pubspec_overrides.yaml` beside the Flutter pubspec with `dependency_overrides: {bd_geo_info: {path: ../bd_geo_info}}`.

To refresh the embedded snapshot, pass the npm project's `src/data` folder to `python3 tool/import_npm_data.py`, then review the generated differences and re-run both packages' tests.
