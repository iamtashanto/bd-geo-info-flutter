import 'package:bd_geo_info/bd_geo_info.dart';
// The SDK export is available across the supported Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Shared form field behavior for administrative selectors.
abstract class AreaSelect<T extends AdministrativeArea>
    extends StatelessWidget {
  const AreaSelect({
    super.key,
    this.value,
    this.onChanged,
    this.language = GeoLanguage.en,
    this.decoration = const InputDecoration(),
    this.validator,
    this.errorText,
  });

  /// The ID of the selected area.
  final String? value;
  final ValueChanged<T?>? onChanged;
  final GeoLanguage language;
  final InputDecoration decoration;
  final FormFieldValidator<String>? validator;
  final String? errorText;

  List<T> get options;
  String get defaultLabel;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final area in options) area.id: area};
    return SelectField(
      value: value,
      labels: {
        for (final entry in byId.entries)
          entry.key: entry.value.label(language),
      },
      onChanged: onChanged == null ? null : (id) => onChanged!(byId[id]),
      decoration: decoration.copyWith(
        labelText: decoration.labelText ?? defaultLabel,
      ),
      validator: validator,
      errorText: errorText,
    );
  }
}

/// Selects one of Bangladesh's divisions.
final class DivisionSelect extends AreaSelect<Division> {
  const DivisionSelect({
    super.key,
    super.value,
    super.onChanged,
    super.language,
    super.decoration,
    super.validator,
    super.errorText,
  });

  @override
  List<Division> get options => getDivisions();

  @override
  String get defaultLabel => language == GeoLanguage.bn ? 'বিভাগ' : 'Division';
}

/// Selects a district in [divisionId].
final class DistrictSelect extends AreaSelect<District> {
  const DistrictSelect({
    super.key,
    required this.divisionId,
    super.value,
    super.onChanged,
    super.language,
    super.decoration,
    super.validator,
    super.errorText,
  });

  final String? divisionId;

  @override
  List<District> get options =>
      divisionId == null ? const [] : getDistricts(divisionId);

  @override
  String get defaultLabel => language == GeoLanguage.bn ? 'জেলা' : 'District';
}

/// Selects an upazila in [districtId].
final class UpazilaSelect extends AreaSelect<Upazila> {
  const UpazilaSelect({
    super.key,
    required this.districtId,
    super.value,
    super.onChanged,
    super.language,
    super.decoration,
    super.validator,
    super.errorText,
  });

  final String? districtId;

  @override
  List<Upazila> get options =>
      districtId == null ? const [] : getUpazilas(districtId!);

  @override
  String get defaultLabel => language == GeoLanguage.bn ? 'উপজেলা' : 'Upazila';
}

/// Selects a union in [upazilaId].
final class UnionSelect extends AreaSelect<Union> {
  const UnionSelect({
    super.key,
    required this.upazilaId,
    super.value,
    super.onChanged,
    super.language,
    super.decoration,
    super.validator,
    super.errorText,
  });

  final String? upazilaId;

  @override
  List<Union> get options =>
      upazilaId == null ? const [] : getUnions(upazilaId!);

  @override
  String get defaultLabel => language == GeoLanguage.bn ? 'ইউনিয়ন' : 'Union';
}

/// Selects a postal code from a list of postal offices. Offices sharing a
/// code are grouped under one menu item.
final class PostOfficeSelect extends StatelessWidget {
  const PostOfficeSelect({
    super.key,
    required this.offices,
    this.value,
    this.onChanged,
    this.language = GeoLanguage.en,
    this.decoration = const InputDecoration(),
    this.validator,
    this.errorText,
  });

  final List<PostCode> offices;
  final String? value;
  final ValueChanged<String?>? onChanged;
  final GeoLanguage language;
  final InputDecoration decoration;
  final FormFieldValidator<String>? validator;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final grouped = <String, Set<String>>{};
    for (final office in offices) {
      grouped.putIfAbsent(office.postCode, () => {}).add(office.postOffice);
    }

    return SelectField(
      value: value,
      labels: {
        for (final entry in grouped.entries)
          entry.key: '${entry.key} · ${entry.value.join(', ')}',
      },
      onChanged: onChanged,
      decoration: decoration.copyWith(
        labelText:
            decoration.labelText ??
            (language == GeoLanguage.bn ? 'পোস্টকোড' : 'Postal code'),
      ),
      validator: validator,
      errorText: errorText,
    );
  }
}

/// Used internally by the address widgets.
final class SelectField extends StatelessWidget {
  const SelectField({
    required this.value,
    required this.labels,
    required this.onChanged,
    required this.decoration,
    required this.validator,
    required this.errorText,
  });

  final String? value;
  final Map<String, String> labels;
  final ValueChanged<String?>? onChanged;
  final InputDecoration decoration;
  final FormFieldValidator<String>? validator;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final selected = labels.containsKey(value) ? value : null;
    return DropdownButtonFormField<String>(
      initialValue: selected,
      isExpanded: true,
      decoration: decoration,
      forceErrorText: errorText,
      validator: validator,
      items: [
        for (final entry in labels.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: labels.isEmpty ? null : onChanged,
    );
  }
}
