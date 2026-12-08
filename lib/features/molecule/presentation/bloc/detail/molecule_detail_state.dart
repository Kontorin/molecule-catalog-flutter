import '../../../../../common/network/load_exception.dart';
import '../../../../mechanism/domain/mechanism_model.dart';
import '../../../domain/molecule_model.dart';

sealed class MoleculeDetailState {
  const MoleculeDetailState();
}

final class MoleculeDetailInitial extends MoleculeDetailState {
  const MoleculeDetailInitial();
}

final class MoleculeDetailLoaded extends MoleculeDetailState {
  const MoleculeDetailLoaded({
    required this.molecule,
    required this.mechanismsState,
  });

  final MoleculeModel molecule;
  final MoleculeMechanismsState mechanismsState;
}

final class MoleculeDetailNotFound extends MoleculeDetailState {
  const MoleculeDetailNotFound();
}

final class MoleculeDetailFailure extends MoleculeDetailState {
  const MoleculeDetailFailure(this.error);
  final LoadException error;
}

sealed class MoleculeMechanismsState {
  const MoleculeMechanismsState();
}

final class MoleculeMechanismsLoading extends MoleculeMechanismsState {
  const MoleculeMechanismsLoading();
}

final class MoleculeMechanismsLoaded extends MoleculeMechanismsState {
  MoleculeMechanismsLoaded(List<MechanismModel> mechanisms)
    : mechanisms = List.unmodifiable(mechanisms);
  final List<MechanismModel> mechanisms;
}

final class MoleculeMechanismsFailure extends MoleculeMechanismsState {
  const MoleculeMechanismsFailure(this.error);
  final LoadException error;
}
