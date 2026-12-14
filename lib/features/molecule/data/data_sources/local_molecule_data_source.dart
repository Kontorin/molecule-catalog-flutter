import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/stored_molecule_dto.dart';
import '../dto/stored_molecule_page_dto.dart';
import 'i_local_molecule_data_source.dart';

class LocalMoleculeDataSource implements ILocalMoleculeDataSource {
  LocalMoleculeDataSource(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const String _favoritesKey = 'molecule_favorites';
  static const String _pageKeyPrefix = 'molecule_page';

  static String _pageKey(String query, int offset, int limit) =>
      '${_pageKeyPrefix}_${Uri.encodeComponent(query.trim().toLowerCase())}'
      '_${offset}_$limit';

  @override
  Future<StoredMoleculePageDto?> getPage({
    required String query,
    required int offset,
    required int limit,
  }) async {
    try {
      final value = await _preferences.getString(
        _pageKey(query, offset, limit),
      );
      if (value == null) return null;
      final page = StoredMoleculePageDto.fromJson(
        jsonDecode(value) as Map<String, dynamic>,
      );
      if (page.totalCount < 0 ||
          (page.nextOffset != null && page.nextOffset! <= offset)) {
        return null;
      }
      return page;
    } on Object {
      // Old or unreadable storage is the same as an absent cached page.
      return null;
    }
  }

  @override
  Future<void> savePage({
    required String query,
    required int offset,
    required int limit,
    required StoredMoleculePageDto page,
  }) => _preferences.setString(
    _pageKey(query, offset, limit),
    jsonEncode(page.toJson()),
  );

  @override
  Future<List<StoredMoleculeDto>> getFavorites() async {
    final String? value;
    try {
      value = await _preferences.getString(_favoritesKey);
    } on TypeError {
      // An older version may have stored a value of another type.
      return [];
    }
    if (value == null) return [];
    try {
      final items = jsonDecode(value) as List<dynamic>;
      return [
        for (final item in items)
          StoredMoleculeDto.fromJson(item as Map<String, dynamic>),
      ];
    } on Object {
      return [];
    }
  }

  @override
  Future<void> saveFavorites(List<StoredMoleculeDto> molecules) =>
      _preferences.setString(
        _favoritesKey,
        jsonEncode([for (final molecule in molecules) molecule.toJson()]),
      );
}
