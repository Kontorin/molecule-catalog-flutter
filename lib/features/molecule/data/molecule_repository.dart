import '../../../common/network/load_exception.dart';
import '../domain/i_molecule_repository.dart';
import '../domain/molecule_model.dart';
import '../domain/molecule_page_model.dart';
import 'data_sources/i_molecule_data_source.dart';
import 'data_sources/i_local_molecule_data_source.dart';
import 'mappers/molecule_mapper.dart';
import 'mappers/molecule_page_mapper.dart';
import 'mappers/stored_molecule_mapper.dart';
import 'molecule_page_size.dart';

class MoleculeRepository implements IMoleculeRepository {
  MoleculeRepository(this._dataSource, this._local);

  final IMoleculeDataSource _dataSource;
  final ILocalMoleculeDataSource _local;

  @override
  Future<MoleculePageModel> getMolecules({
    String query = '',
    int offset = 0,
  }) async {
    final MoleculePageModel page;
    try {
      page = (await _dataSource.getMolecules(
        query: query,
        offset: offset,
      )).toModel();
    } on LoadException catch (error) {
      if (error is! NetworkLoadException && error is! TimeoutLoadException) {
        rethrow;
      }
      final stored = await _local.getPage(
        query: query,
        offset: offset,
        limit: moleculePageSize,
      );
      if (stored == null) rethrow;
      return stored.toModel();
    }

    try {
      await _local.savePage(
        query: query,
        offset: offset,
        limit: moleculePageSize,
        page: page.toStored(),
      );
    } on Object {
      // A storage failure must not hide a successful network response.
    }
    return page;
  }

  @override
  Future<MoleculeModel?> getMolecule(String id) async {
    try {
      final molecule = await _dataSource.getMolecule(id);
      return molecule.toModel();
    } on NotFoundLoadException {
      return null;
    }
  }
}
