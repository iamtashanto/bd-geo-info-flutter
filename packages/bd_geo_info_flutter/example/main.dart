import 'package:bd_geo_info_flutter/bd_geo_info_flutter.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: AddressExample()));

class AddressExample extends StatefulWidget {
  const AddressExample({super.key});

  @override
  State<AddressExample> createState() => _AddressExampleState();
}

class _AddressExampleState extends State<AddressExample> {
  String? output;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bangladesh address')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        LocationSearch(
          onSelected: (result) =>
              setState(() => output = result.path.join(' / ')),
        ),
        const SizedBox(height: 24),
        AddressForm(
          requiredFields: const {AddressField.division, AddressField.district},
          onSubmitted: (address) =>
              setState(() => output = formatAddress(address)),
        ),
        if (output case final text?) ...[
          const SizedBox(height: 16),
          SelectableText(text),
        ],
      ],
    ),
  );
}
