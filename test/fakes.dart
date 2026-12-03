import 'dart:async';
import 'dart:io';

import 'package:diario_plantas/core/failure.dart';
import 'package:diario_plantas/features/photo/photo_repository.dart';
import 'package:diario_plantas/features/plants/plant.dart';
import 'package:diario_plantas/features/plants/plants_local_source.dart';
import 'package:diario_plantas/features/plants/plants_remote_source.dart';
import 'package:diario_plantas/features/plants/plants_repository.dart';
import 'package:diario_plantas/features/weather/weather.dart';
import 'package:diario_plantas/features/weather/weather_repository.dart';

const networkFailure = Failure(FailureKind.network, 'Sem conexão.');

Plant plant({String id = 'p1', String name = 'Samambaia', int interval = 3}) =>
    Plant(
      id: id,
      name: name,
      outdoor: false,
      intervalDays: interval,
      lastWatered: DateTime(2026, 12, 1, 15),
    );

class FakeRemote implements PlantsRemoteSource {
  List<Plant> plants = [];
  Failure? failure;

  @override
  Future<List<Plant>> list(String uid) async {
    if (failure case final f?) throw f;
    return [...plants];
  }

  @override
  Future<String> create(String uid, Plant plant) async => 'novo';
  @override
  Future<void> update(String uid, Plant plant) async {}
  @override
  Future<void> delete(String id) async {}
}

class FakeLocal implements PlantsLocalSource {
  final data = <String, CachedPlants>{};

  @override
  Future<CachedPlants?> read(String uid) async => data[uid];
  @override
  Future<void> save(String uid, List<Plant> plants, DateTime now) async =>
      data[uid] = (plants: plants, savedAt: now);
  @override
  Future<void> clear(String uid) async => data.remove(uid);
}

/// Cada chamada de `load` consome a próxima resposta da fila.
class FakePlantsRepository implements PlantsRepository {
  FakePlantsRepository(this.responses);
  final List<Future<PlantsSnapshot> Function()> responses;
  Failure? saveFailure;
  Plant? saved;

  @override
  Future<PlantsSnapshot> load(String uid) => responses.removeAt(0)();

  @override
  Future<String> save(String uid, Plant plant) async {
    if (saveFailure case final f?) throw f;
    saved = plant;
    return plant.id.isEmpty ? 'novo' : plant.id;
  }

  @override
  Future<void> delete(String uid, String id) async {}
  @override
  Future<void> clearCache(String uid) async {}
}

class FakePhotos implements PhotoRepository {
  PhotoResult result = const PhotoCancelled();
  bool granted = false;
  int settingsOpened = 0;

  @override
  Future<PhotoResult> pick(PhotoSource source) async => result;
  @override
  Future<bool> cameraGranted() async => granted;
  @override
  Future<void> openSettings() async => settingsOpened++;
  @override
  Future<File?> find(String uid, String plantId) async => null;
  @override
  Future<void> keep(String uid, String plantId, File picked) async {}
  @override
  Future<void> remove(String uid, String plantId) async {}
}

class FakeWeather implements WeatherRepository {
  @override
  Future<Weather> today() async => const Weather(maxTemperature: 28, rainMm: 0);
}
