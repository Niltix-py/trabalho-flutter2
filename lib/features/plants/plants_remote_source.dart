import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/failure.dart';
import 'plant.dart';

abstract interface class PlantsRemoteSource {
  Future<List<Plant>> list(String uid);
  Future<String> create(String uid, Plant plant);
  Future<void> update(String uid, Plant plant);
  Future<void> delete(String id);
}

class FirestorePlantsSource implements PlantsRemoteSource {
  FirestorePlantsSource(this._db);
  final FirebaseFirestore _db;

  static const _timeout = Duration(seconds: 8);

  CollectionReference<Map<String, dynamic>> get _plants =>
      _db.collection('plants');

  @override
  Future<List<Plant>> list(String uid) => _guard(() async {
    final result = await _plants
        .where('ownerId', isEqualTo: uid)
        .get(const GetOptions(source: Source.server))
        .timeout(_timeout);
    return result.docs.map(_fromDoc).toList();
  });

  @override
  Future<String> create(String uid, Plant plant) => _guard(() async {
    final ref = _plants.doc();
    await _write((tx) => tx.set(ref, _toDoc(uid, plant)));
    return ref.id;
  });

  @override
  Future<void> update(String uid, Plant plant) => _guard(
    () => _write((tx) => tx.update(_plants.doc(plant.id), _toDoc(uid, plant))),
  );

  @override
  Future<void> delete(String id) =>
      _guard(() => _write((tx) => tx.delete(_plants.doc(id))));

  /// Transações falham sem rede em vez de entrar na fila offline do SDK. Assim
  /// a tela não anuncia falha de algo que seria gravado mais tarde.
  Future<void> _write(void Function(Transaction tx) action) =>
      _db.runTransaction(
        (tx) async => action(tx),
        timeout: _timeout,
        maxAttempts: 1,
      );

  Map<String, Object?> _toDoc(String uid, Plant p) => {
    'ownerId': uid,
    'name': p.name,
    'outdoor': p.outdoor,
    'intervalDays': p.intervalDays,
    'lastWatered': Timestamp.fromDate(p.lastWatered),
  };

  Plant _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    if (doc.data() case {
      'name': final String name,
      'outdoor': final bool outdoor,
      'intervalDays': final int intervalDays,
      'lastWatered': final Timestamp lastWatered,
    }) {
      return Plant(
        id: doc.id,
        name: name,
        outdoor: outdoor,
        intervalDays: intervalDays,
        lastWatered: lastWatered.toDate(),
      );
    }
    throw const Failure(
      FailureKind.invalidData,
      'Há uma planta com dados inválidos.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on TimeoutException {
      throw const Failure(FailureKind.timeout, 'O servidor demorou demais.');
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'permission-denied' => const Failure(
          FailureKind.denied,
          'Você não tem acesso a esta planta.',
        ),
        'unavailable' || 'deadline-exceeded' => const Failure(
          FailureKind.network,
          'Sem conexão com o servidor.',
        ),
        _ => const Failure(
          FailureKind.unknown,
          'Não foi possível concluir a operação.',
        ),
      };
    }
  }
}
