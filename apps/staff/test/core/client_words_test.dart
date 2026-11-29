import 'package:embed_staff/core/ui/client_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

void main() {
  /// Las palabras tal como las ve una pantalla de un centro que llama así a quien atiende.
  Future<ClientWords> wordsOf(WidgetTester tester, ClientNoun? noun) async {
    late ClientWords words;
    await tester.pumpWidget(
      inApp(
        Builder(
          builder: (context) {
            words = ClientWords.of(context);
            return const SizedBox();
          },
        ),
        noun: noun,
      ),
    );
    return words;
  }

  testWidgets('un centro de estética habla de sus clientas', (tester) async {
    final words = await wordsOf(tester, clientas);

    expect(words.pluralTitle, 'Clientas');
    expect(words.the, 'la clienta');
    expect(words.thePlural, 'las clientas');
    expect(words.a, 'una clienta');
    expect(words.newOne, 'Nueva clienta');
    expect(words.none, 'ninguna clienta');
  });

  testWidgets('una barbería habla de sus clientes, y todo concuerda', (
    tester,
  ) async {
    final words = await wordsOf(
      tester,
      const ClientNoun(
        singular: 'cliente',
        plural: 'clientes',
        feminine: false,
      ),
    );

    expect(words.pluralTitle, 'Clientes');
    expect(words.the, 'el cliente');
    expect(words.thePlural, 'los clientes');
    expect(words.a, 'un cliente');
    expect(words.newOne, 'Nuevo cliente');
    expect(words.none, 'ningún cliente');
  });

  testWidgets('una clínica habla de sus pacientes', (tester) async {
    final words = await wordsOf(
      tester,
      const ClientNoun(
        singular: 'paciente',
        plural: 'pacientes',
        feminine: false,
      ),
    );

    expect(words.singularTitle, 'Paciente');
    expect(words.newOne, 'Nuevo paciente');
    expect(ClientWords.sentence(words.none), 'Ningún paciente');
  });

  testWidgets('sin sesión no hay centro: se usa la forma genérica', (
    tester,
  ) async {
    final words = await wordsOf(tester, null);

    expect(words.plural, 'clientes');
    expect(words.the, 'el cliente');
  });
}
