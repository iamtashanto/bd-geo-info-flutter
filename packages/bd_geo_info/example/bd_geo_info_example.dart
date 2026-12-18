import 'package:bd_geo_info/bd_geo_info.dart';

void main() {
  final dhaka = findLocation('ঢাকা', types: {LocationType.district})!;
  print(dhaka.path.join(' / '));

  final offices = getPostCodes(district: dhaka.id, postCode: '1205');
  for (final office in offices) {
    print('${office.postOffice} ${office.postCode}');
  }

  const address = Address(
    division: '2',
    district: '1',
    upazila: '1',
    union: '1',
    postCode: '3530',
    street: 'Road 2',
  );
  print(formatAddress(address, language: GeoLanguage.bn));

  final places = getPlaces(query: 'Kuakata', limit: 1);
  for (final place in places) {
    print('${place.bnName} ${place.coordinates}');
  }
  if (places.isNotEmpty) print(placesAttribution);
}
