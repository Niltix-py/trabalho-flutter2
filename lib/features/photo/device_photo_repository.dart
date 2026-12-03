import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'photo_repository.dart';

/// A foto fica apenas na área privada do app. Ela não vai para o Firestore.
class DevicePhotoRepository implements PhotoRepository {
  final _picker = ImagePicker();

  @override
  Future<PhotoResult> pick(PhotoSource source) async {
    try {
      // A galeria usa o seletor do sistema, que não exige permissão.
      if (source == PhotoSource.camera &&
          !(await Permission.camera.request()).isGranted) {
        return const PhotoDenied();
      }
      final image = await _picker.pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 80,
        requestFullMetadata: false,
      );
      return image == null
          ? const PhotoCancelled()
          : PhotoPicked(File(image.path));
    } on PlatformException {
      return const PhotoUnavailable();
    }
  }

  @override
  Future<bool> cameraGranted() => Permission.camera.isGranted;

  @override
  Future<void> openSettings() async => openAppSettings();

  Future<Directory> _folder(String uid) async {
    final base = await getApplicationDocumentsDirectory();
    return Directory('${base.path}/photos/$uid');
  }

  Future<File> _file(String uid, String plantId) async =>
      File('${(await _folder(uid)).path}/$plantId.jpg');

  @override
  Future<File?> find(String uid, String plantId) async {
    final file = await _file(uid, plantId);
    return await file.exists() ? file : null;
  }

  @override
  Future<void> keep(String uid, String plantId, File picked) async {
    final target = await _file(uid, plantId);
    await target.parent.create(recursive: true);
    await picked.copy(target.path);
    await picked.delete();
  }

  @override
  Future<void> remove(String uid, String plantId) async {
    final file = await _file(uid, plantId);
    if (await file.exists()) await file.delete();
  }
}
