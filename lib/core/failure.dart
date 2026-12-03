enum FailureKind {
  network,
  timeout,
  server,
  invalidData,
  denied,
  auth,
  unknown,
}

/// Falha de domínio: a interface nunca recebe exceções de SDK.
class Failure implements Exception {
  const Failure(this.kind, this.message);

  final FailureKind kind;
  final String message;

  bool get isConnectivity =>
      kind == FailureKind.network || kind == FailureKind.timeout;

  @override
  String toString() => 'Failure(${kind.name})';
}
