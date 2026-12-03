import 'package:diario_plantas/app.dart';
import 'package:diario_plantas/core/config.dart';
import 'package:diario_plantas/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Jornada real contra o Firebase Emulator Suite, com conta e dado de teste.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(finder, findsWidgets);
    await tester.pump(const Duration(milliseconds: 500));
  }

  // O texto também existe no campo do formulário; só conta o item da lista,
  // e só depois que o formulário terminou de fechar.
  Future<Finder> savedItem(WidgetTester tester, String name) async {
    final field = find.byKey(const Key('name'));
    for (var i = 0; i < 100 && field.evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(field, findsNothing);
    final item = find.widgetWithText(ListTile, name);
    await waitFor(tester, item);
    return item;
  }

  testWidgets('cadastra, cria, edita, remove e sai', (tester) async {
    expect(AppConfig.useEmulator, isTrue, reason: 'Nunca rodar em produção');
    final dependencies = await buildDependencies();
    await dependencies.auth.signOut();
    await tester.pumpWidget(DiarioPlantasApp(dependencies: dependencies));

    final stamp = DateTime.now().millisecondsSinceEpoch;
    await waitFor(tester, find.byKey(const Key('register')));
    await tester.enterText(
      find.byKey(const Key('email')),
      'e2e-$stamp@example.invalid',
    );
    await tester.enterText(find.byKey(const Key('password')), 'teste-$stamp');
    await tester.tap(find.byKey(const Key('register')));
    await waitFor(tester, find.textContaining('Nenhuma planta ainda'));

    await tester.tap(find.byKey(const Key('add')));
    await waitFor(tester, find.byKey(const Key('name')));
    await tester.enterText(find.byKey(const Key('name')), 'E2E Samambaia');
    await tester.tap(find.byKey(const Key('save')));
    final created = await savedItem(tester, 'E2E Samambaia');

    await tester.tap(created);
    await waitFor(tester, find.byKey(const Key('name')));
    await tester.enterText(find.byKey(const Key('name')), 'E2E Hera');
    await tester.tap(find.byKey(const Key('save')));
    await savedItem(tester, 'E2E Hera');

    await tester.tap(find.byTooltip('Remover'));
    await waitFor(tester, find.byKey(const Key('confirmDelete')));
    await tester.tap(find.byKey(const Key('confirmDelete')));
    await waitFor(tester, find.textContaining('Nenhuma planta ainda'));

    await tester.tap(find.byKey(const Key('signOut')));
    await waitFor(tester, find.byKey(const Key('signIn')));
  });
}
