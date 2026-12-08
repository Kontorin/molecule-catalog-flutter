// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'molecule_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MoleculeDto _$MoleculeDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  'MoleculeDto',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const ['molecule_chembl_id'],
      disallowNullValues: const ['molecule_chembl_id'],
    );
    final val = MoleculeDto(
      id: $checkedConvert('molecule_chembl_id', (v) => v as String),
      name: $checkedConvert('pref_name', (v) => v as String?),
      properties: $checkedConvert(
        'molecule_properties',
        (v) => v == null
            ? null
            : MoleculePropertiesDto.fromJson(v as Map<String, dynamic>),
      ),
      structureType: $checkedConvert('structure_type', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'id': 'molecule_chembl_id',
    'name': 'pref_name',
    'properties': 'molecule_properties',
    'structureType': 'structure_type',
  },
);
