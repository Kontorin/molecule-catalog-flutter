// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_molecule_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredMoleculeDto _$StoredMoleculeDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StoredMoleculeDto', json, ($checkedConvert) {
      final val = StoredMoleculeDto(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String?),
        imageUrl: $checkedConvert('imageUrl', (v) => v as String?),
        properties: $checkedConvert(
          'properties',
          (v) => v == null
              ? null
              : StoredMoleculePropertiesDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StoredMoleculeDtoToJson(StoredMoleculeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'imageUrl': instance.imageUrl,
      'properties': instance.properties?.toJson(),
    };

StoredMoleculePropertiesDto _$StoredMoleculePropertiesDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StoredMoleculePropertiesDto', json, ($checkedConvert) {
  final val = StoredMoleculePropertiesDto(
    formula: $checkedConvert('formula', (v) => v as String?),
    molecularWeight: $checkedConvert(
      'molecularWeight',
      (v) => (v as num?)?.toDouble(),
    ),
  );
  return val;
});

Map<String, dynamic> _$StoredMoleculePropertiesDtoToJson(
  StoredMoleculePropertiesDto instance,
) => <String, dynamic>{
  'formula': instance.formula,
  'molecularWeight': instance.molecularWeight,
};
