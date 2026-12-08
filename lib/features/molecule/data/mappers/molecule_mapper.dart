import '../../../../common/network/dio_client.dart';
import '../../domain/molecule_model.dart';
import '../../domain/molecule_properties_model.dart';
import '../dto/molecule_dto.dart';
import '../dto/molecule_properties_dto.dart';

extension MoleculeDtoMapper on MoleculeDto {
  MoleculeModel toModel() => MoleculeModel(
    id: id,
    name: _nonBlank(name),
    imageUrl: structureType == 'MOL'
        ? Uri.parse(DioClient.baseUrl)
              .resolve('image/${Uri.encodeComponent(id)}.svg')
              .replace(queryParameters: {'dimensions': '300'})
              .toString()
        : null,
    properties: properties?.toModel(),
  );
}

extension _MoleculePropertiesDtoMapper on MoleculePropertiesDto {
  MoleculePropertiesModel toModel() => MoleculePropertiesModel(
    formula: _nonBlank(formula),
    molecularWeight: double.tryParse(molecularWeight ?? ''),
  );
}

String? _nonBlank(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
