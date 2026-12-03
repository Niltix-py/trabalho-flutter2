import 'package:material_ui/material_ui.dart';

import '../../core/ui_state.dart';
import '../weather/weather_card.dart';
import '../weather/weather_view_model.dart';
import 'plant.dart';
import 'plants_repository.dart';
import 'plants_view_model.dart';

class PlantsPage extends StatelessWidget {
  const PlantsPage({
    super.key,
    required this.viewModel,
    required this.weather,
    required this.onSignOut,
    required this.openForm,
  });

  final PlantsViewModel viewModel;
  final WeatherViewModel weather;
  final VoidCallback onSignOut;

  /// Abre o formulário e devolve `true` quando algo foi salvo.
  final Future<bool?> Function(BuildContext context, Plant? plant) openForm;

  Future<void> _edit(BuildContext context, Plant? plant) async {
    if (await openForm(context, plant) ?? false) await viewModel.load();
  }

  Future<void> _delete(BuildContext context, Plant plant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remover ${plant.name}?'),
        content: const Text(
          'A foto guardada neste aparelho também será apagada.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirmDelete'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await viewModel.delete(plant);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Minhas plantas'),
      actions: [
        IconButton(
          key: const Key('reload'),
          tooltip: 'Atualizar',
          onPressed: viewModel.load,
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          key: const Key('signOut'),
          tooltip: 'Sair',
          onPressed: onSignOut,
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      key: const Key('add'),
      tooltip: 'Adicionar planta',
      onPressed: () => _edit(context, null),
      child: const Icon(Icons.add),
    ),
    body: Column(
      children: [
        WeatherCard(viewModel: weather),
        Expanded(
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) => Column(
              children: [
                if (viewModel.actionError case final message?)
                  ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(message),
                  ),
                Expanded(child: _content(context)),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _content(BuildContext context) => switch (viewModel.state) {
    UiLoading<PlantsSnapshot>() => const Center(
      child: CircularProgressIndicator(),
    ),
    UiEmpty<PlantsSnapshot>() => const Center(
      child: Text('Nenhuma planta ainda. Toque em + para começar.'),
    ),
    UiError<PlantsSnapshot>(:final message) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('retry'),
            onPressed: viewModel.load,
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    ),
    UiSuccess<PlantsSnapshot>(:final data) => ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        if (data.staleSince case final time?)
          ListTile(
            key: const Key('stale'),
            leading: const Icon(Icons.history),
            title: Text(
              'Sem conexão. Dados salvos em ${_date(time)} às '
              '${_two(time.hour)}:${_two(time.minute)}',
            ),
          ),
        for (final plant in data.plants)
          ListTile(
            key: ValueKey(plant.id),
            leading: Icon(plant.outdoor ? Icons.park : Icons.home),
            title: Text(plant.name),
            subtitle: Text(
              viewModel.needsWater(plant)
                  ? 'Precisa de água hoje'
                  : 'Próxima rega: ${_date(plant.nextWatering)}',
            ),
            onTap: () => _edit(context, plant),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Registrar rega',
                  icon: const Icon(Icons.water_drop),
                  onPressed: () => viewModel.water(plant),
                ),
                IconButton(
                  tooltip: 'Remover',
                  icon: const Icon(Icons.delete),
                  onPressed: () => _delete(context, plant),
                ),
              ],
            ),
          ),
      ],
    ),
  };

  String _two(int n) => n.toString().padLeft(2, '0');
  String _date(DateTime d) => '${_two(d.day)}/${_two(d.month)}';
}
