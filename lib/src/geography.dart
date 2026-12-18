import 'dataset.dart' as data;
import 'models.dart';

/// All divisions, in upstream order.
List<Division> getDivisions() => data.divisions;

/// Districts in a division, or all districts when [divisionId] is omitted.
List<District> getDistricts([String? divisionId]) => divisionId == null
    ? data.districts
    : List.unmodifiable(
        data.districts.where((area) => area.divisionId == divisionId),
      );

/// Upazilas in a district.
List<Upazila> getUpazilas(String districtId) =>
    data.upazilasByDistrict[districtId] ?? const [];

/// Unions in an upazila.
List<Union> getUnions(String upazilaId) =>
    data.unionsByUpazila[upazilaId] ?? const [];

/// Filters postal offices by any combination of division ID, district ID or
/// name, upazila name, and postal code. Text filters are case insensitive.
List<PostCode> getPostCodes({
  String? divisionId,
  String? district,
  String? upazila,
  String? postCode,
}) {
  final districtName = district?.trim().toLowerCase();
  final districtId = data.districts
      .where(
        (item) =>
            item.name.toLowerCase() == districtName ||
            item.bnName == districtName,
      )
      .firstOrNull
      ?.id;
  final upazilaName = upazila?.trim().toLowerCase();

  return List.unmodifiable(
    data.postcodes.where(
      (item) =>
          (divisionId == null || item.divisionId == divisionId) &&
          (districtName == null ||
              item.districtId == districtName ||
              (districtId != null && item.districtId == districtId) ||
              item.district?.toLowerCase() == districtName) &&
          (upazilaName == null || item.upazila.toLowerCase() == upazilaName) &&
          (postCode == null || item.postCode == postCode),
    ),
  );
}

final _postalCodePattern = RegExp(r'^[0-9]{4}$');

/// Checks the four-digit postal code format.
bool validatePostCode(String postCode) => _postalCodePattern.hasMatch(postCode);

/// Formats an address in the selected language. Fields may be omitted.
/// Returns an empty string when an administrative ID or its hierarchy is invalid.
String formatAddress(Address address, {GeoLanguage language = GeoLanguage.en}) {
  final division = data.divisionById[address.division];
  final district = data.districtById[address.district];
  final upazila = data.upazilaById[address.upazila];
  final union = data.unionById[address.union];
  if ((address.division != null && division == null) ||
      (address.district != null && district == null) ||
      (address.upazila != null && upazila == null) ||
      (address.union != null && union == null)) {
    return '';
  }
  final parentUpazila = upazila ?? data.upazilaById[union?.upazilaId];
  final parentDistrict =
      district ?? data.districtById[parentUpazila?.districtId];
  if ((union != null && union.upazilaId != parentUpazila?.id) ||
      (parentUpazila != null &&
          parentUpazila.districtId != parentDistrict?.id) ||
      (division != null &&
          parentDistrict != null &&
          parentDistrict.divisionId != division.id)) {
    return '';
  }

  final districtAndCode = [
    if (district != null) district.label(language),
    if (address.postCode case final code? when code.trim().isNotEmpty)
      code.trim(),
  ].join('-');
  return [
    if (address.street case final street? when street.trim().isNotEmpty)
      street.trim(),
    if (union != null) union.label(language),
    if (upazila != null) upazila.label(language),
    if (districtAndCode.isNotEmpty) districtAndCode,
    if (division != null) division.label(language),
  ].join(', ');
}

/// The entire administrative hierarchy as immutable nested records.
LocationTree getLocationTree() => (
  divisions: List<DivisionBranch>.unmodifiable([
    for (final division in getDivisions())
      (
        division: division,
        districts: List<DistrictBranch>.unmodifiable([
          for (final district in getDistricts(division.id))
            (
              district: district,
              upazilas: List<UpazilaBranch>.unmodifiable([
                for (final upazila in getUpazilas(district.id))
                  (upazila: upazila, unions: getUnions(upazila.id)),
              ]),
            ),
        ]),
      ),
  ]),
);

/// Future-based counterpart of [getLocationTree].
Future<LocationTree> getLocationTreeAsync() async => getLocationTree();
