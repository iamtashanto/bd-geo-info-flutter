import 'package:bd_geo_info/bd_geo_info.dart';
import 'package:test/test.dart';

void main() {
  test('preserves the complete administrative hierarchy and postal data', () {
    final tree = getLocationTree();
    final districts = tree.divisions
        .expand((entry) => entry.districts)
        .toList();
    final upazilas = districts.expand((entry) => entry.upazilas).toList();
    expect(getDivisions(), hasLength(8));
    expect(districts, hasLength(64));
    expect(upazilas, hasLength(610));
    expect(upazilas.expand((entry) => entry.unions), hasLength(4540));
    expect(getPostCodes(), hasLength(1324));
    for (final entry in tree.divisions) {
      for (final child in entry.districts) {
        expect(child.district.divisionId, entry.division.id);
        for (final descendant in child.upazilas) {
          expect(descendant.upazila.districtId, child.district.id);
          expect(
            descendant.unions.map((area) => area.upazilaId),
            everyElement(descendant.upazila.id),
          );
        }
      }
    }
    expect(() => tree.divisions.clear(), throwsUnsupportedError);
    expect(getUnions('missing'), isEmpty);
    expect(getDistricts('missing'), isEmpty);
    expect(getUpazilas('missing'), isEmpty);
  });

  test('looks up bilingual labels, postal offices', () {
    final dhaka = getDivisions().singleWhere((division) => division.id == '3');
    expect(dhaka.label(), 'Dhaka');
    expect(dhaka.label(GeoLanguage.bn), 'ঢাকা');
    expect(
      getPostCodes(district: 'ঢাকা', upazila: 'dhanmondi', postCode: '1209'),
      isNotEmpty,
    );
    expect(getPostCodes(district: 'Dhaka', postCode: '1205'), isNotEmpty);
    expect(getPostCodes(divisionId: '1', district: '47'), isEmpty);
    expect(
      getPostCodes().map((office) => office.postCode).toSet().length,
      1324,
    );
  });

  test(
    'searches Bangla, full-width English, aliases, IDs and postal codes',
    () async {
      expect(findLocation('ঢাকা')?.type, LocationType.division);
      expect(findLocation('Ｄｈａｋａ')?.name, 'Dhaka');
      expect(findLocation('Chittagong')?.name, 'Chattagram');
      expect(findLocation('Cumilla', types: {LocationType.district})?.id, '1');
      expect(
        findLocation('1205', types: {LocationType.postcode})?.postCode,
        '1205',
      );
      expect(searchLocations('Dhaka', districtId: '1'), isEmpty);
      expect(
        searchLocations('Dhaka', districtId: '47', limit: 1).single.id,
        '47',
      );
      expect(searchLocations('---'), isEmpty);
      expect(searchLocations('Dhaka', limit: 0), isEmpty);
      expect((await findLocationAsync('Dhaka'))?.name, 'Dhaka');
      expect((await getLocationTreeAsync()).divisions, hasLength(8));
    },
  );

  test('formats and validates addresses and catches invalid relationships', () {
    const address = Address(
      division: '2',
      district: '1',
      upazila: '1',
      union: '1',
      postCode: '3530',
      street: ' Road 27 ',
    );
    expect(
      formatAddress(address),
      'Road 27, Subil, Debidwar, Comilla-3530, Chattagram',
    );
    expect(
      formatAddress(address, language: GeoLanguage.bn),
      'Road 27, সুবিল, দেবিদ্বার, কুমিল্লা-3530, চট্টগ্রাম',
    );
    expect(formatAddress(const Address(division: '3', union: '1')), isEmpty);
    expect(formatAddress(const Address(street: 'Road 27')), 'Road 27');
    expect(
      validateAddress(
        const Address(division: 'Chittagong', district: 'কুমিল্লা'),
      ).valid,
      isTrue,
    );
    expect(
      validateAddress(const Address(division: '3', union: '1')).errors,
      contains(AddressField.union),
    );
    expect(
      validateAddress(const Address(district: 'Dhak')).errors,
      contains(AddressField.district),
    );
    expect(
      validateAddress(const Address(district: '47', postCode: '1205')).valid,
      isTrue,
    );
    expect(
      validateAddress(const Address(district: '1', postCode: '1205')).errors,
      contains(AddressField.postCode),
    );
    expect(validateAddress(const Address(postCode: '0000')).valid, isFalse);
    expect(validatePostCode('1205'), isTrue);
    expect(validatePostCode('12055'), isFalse);
    expect(validatePostCode('1205\n'), isFalse);
  });

  test('searches the full places snapshot and combines geographic filters', () {
    final place = getPlaces(query: 'কুয়াকাটা', limit: 1).single;
    expect(place.name.toLowerCase(), 'kuakata');
    expect(getPlaces(query: 'Ｋｕａｋａｔａ', limit: 1).single.name, place.name);
    expect(
      getPlaces(districtId: place.districtId, query: place.name),
      isNotEmpty,
    );
    expect(getPlaces(upazilaId: '1', districtId: '47'), isEmpty);
    expect(getPlaces(kind: PlaceKind.beach, limit: 500), hasLength(5));
    expect(getPlaces(limit: 1000), hasLength(500));
    expect(getPlaces(query: '?'), isEmpty);
    expect(placesAttribution, contains('CC BY 4.0'));
  });

  test(
    'computes distances and locates the nearest representative coordinate',
    () {
      const dhaka = (latitude: 23.8103, longitude: 90.4125);
      const chattogram = (latitude: 22.3569, longitude: 91.7832);
      expect(distanceBetween(dhaka, dhaka), 0);
      expect(distanceBetween(dhaka, chattogram), closeTo(213.95, 0.1));
      expect(
        findNearestLocation(dhaka, types: {LocationType.district})?.name,
        'Dhaka',
      );
      expect(findNearestLocation(dhaka, types: {LocationType.union}), isNull);
      expect(findNearestLocation((latitude: 91, longitude: 90)), isNull);
    },
  );
}
