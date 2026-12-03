import 'package:material_ui/material_ui.dart';

import '../photo/photo_repository.dart';
import 'plant_form_view_model.dart';

class PlantFormPage extends StatefulWidget {
  const PlantFormPage({super.key, required this.viewModel});
  final PlantFormViewModel viewModel;

  @override
  State<PlantFormPage> createState() => _PlantFormPageState();
}

class _PlantFormPageState extends State<PlantFormPage> {
  late final _vm = widget.viewModel;
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: _vm.original?.name);
  late final _interval = TextEditingController(
    text: '${_vm.original?.intervalDays ?? 3}',
  );
  late bool _outdoor = _vm.original?.outdoor ?? false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _vm.resumed);
    _vm.init();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _name.dispose();
    _interval.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final saved = await _vm.save(
      name: _name.text,
      outdoor: _outdoor,
      intervalDays: int.parse(_interval.text),
    );
    if (saved && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_vm.original == null ? 'Nova planta' : 'Editar planta'),
    ),
    body: ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('name'),
              controller: _name,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Nome da planta'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Informe o nome' : null,
            ),
            TextFormField(
              key: const Key('interval'),
              controller: _interval,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Regar a cada (dias)',
              ),
              validator: (v) {
                final days = int.tryParse(v ?? '');
                return days != null && days >= 1 && days <= 90
                    ? null
                    : 'Use um número de 1 a 90';
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fica em área externa'),
              value: _outdoor,
              onChanged: (v) => setState(() => _outdoor = v),
            ),
            if (_vm.photo case final file?)
              Image.file(
                file,
                key: const Key('photo'),
                height: 180,
                fit: BoxFit.contain,
              ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const Key('camera'),
                  onPressed: () => _vm.pick(PhotoSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Tirar foto'),
                ),
                OutlinedButton.icon(
                  key: const Key('gallery'),
                  onPressed: () => _vm.pick(PhotoSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Escolher da galeria'),
                ),
              ],
            ),
            if (_vm.cameraDenied)
              Card(
                child: ListTile(
                  title: const Text('Câmera não autorizada'),
                  subtitle: const Text(
                    'Escolha da galeria, salve sem foto ou libere o acesso.',
                  ),
                  trailing: TextButton(
                    key: const Key('openSettings'),
                    onPressed: _vm.openSettings,
                    child: const Text('Configurações'),
                  ),
                ),
              ),
            if (_vm.message case final message?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(message),
              ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('save'),
              onPressed: _vm.saving ? null : _save,
              child: Text(
                _vm.saving
                    ? 'Salvando...'
                    : _vm.photo == null
                    ? 'Salvar sem foto'
                    : 'Salvar',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
