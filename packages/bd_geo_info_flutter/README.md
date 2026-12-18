# BD Geo Info for Flutter

Material widgets for Bangladesh addresses, backed by the offline [bd_geo_info](https://pub.dev/packages/bd_geo_info) Dart library. Use cascading division, district, upazila, and union selectors, a postal office picker, or a searchable autocomplete in English or Bangla.

```sh
flutter pub add bd_geo_info_flutter
```

Import the widget package to use both the widgets and the Dart lookup API.

```dart
import 'package:bd_geo_info_flutter/bd_geo_info_flutter.dart';

AddressForm(
  language: GeoLanguage.bn,
  requiredFields: const {AddressField.division, AddressField.district},
  onSubmitted: (address) {
    final label = formatAddress(address, language: GeoLanguage.bn);
    // Save or display the formatted address.
    print(label);
  },
);
```

Set `initialAddress` with area IDs to prefill an address. Callbacks also return IDs, and changing a parent clears its dependent selections. The form supports field labels, custom validators, errors, and optional union, postal code, and street fields. Style the widgets through Material's theme or supply an `InputDecoration` on an individual control.

```dart
LocationSearch(
  language: GeoLanguage.bn,
  types: const {LocationType.district, LocationType.upazila},
  onSelected: (location) {
    print(location.path.join(' / '));
  },
);
```

Use `DivisionSelect`, `DistrictSelect`, `UpazilaSelect`, `UnionSelect`, and `PostOfficeSelect` individually when you manage the selected values in your own form. See [the example](https://github.com/iamtashanto/bd-geo-info-flutter/blob/main/packages/bd_geo_info_flutter/example/main.dart) for a complete screen.

When your app displays results from `getPlaces`, credit [GeoNames](https://www.geonames.org/) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Administrative IDs come from the original bd-geo-info dataset.
