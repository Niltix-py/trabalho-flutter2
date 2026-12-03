import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'plant.dart';

typedef CachedPlants = ({List<Plant> plants, DateTime savedAt});

abstract interface class PlantsLocalSource {
  Future<CachedPlants?> read(String uid);
  Future<void> save(String uid, List<Plant> plants, DateTime now);
  Future<void> clear(String uid);
}

class PrefsPlantsSource implements PlantsLocalSource {
  PrefsPlantsSource(this._prefs);
  final SharedPreferences _prefs;

  String _key(String uid) => 'plants_v1_$uid';

  @override
  Future<CachedPlants?> read(String uid) async {
    final raw = _prefs.getString(_key(uid));
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return (
        plants: [
          for (final p in json['plants'] as List)
            Plant.fromJson(p as Map<String, dynamic>),
        ],
        savedAt: DateTime.parse(json['savedAt'] as String),
      );
    } catch (_) {
      // Cache corrompido ou de formato antigo é descartado.
      await clear(uid);
      return null;
    }
  }

  @override
  Future<void> save(String uid, List<Plant> plants, DateTime now) =>
      _prefs.setString(
        _key(uid),
        jsonEncode({
          'savedAt': now.toIso8601String(),
          'plants': [for (final p in plants) p.toJson()],
        }),
      );

  @override
  Future<void> clear(String uid) => _prefs.remove(_key(uid));
}
