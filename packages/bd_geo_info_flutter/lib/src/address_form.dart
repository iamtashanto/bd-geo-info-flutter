import 'package:bd_geo_info/bd_geo_info.dart';
// The SDK export is available across the supported Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'selects.dart';

/// A Material form with cascading fields for a Bangladesh address.
///
/// [initialAddress] and callbacks use upstream IDs for administrative units.
/// The widget takes its styling from the surrounding Material theme.
final class AddressForm extends StatefulWidget {
  const AddressForm({
    super.key,
    this.initialAddress = const Address(),
    this.language = GeoLanguage.en,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.showUnion = true,
    this.showPostCode = true,
    this.showStreet = true,
    this.labels = const {},
    this.errors = const {},
    this.requiredFields = const {},
    this.validators = const {},
    this.autovalidateMode = AutovalidateMode.disabled,
    this.submitLabel,
    this.footer,
  });

  final Address initialAddress;
  final GeoLanguage language;
  final ValueChanged<Address>? onChanged;
  final ValueChanged<Address>? onSubmitted;
  final bool enabled;
  final bool showUnion;
  final bool showPostCode;
  final bool showStreet;
  final Map<AddressField, String> labels;
  final Map<AddressField, String> errors;
  final Set<AddressField> requiredFields;
  final Map<AddressField, FormFieldValidator<String>> validators;
  final AutovalidateMode autovalidateMode;
  final String? submitLabel;
  final Widget? footer;

  @override
  State<AddressForm> createState() => _AddressFormState();
}

final class _AddressFormState extends State<AddressForm> {
  final _formKey = GlobalKey<FormState>();
  late Address _address;
  late final TextEditingController _street;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAddress;
    final division = getDivisions()
        .where((item) => item.id == initial.division)
        .firstOrNull;
    final district = division == null
        ? null
        : getDistricts(
            division.id,
          ).where((item) => item.id == initial.district).firstOrNull;
    final upazila = district == null
        ? null
        : getUpazilas(
            district.id,
          ).where((item) => item.id == initial.upazila).firstOrNull;
    final union = upazila == null
        ? null
        : getUnions(
            upazila.id,
          ).where((item) => item.id == initial.union).firstOrNull;
    final offices = _offices(district?.id, upazila?.id);
    _address = Address(
      division: division?.id,
      district: district?.id,
      upazila: upazila?.id,
      union: union?.id,
      postCode: offices.any((item) => item.postCode == initial.postCode)
          ? initial.postCode
          : null,
      street: initial.street,
    );
    _street = TextEditingController(text: initial.street);
  }

  @override
  void dispose() {
    _street.dispose();
    super.dispose();
  }

  static List<PostCode> _offices(String? district, String? upazila) {
    if (district == null) return const [];
    final name = upazila == null
        ? null
        : getUpazilas(
            district,
          ).where((item) => item.id == upazila).firstOrNull?.name;
    final matches = getPostCodes(district: district, upazila: name);
    return name != null && matches.isEmpty
        ? getPostCodes(district: district)
        : matches;
  }

  Address get _visibleAddress => Address(
    division: _address.division,
    district: _address.district,
    upazila: _address.upazila,
    union: widget.showUnion ? _address.union : null,
    postCode: widget.showPostCode ? _address.postCode : null,
    street: widget.showStreet ? _address.street : null,
  );

  void _change(AddressField field, String? value) {
    final previous = _address;
    _address = Address(
      division: field == AddressField.division ? value : previous.division,
      district: switch (field) {
        AddressField.division => null,
        AddressField.district => value,
        _ => previous.district,
      },
      upazila: switch (field) {
        AddressField.division || AddressField.district => null,
        AddressField.upazila => value,
        _ => previous.upazila,
      },
      union: switch (field) {
        AddressField.division ||
        AddressField.district ||
        AddressField.upazila => null,
        AddressField.union => value,
        _ => previous.union,
      },
      postCode: switch (field) {
        AddressField.division ||
        AddressField.district ||
        AddressField.upazila => null,
        AddressField.postCode => value,
        _ => previous.postCode,
      },
      street: field == AddressField.street ? value : previous.street,
    );
    setState(() {});
    widget.onChanged?.call(_visibleAddress);
  }

  String? _validate(AddressField field, String? value) {
    if (widget.requiredFields.contains(field) &&
        (value == null || value.trim().isEmpty)) {
      return widget.language == GeoLanguage.bn
          ? 'এই ক্ষেত্রটি আবশ্যক'
          : 'This field is required';
    }
    return widget.validators[field]?.call(value);
  }

  InputDecoration _decoration(AddressField field) =>
      InputDecoration(labelText: widget.labels[field]);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    final language = widget.language;
    final bangla = language == GeoLanguage.bn;
    return Form(
      key: _formKey,
      autovalidateMode: widget.autovalidateMode,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          DivisionSelect(
            value: _address.division,
            language: language,
            decoration: _decoration(AddressField.division),
            errorText: widget.errors[AddressField.division],
            validator: (value) => _validate(AddressField.division, value),
            onChanged: enabled
                ? (area) => _change(AddressField.division, area?.id)
                : null,
          ),
          DistrictSelect(
            divisionId: _address.division,
            value: _address.district,
            language: language,
            decoration: _decoration(AddressField.district),
            errorText: widget.errors[AddressField.district],
            validator: (value) => _validate(AddressField.district, value),
            onChanged: enabled
                ? (area) => _change(AddressField.district, area?.id)
                : null,
          ),
          UpazilaSelect(
            districtId: _address.district,
            value: _address.upazila,
            language: language,
            decoration: _decoration(AddressField.upazila),
            errorText: widget.errors[AddressField.upazila],
            validator: (value) => _validate(AddressField.upazila, value),
            onChanged: enabled
                ? (area) => _change(AddressField.upazila, area?.id)
                : null,
          ),
          if (widget.showUnion)
            UnionSelect(
              upazilaId: _address.upazila,
              value: _address.union,
              language: language,
              decoration: _decoration(AddressField.union),
              errorText: widget.errors[AddressField.union],
              validator: (value) => _validate(AddressField.union, value),
              onChanged: enabled
                  ? (area) => _change(AddressField.union, area?.id)
                  : null,
            ),
          if (widget.showPostCode)
            PostOfficeSelect(
              offices: _offices(_address.district, _address.upazila),
              value: _address.postCode,
              language: language,
              decoration: _decoration(AddressField.postCode),
              errorText: widget.errors[AddressField.postCode],
              validator: (value) => _validate(AddressField.postCode, value),
              onChanged: enabled
                  ? (value) => _change(AddressField.postCode, value)
                  : null,
            ),
          if (widget.showStreet)
            TextFormField(
              controller: _street,
              enabled: enabled,
              decoration: _decoration(AddressField.street).copyWith(
                labelText:
                    widget.labels[AddressField.street] ??
                    (bangla ? 'সড়ক ও বাড়ি' : 'Street address'),
              ),
              forceErrorText: widget.errors[AddressField.street],
              validator: (value) => _validate(AddressField.street, value),
              onChanged: (value) => _change(AddressField.street, value),
            ),
          ?widget.footer,
          if (widget.onSubmitted != null)
            FilledButton(
              onPressed: enabled
                  ? () {
                      if (_formKey.currentState!.validate()) {
                        widget.onSubmitted?.call(_visibleAddress);
                      }
                    }
                  : null,
              child: Text(
                widget.submitLabel ?? (bangla ? 'জমা দিন' : 'Submit'),
              ),
            ),
        ],
      ),
    );
  }
}
