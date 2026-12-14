// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_molecule_page_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoredMoleculePageDto _$StoredMoleculePageDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StoredMoleculePageDto', json, ($checkedConvert) {
  final val = StoredMoleculePageDto(
    molecules: $checkedConvert(
      'molecules',
      (v) => (v as List<dynamic>)
          .map((e) => StoredMoleculeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    totalCount: $checkedConvert('totalCount', (v) => (v as num).toInt()),
    nextOffset: $checkedConvert('nextOffset', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$StoredMoleculePageDtoToJson(
  StoredMoleculePageDto instance,
) => <String, dynamic>{
  'molecules': instance.molecules.map((e) => e.toJson()).toList(),
  'totalCount': instance.totalCount,
  'nextOffset': instance.nextOffset,
};
