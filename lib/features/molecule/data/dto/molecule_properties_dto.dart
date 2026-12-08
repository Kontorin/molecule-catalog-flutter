import 'package:json_annotation/json_annotation.dart';

part 'molecule_properties_dto.g.dart';

@JsonSerializable(
  fieldRename: FieldRename.snake,
  createToJson: false,
  checked: true,
)
class MoleculePropertiesDto {
  const MoleculePropertiesDto({this.formula, this.molecularWeight});

  factory MoleculePropertiesDto.fromJson(Map<String, dynamic> json) =>
      _$MoleculePropertiesDtoFromJson(json);

  @JsonKey(name: 'full_molformula')
  final String? formula;
  @JsonKey(name: 'full_mwt')
  final String? molecularWeight;
}
