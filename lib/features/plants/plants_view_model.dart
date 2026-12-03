import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../../core/ui_state.dart';
import '../photo/photo_repository.dart';
import 'plant.dart';
import 'plants_repository.dart';

class PlantsViewModel extends ChangeNotifier {
  PlantsViewModel(
    this._repository,
    this._photos,
    this.uid, {
    this._now = DateTime.now,
  });

  final PlantsRepository _repository;
  final PhotoRepository _photos;
  final String uid;
  final DateTime Function() _now;

  UiState<PlantsSnapshot> state = const UiLoading();

  /// Falha de uma ação pontual; a lista continua visível.
  String? actionError;
  int _request = 0;
  bool _disposed = false;

  bool needsWater(Plant plant) => plant.needsWater(_now());

  Future<void> load() async {
    final request = ++_request;
    actionError = null;
    state = const UiLoading();
    _notify();
    UiState<PlantsSnapshot> next;
    try {
      final snapshot = await _repository.load(uid);
      next = snapshot.plants.isEmpty && snapshot.staleSince == null
          ? const UiEmpty()
          : UiSuccess(snapshot);
    } on Failure catch (f) {
      next = UiError(f.message);
    }
    // Uma resposta antiga não pode sobrescrever a busca mais recente.
    if (request != _request) return;
    state = next;
    _notify();
  }

  Future<void> water(Plant plant) =>
      _act(() => _repository.save(uid, plant.copyWith(lastWatered: _now())));

  Future<void> delete(Plant plant) => _act(() async {
    await _repository.delete(uid, plant.id);
    await _photos.remove(uid, plant.id);
  });

  Future<void> _act(Future<void> Function() action) async {
    actionError = null;
    try {
      await action();
    } on Failure catch (f) {
      actionError = f.message;
      _notify();
      return;
    }
    await load();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
