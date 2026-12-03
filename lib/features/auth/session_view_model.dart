import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/failure.dart';
import 'auth_repository.dart';

enum SessionStatus { checking, signedOut, signedIn }

class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this._repository, {required this.onSignedOut}) {
    _subscription = _repository.watchUser().listen((user) {
      _user = user;
      status = user == null ? SessionStatus.signedOut : SessionStatus.signedIn;
      notifyListeners();
    });
  }

  final AuthRepository _repository;

  /// Limpeza dos dados locais da conta que saiu.
  final Future<void> Function(String uid) onSignedOut;
  late final StreamSubscription<AppUser?> _subscription;

  SessionStatus status = SessionStatus.checking;
  AppUser? _user;
  AppUser? get user => _user;
  bool busy = false;
  String? error;

  Future<void> signIn(String email, String password) =>
      _run(() => _repository.signIn(email.trim(), password));

  Future<void> register(String email, String password) =>
      _run(() => _repository.register(email.trim(), password));

  Future<void> signOut() => _run(() async {
    final uid = _user?.uid;
    await _repository.signOut();
    if (uid != null) await onSignedOut(uid);
  });

  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } on Failure catch (f) {
      error = f.message;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
