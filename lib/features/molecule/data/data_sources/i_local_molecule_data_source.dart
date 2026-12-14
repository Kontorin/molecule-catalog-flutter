import '../dto/stored_molecule_dto.dart';
import '../dto/stored_molecule_page_dto.dart';

abstract interface class ILocalMoleculeDataSource {
  Future<StoredMoleculePageDto?> getPage({
    required String query,
    required int offset,
    required int limit,
  });

  Future<void> savePage({
    required String query,
    required int offset,
    required int limit,
    required StoredMoleculePageDto page,
  });

  Future<List<StoredMoleculeDto>> getFavorites();

  Future<void> saveFavorites(List<StoredMoleculeDto> molecules);
}
