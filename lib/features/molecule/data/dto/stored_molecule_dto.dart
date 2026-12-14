import 'package:json_annotation/json_annotation.dart';

part 'stored_molecule_dto.g.dart';

@JsonSerializable(createToJson: true, explicitToJson: true, checked: true)
class StoredMoleculeDto {
  const StoredMoleculeDto({
    required this.id,
    this.name,
    this.imageUrl,
    this.properties,
  });

  factory StoredMoleculeDto.fromJson(Map<String, dynamic> json) =>
      _$StoredMoleculeDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredMoleculeDtoToJson(this);

  final String id;
  final String? name;
  final String? imageUrl;
  final StoredMoleculePropertiesDto? properties;
}

@JsonSerializable(createToJson: true, checked: true)
class StoredMoleculePropertiesDto {
  const StoredMoleculePropertiesDto({this.formula, this.molecularWeight});

  factory StoredMoleculePropertiesDto.fromJson(Map<String, dynamic> json) =>
      _$StoredMoleculePropertiesDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredMoleculePropertiesDtoToJson(this);

  final String? formula;
  final double? molecularWeight;
}
