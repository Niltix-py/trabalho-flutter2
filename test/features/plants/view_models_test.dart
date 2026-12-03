import 'dart:async';

import 'package:diario_plantas/core/ui_state.dart';
import 'package:diario_plantas/features/photo/photo_repository.dart';
import 'package:diario_plantas/features/plants/plant_form_view_model.dart';
import 'package:diario_plantas/features/plants/plants_repository.dart';
import 'package:diario_plantas/features/plants/plants_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  test('planta precisa de água a partir do dia previsto', () {
    final p = plant(interval: 3); // regada em 01/12 às 15h
    expect(p.needsWater(DateTime(2026, 12, 3, 23, 59)), isFalse);
    expect(p.needsWater(DateTime(2026, 12, 4)), isTrue);
  });

  test('lista passa por loading, erro, retry e vazio', () async {
    final vm = PlantsViewModel(
      FakePlantsRepository([
        () async => throw networkFailure,
        () async => const PlantsSnapshot([]),
      ]),
      FakePhotos(),
      'a',
    );
    final states = <Type>[];
    vm.addListener(() => states.add(vm.state.runtimeType));
    await vm.load();
    await vm.load();
    expect(states, [
      UiLoading<PlantsSnapshot>,
      UiError<PlantsSnapshot>,
      UiLoading<PlantsSnapshot>,
      UiEmpty<PlantsSnapshot>,
    ]);
  });

  test('atualizar limpa o erro da última gravação', () async {
    final repository = FakePlantsRepository([
      () async => PlantsSnapshot([plant()]),
    ])..saveFailure = networkFailure;
    final vm = PlantsViewModel(repository, FakePhotos(), 'a');
    await vm.water(plant());
    expect(vm.actionError, networkFailure.message);
    await vm.load();
    expect(vm.actionError, isNull);
  });

  test('resposta antiga não sobrescreve a mais recente', () async {
    final slow = Completer<PlantsSnapshot>();
    final vm = PlantsViewModel(
      FakePlantsRepository([
        () => slow.future,
        () async => PlantsSnapshot([plant(name: 'Nova')]),
      ]),
      FakePhotos(),
      'a',
    );
    final first = vm.load();
    await vm.load();
    slow.complete(PlantsSnapshot([plant(name: 'Antiga')]));
    await first;
    final state = vm.state as UiSuccess<PlantsSnapshot>;
    expect(state.data.plants.single.name, 'Nova');
  });

  test(
    'câmera negada permite salvar sem foto e reage a Configurações',
    () async {
      final photos = FakePhotos()..result = const PhotoDenied();
      final repository = FakePlantsRepository([]);
      final vm = PlantFormViewModel(repository, photos, 'a', null);
      await vm.pick(PhotoSource.camera);
      expect(vm.cameraDenied, isTrue);
      expect(
        await vm.save(name: ' Hera ', outdoor: true, intervalDays: 2),
        isTrue,
      );
      expect(repository.saved!.name, 'Hera');

      photos.granted = true;
      await vm.resumed();
      expect(vm.cameraDenied, isFalse);
    },
  );

  test('cancelar a escolha não cria foto', () async {
    final vm = PlantFormViewModel(
      FakePlantsRepository([]),
      FakePhotos(),
      'a',
      null,
    );
    await vm.pick(PhotoSource.gallery);
    expect(vm.photo, isNull);
    expect(vm.message, 'Nenhuma foto escolhida.');
  });
}
