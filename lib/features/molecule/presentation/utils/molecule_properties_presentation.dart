import '../../../../l10n/app_localizations.dart';
import '../../domain/molecule_properties_model.dart';

extension MoleculePropertiesPresentation on MoleculePropertiesModel? {
  String formattedFormula(AppLocalizations l10n) =>
      this?.formula ?? l10n.dataUnavailable;

  String formattedMolecularWeight(AppLocalizations l10n) {
    final weight = this?.molecularWeight;
    return weight == null
        ? l10n.dataUnavailable
        : '$weight ${l10n.molecularWeightUnit}';
  }
}
