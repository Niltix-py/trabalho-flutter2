import '../../core/failure.dart';
import 'plant.dart';
import 'plants_local_source.dart';
import 'plants_remote_source.dart';

class PlantsSnapshot {
  const PlantsSnapshot(this.plants, {this.staleSince});
  final List<Plant> plants;

  /// Preenchido quando os dados vieram do cache local.
  final DateTime? staleSince;
}

abstract interface class PlantsRepository {
  Future<PlantsSnapshot> load(String uid);

  /// Cria quando `plant.id` está vazio; devolve o id gravado.
  Future<String> save(String uid, Plant plant);
  Future<void> delete(String uid, String id);
  Future<void> clearCache(String uid);
}

class CachedPlantsRepository implements PlantsRepository {
  CachedPlantsRepository(this._remote, this._local, {this._now = DateTime.now});

  final PlantsRemoteSource _remote;
  final PlantsLocalSource _local;
  final DateTime Function() _now;

  @override
  Future<PlantsSnapshot> load(String uid) async {
    try {
      final plants = await _remote.list(uid);
      plants.sort((a, b) => a.nextWatering.compareTo(b.nextWatering));
      await _local.save(uid, plants, _now());
      return PlantsSnapshot(plants);
    } on Failure catch (f) {
      // Só a falta de conexão autoriza mostrar dados antigos.
      if (!f.isConnectivity) rethrow;
      final cached = await _local.read(uid);
      if (cached == null) rethrow;
      return PlantsSnapshot(cached.plants, staleSince: cached.savedAt);
    }
  }

  @override
  Future<String> save(String uid, Plant plant) async {
    if (plant.id.isEmpty) return _remote.create(uid, plant);
    await _remote.update(uid, plant);
    return plant.id;
  }

  @override
  Future<void> delete(String uid, String id) => _remote.delete(id);

  @override
  Future<void> clearCache(String uid) => _local.clear(uid);
}
