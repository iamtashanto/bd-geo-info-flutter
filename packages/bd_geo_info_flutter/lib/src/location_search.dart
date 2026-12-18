import 'package:bd_geo_info/bd_geo_info.dart';
// The SDK export is available across the supported Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Offline autocomplete for administrative units and postal offices.
final class LocationSearch extends StatelessWidget {
  const LocationSearch({
    super.key,
    required this.onSelected,
    this.language = GeoLanguage.en,
    this.types,
    this.divisionId,
    this.districtId,
    this.limit = 8,
    this.initialQuery,
    this.decoration = const InputDecoration(),
  });

  final ValueChanged<LocationSearchResult> onSelected;
  final GeoLanguage language;
  final Set<LocationType>? types;
  final String? divisionId;
  final String? districtId;
  final int limit;
  final String? initialQuery;
  final InputDecoration decoration;

  @override
  Widget build(BuildContext context) => Autocomplete<LocationSearchResult>(
    initialValue: initialQuery == null
        ? null
        : TextEditingValue(text: initialQuery!),
    onSelected: onSelected,
    displayStringForOption: (option) => option.label(language),
    optionsBuilder: (value) => searchLocations(
      value.text,
      types: types,
      divisionId: divisionId,
      districtId: districtId,
      limit: limit,
    ),
    fieldViewBuilder: (context, controller, focus, submit) => TextField(
      controller: controller,
      focusNode: focus,
      onSubmitted: (_) => submit(),
      decoration: decoration.copyWith(
        labelText:
            decoration.labelText ??
            (language == GeoLanguage.bn
                ? 'বাংলাদেশের ঠিকানা খুঁজুন'
                : 'Search Bangladesh locations'),
      ),
    ),
  );
}
