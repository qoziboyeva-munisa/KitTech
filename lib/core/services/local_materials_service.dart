import 'package:boilerplate/features/home/data/models/material_model.dart';
import 'package:flutter/services.dart';

class LocalMaterialsService {
  LocalMaterialsService._();
  static final instance = LocalMaterialsService._();

  static const _folders = [
    'qogoz',
    'rangli_qogoz',
    'qaychi',
    'yelim',
    'qalam',
    'flomaster',
    'lineyka',
    'ochirgich',
  ];

  // Maps each folder to a filter category
  static const _categories = {
    'qogoz': 'qog',
    'rangli_qogoz': 'qog',
    'qaychi': 'qaychi',
    'yelim': 'yelim',
    'qalam': 'qalam',
    'flomaster': 'qalam',
    'lineyka': 'qalam',
    'ochirgich': 'qalam',
  };

  /// Parses "UZ: ...\nRU: ...\nEN: ..." and returns the value for [lang] (UZ/RU/EN).
  String _parse(String content, String lang) {
    for (final line in content.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.startsWith('$lang:')) {
        return trimmed.substring(lang.length + 1).trim();
      }
    }
    return '';
  }

  Future<List<MaterialModel>> load(String languageCode) async {
    final lang = languageCode.toUpperCase(); // uz→UZ, en→EN, ru→RU
    final results = <MaterialModel>[];

    for (var i = 0; i < _folders.length; i++) {
      final folder = _folders[i];
      final base = 'content/materials/$folder';

      final nameRaw = await rootBundle.loadString('$base/name.txt');
      final descRaw = await rootBundle.loadString('$base/description.txt');

      results.add(MaterialModel(
        id: i + 1,
        name: _parse(nameRaw, lang),
        description: _parse(descRaw, lang),
        imageUrl: '$base/image.jpg',
        suitableGrades: const [],
        categoryId: _categories[folder] ?? 'other',
      ));
    }

    return results;
  }
}
