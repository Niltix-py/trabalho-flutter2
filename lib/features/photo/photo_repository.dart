import 'dart:io';

enum PhotoSource { camera, gallery }

sealed class PhotoResult {
  const PhotoResult();
}

/// Arquivo temporário escolhido; só é guardado quando a planta é salva.
class PhotoPicked extends PhotoResult {
  const PhotoPicked(this.file);
  final File file;
}

class PhotoCancelled extends PhotoResult {
  const PhotoCancelled();
}

class PhotoDenied extends PhotoResult {
  const PhotoDenied();
}

class PhotoUnavailable extends PhotoResult {
  const PhotoUnavailable();
}

abstract interface class PhotoRepository {
  Future<PhotoResult> pick(PhotoSource source);
  Future<bool> cameraGranted();
  Future<void> openSettings();
  Future<File?> find(String uid, String plantId);
  Future<void> keep(String uid, String plantId, File picked);
  Future<void> remove(String uid, String plantId);
}
