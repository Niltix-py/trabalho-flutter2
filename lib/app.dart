import 'package:material_ui/material_ui.dart';

import 'features/auth/auth_repository.dart';
import 'features/auth/login_page.dart';
import 'features/auth/session_view_model.dart';
import 'features/photo/photo_repository.dart';
import 'features/plants/plant_form_page.dart';
import 'features/plants/plant_form_view_model.dart';
import 'features/plants/plants_page.dart';
import 'features/plants/plants_repository.dart';
import 'features/plants/plants_view_model.dart';
import 'features/weather/weather_repository.dart';
import 'features/weather/weather_view_model.dart';

/// Dependências montadas em `main.dart` ou trocadas por fakes nos testes.
class AppDependencies {
  const AppDependencies({
    required this.auth,
    required this.plants,
    required this.weather,
    required this.photos,
  });

  final AuthRepository auth;
  final PlantsRepository plants;
  final WeatherRepository weather;
  final PhotoRepository photos;
}

class DiarioPlantasApp extends StatefulWidget {
  const DiarioPlantasApp({super.key, required this.dependencies});
  final AppDependencies dependencies;

  @override
  State<DiarioPlantasApp> createState() => _DiarioPlantasAppState();
}

class _DiarioPlantasAppState extends State<DiarioPlantasApp> {
  late final _session = SessionViewModel(
    widget.dependencies.auth,
    onSignedOut: widget.dependencies.plants.clearCache,
  );

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Diário de Plantas',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.green),
    home: ListenableBuilder(
      listenable: _session,
      builder: (context, _) => switch (_session.status) {
        SessionStatus.checking => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        SessionStatus.signedOut => LoginPage(session: _session),
        SessionStatus.signedIn => _Home(
          key: ValueKey(_session.user!.uid),
          uid: _session.user!.uid,
          session: _session,
          dependencies: widget.dependencies,
        ),
      },
    ),
  );
}

/// Só existe com sessão ativa; é aqui que a tela protegida é criada.
class _Home extends StatefulWidget {
  const _Home({
    super.key,
    required this.uid,
    required this.session,
    required this.dependencies,
  });

  final String uid;
  final SessionViewModel session;
  final AppDependencies dependencies;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  late final _deps = widget.dependencies;
  late final _plants = PlantsViewModel(_deps.plants, _deps.photos, widget.uid);
  late final _weather = WeatherViewModel(_deps.weather);

  @override
  void initState() {
    super.initState();
    _plants.load();
    _weather.load();
  }

  @override
  void dispose() {
    _plants.dispose();
    _weather.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PlantsPage(
    viewModel: _plants,
    weather: _weather,
    onSignOut: widget.session.signOut,
    openForm: (context, plant) => Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PlantFormPage(
          viewModel: PlantFormViewModel(
            _deps.plants,
            _deps.photos,
            widget.uid,
            plant,
          ),
        ),
      ),
    ),
  );
}
