import 'molecule_properties_model.dart';

class MoleculeModel {
  const MoleculeModel({
    required this.id,
    this.name,
    this.imageUrl,
    this.properties,
  });

  final String id;
  final String? name;
  final String? imageUrl;
  final MoleculePropertiesModel? properties;
}
