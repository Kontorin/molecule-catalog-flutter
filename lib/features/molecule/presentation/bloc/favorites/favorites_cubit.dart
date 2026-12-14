import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../common/platform/export_result.dart';
import '../../../domain/i_favorites_repository.dart';
import '../../../domain/molecule_model.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository)
    : super(FavoritesState(molecules: [], isLoading: true));

  final IFavoritesRepository _repository;
  bool _loading = false;
  bool _loaded = false;

  Future<void> load() async {
    if (isClosed || _loading || state.isSaving) return;
    _loading = true;
    emit(FavoritesState(molecules: state.molecules, isLoading: true));
    try {
      final molecules = await _repository.getAll();
      if (isClosed) return;
      _loaded = true;
      emit(FavoritesState(molecules: molecules));
    } on Object {
      if (isClosed) return;
      emit(FavoritesState(molecules: state.molecules, hasError: true));
    } finally {
      _loading = false;
    }
  }

  bool contains(String id) =>
      state.molecules.any((molecule) => molecule.id == id);

  Future<bool> toggle(MoleculeModel molecule) async {
    if (isClosed || !_loaded || _loading || state.isSaving) return false;
    final previous = state.molecules;
    final next = contains(molecule.id)
        ? [
            for (final item in previous)
              if (item.id != molecule.id) item,
          ]
        : [...previous, molecule];
    emit(FavoritesState(molecules: previous, isSaving: true));
    try {
      await _repository.saveAll(next);
      if (!isClosed) emit(FavoritesState(molecules: next));
      return true;
    } on Object {
      if (!isClosed) {
        // A write failure must not turn a successfully loaded list into a
        // loading error. The caller shows the failure and can retry toggle.
        emit(FavoritesState(molecules: previous));
      }
      return false;
    }
  }

  Future<ExportResult> export() => _repository.export(state.molecules);
}
