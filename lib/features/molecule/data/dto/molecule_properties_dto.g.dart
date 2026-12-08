// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'molecule_properties_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MoleculePropertiesDto _$MoleculePropertiesDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'MoleculePropertiesDto',
  json,
  ($checkedConvert) {
    final val = MoleculePropertiesDto(
      formula: $checkedConvert('full_molformula', (v) => v as String?),
      molecularWeight: $checkedConvert('full_mwt', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'formula': 'full_molformula',
    'molecularWeight': 'full_mwt',
  },
);
