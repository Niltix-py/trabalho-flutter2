import 'package:firebase_core/firebase_core.dart';

/// Configuração pública do backend. O padrão é o Firebase Emulator Suite com
/// um projeto `demo-`, que não possui credenciais nem recursos reais.
class AppConfig {
  static const useEmulator = bool.fromEnvironment(
    'USE_EMULATOR',
    defaultValue: true,
  );

  /// 10.0.2.2 é o computador anfitrião visto pelo emulador Android.
  static const emulatorHost = String.fromEnvironment(
    'EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );

  static const firebaseOptions = FirebaseOptions(
    apiKey: String.fromEnvironment('FB_API_KEY', defaultValue: 'demo-key'),
    appId: String.fromEnvironment(
      'FB_APP_ID',
      defaultValue: '1:1234567890:android:abcdef123456',
    ),
    messagingSenderId: String.fromEnvironment(
      'FB_SENDER_ID',
      defaultValue: '1234567890',
    ),
    projectId: String.fromEnvironment(
      'FB_PROJECT_ID',
      defaultValue: 'demo-diario-plantas',
    ),
  );
}
