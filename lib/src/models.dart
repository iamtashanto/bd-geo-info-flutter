/// Language for display names and formatted addresses.
enum GeoLanguage { en, bn }

/// A named administrative unit in the upstream dataset.
sealed class AdministrativeArea {
  const AdministrativeArea({
    required this.id,
    required this.name,
    required this.bnName,
    this.url,
  });

  final String id;
  final String name;
  final String bnName;

  /// The website as supplied by the original dataset, when available.
  final String? url;

  String label([GeoLanguage language = GeoLanguage.en]) =>
      language == GeoLanguage.bn ? bnName : name;
}

/// Latitude and longitude in decimal degrees.
typedef Coordinates = ({double latitude, double longitude});

final class Division extends AdministrativeArea {
  const Division({
    required super.id,
    required super.name,
    required super.bnName,
    super.url,
    required this.coordinates,
  });

  final Coordinates coordinates;
}

final class District extends AdministrativeArea {
  const District({
    required super.id,
    required super.name,
    required super.bnName,
    super.url,
    required this.divisionId,
    required this.coordinates,
  });

  final String divisionId;
  final Coordinates coordinates;
}

final class Upazila extends AdministrativeArea {
  const Upazila({
    required super.id,
    required super.name,
    required super.bnName,
    super.url,
    required this.districtId,
  });

  final String districtId;
}

final class Union extends AdministrativeArea {
  const Union({
    required super.id,
    required super.name,
    required super.bnName,
    super.url,
    required this.upazilaId,
  });

  final String upazilaId;
}

/// One postal office entry. Several offices can share a postal code.
final class PostCode {
  const PostCode({
    required this.divisionId,
    required this.districtId,
    this.district,
    required this.upazila,
    required this.postOffice,
    required this.postCode,
  });

  final String divisionId;
  final String? districtId;
  final String? district;
  final String upazila;
  final String postOffice;
  final String postCode;
}

enum PlaceKind { village, town, market, island, beach, area }

/// A named settlement or landmark outside the administrative hierarchy.
final class Place {
  const Place({
    required this.name,
    required this.bnName,
    required this.kind,
    required this.coordinates,
    required this.districtId,
    required this.upazilaId,
  });

  final String name;
  final String bnName;
  final PlaceKind kind;
  final Coordinates coordinates;
  final String districtId;

  /// May be absent for places such as some city areas.
  final String? upazilaId;

  String label([GeoLanguage language = GeoLanguage.en]) =>
      language == GeoLanguage.bn ? bnName : name;
}

enum LocationType { division, district, upazila, union, postcode }

/// An administrative or postal entry returned by a search.
final class LocationSearchResult {
  LocationSearchResult({
    required this.id,
    required this.type,
    required this.name,
    required this.bnName,
    required Iterable<String> path,
    this.divisionId,
    this.districtId,
    this.upazilaId,
    this.postCode,
    this.postOffice,
    this.coordinates,
  }) : path = List.unmodifiable(path);

  final String id;
  final LocationType type;
  final String name;
  final String bnName;
  final String? divisionId;
  final String? districtId;
  final String? upazilaId;
  final String? postCode;
  final String? postOffice;
  final Coordinates? coordinates;

  /// Names from the division down to the matching location.
  final List<String> path;

  String label([GeoLanguage language = GeoLanguage.en]) =>
      language == GeoLanguage.bn ? bnName : name;
}

/// An upazila and its immediate unions.
typedef UpazilaBranch = ({Upazila upazila, List<Union> unions});

/// A district and its upazilas.
typedef DistrictBranch = ({District district, List<UpazilaBranch> upazilas});

/// A division and its districts.
typedef DivisionBranch = ({Division division, List<DistrictBranch> districts});

/// Division → district → upazila → union hierarchy.
typedef LocationTree = ({List<DivisionBranch> divisions});

/// Optional address fields. Administrative fields accept IDs or exact names
/// during validation. Use IDs when formatting an address.
final class Address {
  const Address({
    this.division,
    this.district,
    this.upazila,
    this.union,
    this.postCode,
    this.street,
  });

  final String? division;
  final String? district;
  final String? upazila;
  final String? union;
  final String? postCode;
  final String? street;
}

enum AddressField { division, district, upazila, union, postCode, street }

final class AddressValidationResult {
  AddressValidationResult(Map<AddressField, String> errors)
    : errors = Map.unmodifiable(errors);

  final Map<AddressField, String> errors;
  bool get valid => errors.isEmpty;
}
