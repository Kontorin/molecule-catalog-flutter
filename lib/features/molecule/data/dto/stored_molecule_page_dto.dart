import 'package:json_annotation/json_annotation.dart';

import 'stored_molecule_dto.dart';

part 'stored_molecule_page_dto.g.dart';

@JsonSerializable(createToJson: true, explicitToJson: true, checked: true)
class StoredMoleculePageDto {
  const StoredMoleculePageDto({
    required this.molecules,
    required this.totalCount,
    required this.nextOffset,
  });

  factory StoredMoleculePageDto.fromJson(Map<String, dynamic> json) =>
      _$StoredMoleculePageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StoredMoleculePageDtoToJson(this);

  final List<StoredMoleculeDto> molecules;
  final int totalCount;
  final int? nextOffset;
}
