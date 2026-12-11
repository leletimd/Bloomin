import 'package:bloomin/componentes/celebracao.dart';
import 'package:bloomin/telas/bichinhos/cuidar_page.dart';
import 'package:bloomin/telas/bichinhos/estado_bichinhos.dart';
import 'package:bloomin/telas/bichinhos/precos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Testes do jogo do Bloo e da Min e das estrelinhas.
// Correm com: flutter test

void main() {
  final estado = EstadoBichinhos.instancia;

  test('comprar, dar comida e ganhar moedas', () async {
    await estado.carregar();
    final moedas = estado.moedas;
    final c = comidas.first;

    expect(estado.comprarComida(c), ResultadoCompra.comprado);
    expect(estado.moedas, moedas - c.preco);

    estado.bloo.barriga = 10;
    expect(estado.alimentar(estado.bloo, c), isTrue);
    expect(estado.bloo.barriga, 10 + c.barriga);

    expect(await estado.ganhar(recompensaPintura), isTrue);
    // Só o primeiro quadro do dia dá moedas.
    expect(await estado.ganhar(recompensaPintura), isFalse);
    expect(estado.moedas, moedas - c.preco + recompensaPintura.moedas);

    estado.moedas = 0;
    expect(
      estado.comprarRoupa(estado.min, roupas.first),
      ResultadoCompra.semMoedas,
    );
  });

  testWidgets('a casa abre e dá para mudar de divisão', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CuidarPage()));
    await tester.runAsync(() => estado.carregar());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Os botões das divisões (só ícones) estão lá em baixo.
    for (final icone in ['🛋️', '🍽️', '🛁', '🛏️', '👕', '🛒']) {
      expect(find.text(icone), findsWidgets);
    }
    // Na cozinha há comida para arrastar.
    await tester.tap(find.text('🍽️').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('🌻'), findsWidgets);

    // No quarto há o botão da luz (lua = apagar a luz).
    await tester.tap(find.text('🛏️'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('🌙'), findsOneWidget);
    await tester.tap(find.text('🌙'));
    await tester.pump(const Duration(seconds: 1));
    expect(estado.aDormir, isTrue);

    // Ao sair do quarto, acordam.
    await tester.tap(find.text('🛒'));
    await tester.pump(const Duration(seconds: 1));
    expect(estado.aDormir, isFalse);
  });

  test('a poção enche a barra até 100', () async {
    await estado.carregar();
    estado.moedas = 100;
    estado.bloo.energia = 10;
    final p = pocoes.firstWhere((p) => p.barra == Barra.energia);
    expect(estado.comprarPocao(estado.bloo, p), ResultadoCompra.comprado);
    expect(estado.bloo.energia, 100);
    expect(estado.moedas, 100 - p.preco);
  });

  testWidgets('a celebração aparece e desaparece sozinha', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => mostrarCelebracao(context, mensagem: '+5 🪙'),
            child: const Text('festa'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('festa'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(Celebracao), findsOneWidget);
    expect(find.text('+5 🪙'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(Celebracao), findsNothing);
  });
}
