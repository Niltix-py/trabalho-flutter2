import 'package:diario_plantas/core/failure.dart';
import 'package:diario_plantas/features/plants/plants_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes.dart';

void main() {
  late FakeRemote remote;
  late FakeLocal local;
  late CachedPlantsRepository repository;
  final now = DateTime(2026, 12, 2, 14, 32);

  setUp(() {
    remote = FakeRemote()..plants = [plant()];
    local = FakeLocal();
    repository = CachedPlantsRepository(remote, local, now: () => now);
  });

  test('sem rede devolve o cache com a hora em que foi salvo', () async {
    await repository.load('a');
    remote.failure = networkFailure;
    final snapshot = await repository.load('a');
    expect(snapshot.plants.single.name, 'Samambaia');
    expect(snapshot.staleSince, now);
  });

  test('o cache de uma conta não aparece em outra', () async {
    await repository.load('a');
    remote.failure = networkFailure;
    await expectLater(repository.load('b'), throwsA(networkFailure));
  });

  test('acesso negado não é mascarado pelo cache', () async {
    await repository.load('a');
    remote.failure = const Failure(FailureKind.denied, 'negado');
    await expectLater(repository.load('a'), throwsA(remote.failure));
  });

  test('logout apaga o cache da conta', () async {
    await repository.load('a');
    await repository.clearCache('a');
    expect(local.data, isEmpty);
  });
}
