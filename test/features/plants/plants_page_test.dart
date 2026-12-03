import 'package:diario_plantas/features/photo/photo_repository.dart';
import 'package:diario_plantas/features/plants/plant_form_page.dart';
import 'package:diario_plantas/features/plants/plant_form_view_model.dart';
import 'package:diario_plantas/features/plants/plants_page.dart';
import 'package:diario_plantas/features/plants/plants_repository.dart';
import 'package:diario_plantas/features/plants/plants_view_model.dart';
import 'package:diario_plantas/features/weather/weather_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes.dart';

void main() {
  testWidgets('erro mostra mensagem e "Tentar novamente" recupera a lista', (
    tester,
  ) async {
    final vm = PlantsViewModel(
      FakePlantsRepository([
        () async => throw networkFailure,
        () async => PlantsSnapshot([
          plant(),
        ], staleSince: DateTime(2026, 12, 2, 14, 32)),
      ]),
      FakePhotos(),
      'a',
    );
    final weather = WeatherViewModel(FakeWeather());
    await tester.pumpWidget(
      MaterialApp(
        home: PlantsPage(
          viewModel: vm,
          weather: weather,
          onSignOut: () {},
          openForm: (_, _) async => null,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await vm.load();
    await weather.load();
    await tester.pumpAndSettle();
    expect(find.text('Sem conexão.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('retry')));
    await tester.pumpAndSettle();
    expect(find.text('Sem conexão.'), findsNothing);
    expect(find.text('Samambaia'), findsOneWidget);
    expect(find.textContaining('Dados salvos em 02/12 às 14:32'), findsOne);
  });

  testWidgets('câmera negada oferece Configurações e salvar sem foto', (
    tester,
  ) async {
    final photos = FakePhotos()..result = const PhotoDenied();
    await tester.pumpWidget(
      MaterialApp(
        home: PlantFormPage(
          viewModel: PlantFormViewModel(
            FakePlantsRepository([]),
            photos,
            'a',
            null,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('camera')));
    await tester.pumpAndSettle();
    expect(find.text('Câmera não autorizada'), findsOneWidget);
    expect(find.text('Salvar sem foto'), findsOneWidget);
    await tester.tap(find.byKey(const Key('openSettings')));
    expect(photos.settingsOpened, 1);
  });
}
