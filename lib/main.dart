import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config.dart';
import 'features/auth/firebase_auth_repository.dart';
import 'features/photo/device_photo_repository.dart';
import 'features/plants/plants_local_source.dart';
import 'features/plants/plants_remote_source.dart';
import 'features/plants/plants_repository.dart';
import 'features/weather/weather_repository.dart';
import 'features/weather/weather_service.dart';

Future<AppDependencies> buildDependencies() async {
  await Firebase.initializeApp(options: AppConfig.firebaseOptions);
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;
  // O cache do app é explícito e separado por conta; o do SDK fica desligado.
  db.settings = const Settings(persistenceEnabled: false);
  if (AppConfig.useEmulator) {
    await auth.useAuthEmulator(AppConfig.emulatorHost, 9099);
    db.useFirestoreEmulator(AppConfig.emulatorHost, 8080);
  }
  return AppDependencies(
    auth: FirebaseAuthRepository(auth),
    plants: CachedPlantsRepository(
      FirestorePlantsSource(db),
      PrefsPlantsSource(await SharedPreferences.getInstance()),
    ),
    weather: OpenMeteoWeatherRepository(WeatherService(http.Client())),
    photos: DevicePhotoRepository(),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(DiarioPlantasApp(dependencies: await buildDependencies()));
}
