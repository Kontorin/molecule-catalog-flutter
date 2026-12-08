import 'package:flutter_test/flutter_test.dart';
import 'package:molecule_catalog_flutter/features/molecule/data/dto/molecule_dto.dart';
import 'package:molecule_catalog_flutter/features/molecule/data/mappers/molecule_mapper.dart';
import 'package:molecule_catalog_flutter/features/molecule/presentation/utils/molecule_presentation.dart';

void main() {
  test('missing fields stay null and the view falls back to the ID', () {
    final molecule = MoleculeDto.fromJson({'molecule_chembl_id': 'CHEMBL1'})
        .toModel();
    expect(molecule.name, isNull);
    expect(molecule.properties, isNull);
    expect(molecule.imageUrl, isNull);
    expect(molecule.displayName, 'CHEMBL1');
  });

  test('zero is a real numeric value, not missing data', () {
    final molecule = MoleculeDto.fromJson({
      'molecule_chembl_id': 'CHEMBL1',
      'pref_name': '  Test  ',
      'molecule_properties': {'full_mwt': '0', 'full_molformula': '  '},
    }).toModel();
    expect(molecule.name, 'Test');
    expect(molecule.properties!.molecularWeight, 0.0);
    expect(molecule.properties!.formula, isNull);
  });

  test('compact list data preserves images without downloading structures', () {
    final molecule = MoleculeDto.fromJson({
      'molecule_chembl_id': 'CHEMBL25',
      'structure_type': 'MOL',
      'molecule_properties': {
        'full_mwt': '180.16',
        'full_molformula': 'C9H8O4',
      },
    }).toModel();
    expect(molecule.properties!.molecularWeight, 180.16);
    expect(molecule.properties!.formula, 'C9H8O4');
    expect(Uri.parse(molecule.imageUrl!).path, endsWith('/image/CHEMBL25.svg'));
  });
}
