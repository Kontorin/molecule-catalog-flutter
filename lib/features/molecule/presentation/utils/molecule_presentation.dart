import '../../domain/molecule_model.dart';

extension MoleculePresentation on MoleculeModel {
  String get displayName => name ?? id;
}
