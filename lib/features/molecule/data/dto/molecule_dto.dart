import 'package:json_annotation/json_annotation.dart';

import 'molecule_properties_dto.dart';

part 'molecule_dto.g.dart';

@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class MoleculeDto {
  const MoleculeDto({
    required this.id,
    this.name,
    this.properties,
    this.structureType,
  });

  factory MoleculeDto.fromJson(Map<String, dynamic> json) =>
      _$MoleculeDtoFromJson(json);

  @JsonKey(name: 'molecule_chembl_id', required: true, disallowNullValue: true)
  final String id;
  @JsonKey(name: 'pref_name')
  final String? name;
  @JsonKey(name: 'molecule_properties')
  final MoleculePropertiesDto? properties;
  final String? structureType;
}
