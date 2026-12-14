import '../../../common/platform/export_result.dart';
import 'molecule_model.dart';

abstract interface class IFavoritesRepository {
  Future<List<MoleculeModel>> getAll();

  Future<void> saveAll(List<MoleculeModel> molecules);

  Future<ExportResult> export(List<MoleculeModel> molecules);
}
