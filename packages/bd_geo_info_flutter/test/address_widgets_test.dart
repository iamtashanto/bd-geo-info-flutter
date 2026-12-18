import 'package:bd_geo_info_flutter/bd_geo_info_flutter.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget host(Widget body) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(padding: const EdgeInsets.all(24), child: body),
  ),
);

void main() {
  testWidgets('switching the division clears dependent address selections', (
    tester,
  ) async {
    Address? changed;
    await tester.pumpWidget(
      host(
        AddressForm(
          initialAddress: const Address(
            division: '2',
            district: '1',
            upazila: '1',
            union: '1',
          ),
          onChanged: (address) => changed = address,
        ),
      ),
    );
    expect(find.text('Subil'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dhaka').last);
    await tester.pumpAndSettle();

    expect(changed?.division, '3');
    expect(changed?.district, isNull);
    expect(changed?.upazila, isNull);
    expect(changed?.union, isNull);
    expect(changed?.postCode, isNull);
    expect(find.text('Subil'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('form shows Bangla labels and validates visible fields', (
    tester,
  ) async {
    Address? submitted;
    await tester.pumpWidget(
      host(
        AddressForm(
          language: GeoLanguage.bn,
          showUnion: false,
          showPostCode: false,
          requiredFields: const {AddressField.street},
          onSubmitted: (address) => submitted = address,
        ),
      ),
    );
    expect(find.text('বিভাগ'), findsOneWidget);
    expect(find.byType(UnionSelect), findsNothing);
    expect(find.byType(PostOfficeSelect), findsNothing);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('এই ক্ষেত্রটি আবশ্যক'), findsOneWidget);
    expect(submitted, isNull);
    await tester.enterText(find.byType(TextFormField), 'Road 27');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(submitted?.street, 'Road 27');
  });

  testWidgets('standalone postal selector groups offices sharing a code', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(
      host(
        PostOfficeSelect(
          offices: const [
            PostCode(
              divisionId: '3',
              districtId: '47',
              upazila: 'Dhaka',
              postOffice: 'Office A',
              postCode: '1205',
            ),
            PostCode(
              divisionId: '3',
              districtId: '47',
              upazila: 'Dhaka',
              postOffice: 'Office B',
              postCode: '1205',
            ),
          ],
          onChanged: (code) => selected = code,
        ),
      ),
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1205 · Office A, Office B').last);
    await tester.pumpAndSettle();
    expect(selected, '1205');
  });

  testWidgets('search returns the typed district selected by its Bangla name', (
    tester,
  ) async {
    LocationSearchResult? result;
    await tester.pumpWidget(
      host(
        LocationSearch(
          language: GeoLanguage.bn,
          types: const {LocationType.district},
          onSelected: (value) => result = value,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'ঢাক');
    await tester.pumpAndSettle();
    await tester.tap(find.text('ঢাকা').last);
    await tester.pumpAndSettle();
    expect(result?.id, '47');
    expect(result?.type, LocationType.district);
  });
}
