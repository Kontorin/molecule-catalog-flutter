import '../../domain/molecule_model.dart';
import '../../domain/molecule_page_model.dart';
import '../../domain/molecule_properties_model.dart';
import '../dto/stored_molecule_dto.dart';
import '../dto/stored_molecule_page_dto.dart';

extension StoredMoleculeDtoMapper on StoredMoleculeDto {
  MoleculeModel toModel() => MoleculeModel(
    id: id,
    name: name,
    imageUrl: imageUrl,
    properties: properties == null
        ? null
        : MoleculePropertiesModel(
            formula: properties!.formula,
            molecularWeight: properties!.molecularWeight,
          ),
  );
}

extension MoleculeStorageMapper on MoleculeModel {
  StoredMoleculeDto toStored() => StoredMoleculeDto(
    id: id,
    name: name,
    imageUrl: imageUrl,
    properties: properties == null
        ? null
        : StoredMoleculePropertiesDto(
            formula: properties!.formula,
            molecularWeight: properties!.molecularWeight,
          ),
  );
}

extension StoredMoleculePageDtoMapper on StoredMoleculePageDto {
  MoleculePageModel toModel() => MoleculePageModel(
    molecules: [for (final molecule in molecules) molecule.toModel()],
    totalCount: totalCount,
    nextOffset: nextOffset,
    fromCache: true,
  );
}

extension MoleculePageStorageMapper on MoleculePageModel {
  StoredMoleculePageDto toStored() => StoredMoleculePageDto(
    molecules: [for (final molecule in molecules) molecule.toStored()],
    totalCount: totalCount,
    nextOffset: nextOffset,
  );
}
