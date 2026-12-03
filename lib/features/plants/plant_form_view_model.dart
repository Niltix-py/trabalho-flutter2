import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import '../photo/photo_repository.dart';
import 'plant.dart';
import 'plants_repository.dart';

class PlantFormViewModel extends ChangeNotifier {
  PlantFormViewModel(this._repository, this._photos, this.uid, this.original);

  final PlantsRepository _repository;
  final PhotoRepository _photos;
  final String uid;
  final Plant? original;

  File? photo;
  bool _newPhoto = false;
  bool cameraDenied = false;
  bool saving = false;
  String? message;
  bool _disposed = false;

  Future<void> init() async {
    final plant = original;
    if (plant == null) return;
    final saved = await _photos.find(uid, plant.id);
    if (!_newPhoto) photo = saved;
    _notify();
  }

  Future<void> pick(PhotoSource source) async {
    message = null;
    switch (await _photos.pick(source)) {
      case PhotoPicked(:final file):
        photo = file;
        _newPhoto = true;
        cameraDenied = false;
      case PhotoCancelled():
        message = 'Nenhuma foto escolhida.';
      case PhotoDenied():
        cameraDenied = true;
      case PhotoUnavailable():
        message = 'Câmera ou galeria indisponível. Salve sem foto.';
    }
    _notify();
  }

  Future<void> openSettings() => _photos.openSettings();

  /// Chamado quando o app volta ao primeiro plano, como após Configurações.
  Future<void> resumed() async {
    if (!cameraDenied || !await _photos.cameraGranted()) return;
    cameraDenied = false;
    message = 'Câmera liberada. Você já pode tirar a foto.';
    _notify();
  }

  Future<bool> save({
    required String name,
    required bool outdoor,
    required int intervalDays,
  }) async {
    if (saving) return false;
    saving = true;
    message = null;
    _notify();
    try {
      final id = await _repository.save(
        uid,
        Plant(
          id: original?.id ?? '',
          name: name.trim(),
          outdoor: outdoor,
          intervalDays: intervalDays,
          lastWatered: original?.lastWatered ?? DateTime.now(),
        ),
      );
      if (_newPhoto) await _photos.keep(uid, id, photo!);
      return true;
    } on Failure catch (f) {
      message = f.message;
      return false;
    } finally {
      saving = false;
      _notify();
    }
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
