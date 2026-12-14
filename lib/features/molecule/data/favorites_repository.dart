import 'dart:convert';

import '../../../common/platform/file_export.dart';
import '../domain/i_favorites_repository.dart';
import '../domain/molecule_model.dart';
import 'data_sources/i_local_molecule_data_source.dart';
import 'mappers/stored_molecule_mapper.dart';

class FavoritesRepository implements IFavoritesRepository {
  FavoritesRepository(this._local);

  final ILocalMoleculeDataSource _local;

  static const String _fileName = 'molecule_favorites.json';

  @override
  Future<List<MoleculeModel>> getAll() async => [
    for (final molecule in await _local.getFavorites()) molecule.toModel(),
  ];

  @override
  Future<void> saveAll(List<MoleculeModel> molecules) => _local.saveFavorites([
    for (final molecule in molecules) molecule.toStored(),
  ]);

  @override
  Future<ExportResult> export(List<MoleculeModel> molecules) async {
    try {
      final content = const JsonEncoder.withIndent('  ').convert([
        for (final molecule in molecules) molecule.toStored().toJson(),
      ]);
      return await exportTextFile(_fileName, '$content\n');
    } on Object catch (error) {
      return ExportFailed(error.toString());
    }
  }
}
