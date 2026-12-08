import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../common/network/load_exception.dart';
import '../../../../mechanism/domain/i_mechanism_repository.dart';
import '../../../domain/i_molecule_repository.dart';
import 'molecule_detail_state.dart';

class MoleculeDetailCubit extends Cubit<MoleculeDetailState> {
  MoleculeDetailCubit(this._repository, this._mechanismRepository)
    : super(const MoleculeDetailInitial());

  final IMoleculeRepository _repository;
  final IMechanismRepository _mechanismRepository;
  int _requestId = 0;

  Future<void> load(String id) async {
    if (isClosed) return;
    final requestId = ++_requestId;
    emit(const MoleculeDetailInitial());
    final mechanisms = _fetchMechanisms(id);
    try {
      final molecule = await _repository.getMolecule(id);
      if (isClosed || requestId != _requestId) return;
      if (molecule == null) {
        emit(const MoleculeDetailNotFound());
        return;
      }
      emit(
        MoleculeDetailLoaded(
          molecule: molecule,
          mechanismsState: const MoleculeMechanismsLoading(),
        ),
      );
      final mechanismsState = await mechanisms;
      if (isClosed || requestId != _requestId) return;
      emit(
        MoleculeDetailLoaded(
          molecule: molecule,
          mechanismsState: mechanismsState,
        ),
      );
    } on LoadException catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(MoleculeDetailFailure(error));
    }
  }

  Future<void> retryMechanisms() async {
    if (isClosed) return;
    final current = state;
    if (current is! MoleculeDetailLoaded ||
        current.mechanismsState is! MoleculeMechanismsFailure) {
      return;
    }
    final requestId = _requestId;
    emit(
      MoleculeDetailLoaded(
        molecule: current.molecule,
        mechanismsState: const MoleculeMechanismsLoading(),
      ),
    );
    final mechanismsState = await _fetchMechanisms(current.molecule.id);
    if (isClosed || requestId != _requestId) return;
    emit(
      MoleculeDetailLoaded(
        molecule: current.molecule,
        mechanismsState: mechanismsState,
      ),
    );
  }

  Future<MoleculeMechanismsState> _fetchMechanisms(String id) async {
    try {
      return MoleculeMechanismsLoaded(
        await _mechanismRepository.getMechanismsForMolecule(id),
      );
    } on LoadException catch (error) {
      return MoleculeMechanismsFailure(error);
    }
  }
}
