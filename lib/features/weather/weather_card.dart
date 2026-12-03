import 'package:material_ui/material_ui.dart';

import '../../core/ui_state.dart';
import 'weather.dart';
import 'weather_view_model.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key, required this.viewModel});
  final WeatherViewModel viewModel;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.all(12),
    child: ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => switch (viewModel.state) {
        UiLoading<Weather>() => const ListTile(
          leading: Icon(Icons.cloud_sync),
          title: Text('Consultando previsão...'),
        ),
        UiEmpty<Weather>() => const ListTile(
          title: Text('Sem previsão para hoje'),
        ),
        UiError<Weather>(:final message) => ListTile(
          leading: const Icon(Icons.cloud_off),
          title: Text(message),
          trailing: IconButton(
            tooltip: 'Consultar previsão novamente',
            icon: const Icon(Icons.refresh),
            onPressed: viewModel.load,
          ),
        ),
        UiSuccess<Weather>(:final data) => ListTile(
          leading: Icon(data.rainIsEnough ? Icons.umbrella : Icons.sunny),
          title: Text(
            'Lavras: máx. ${data.maxTemperature.round()} °C, '
            'chuva ${data.rainMm.toStringAsFixed(1)} mm',
          ),
          subtitle: Text(
            data.rainIsEnough
                ? 'A chuva deve bastar para as plantas externas.'
                : 'Regue as plantas externas no dia previsto.',
          ),
        ),
      },
    ),
  );
}
