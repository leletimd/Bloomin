import 'dart:convert';

import 'package:bloomin/telas/pintura/desenhos.dart';
import 'package:bloomin/telas/pintura/pintar_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('um risco guardado e lido de novo fica igual', () {
    final t = Traco(
      cor: const Color(0xFF1E66D0),
      largura: 0.04,
      borracha: false,
    )..pontos.addAll([const Offset(0.1, 0.2), const Offset(0.33333, 0.5)]);
    final lido = Traco.deJson(
      jsonDecode(jsonEncode(t.paraJson())) as Map<String, dynamic>,
    );
    expect(lido.cor, t.cor);
    expect(lido.largura, 0.04);
    expect(lido.pontos.length, 2);
    expect(lido.pontos[1].dx, closeTo(0.3333, 0.0001));
  });

  testWidgets('continuar a pintar, pintar mais e escolher cor nova', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2424);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final antigo = Traco(
      cor: const Color(0xFFE53935),
      largura: 0.05,
      borracha: false,
    )..pontos.addAll([const Offset(0.2, 0.2), const Offset(0.5, 0.5)]);

    await tester.pumpWidget(
      MaterialApp(
        home: PintarPage(desenho: desenhos[4], tracosIniciais: [antigo]),
      ),
    );
    expect(find.text('Gatinho'), findsOneWidget);

    // Pintar mais um risco.
    final folha = find.byType(Listener).first;
    await tester.dragFrom(tester.getCenter(folha), const Offset(60, 40));
    await tester.pump();

    // Abrir a paleta e escolher uma cor.
    await tester.tap(find.text('Mais cores'));
    await tester.pumpAndSettle();
    expect(find.text('Escolhe uma cor nova 🌈'), findsOneWidget);
    await tester.tapAt(
      tester.getCenter(find.text('Escolhe uma cor nova 🌈')) +
          const Offset(0, 80),
    );
    await tester.pumpAndSettle();
    expect(find.text('Escolhe uma cor nova 🌈'), findsNothing);

    // Agora sair pede confirmação (há riscos novos).
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Queres sair? 🥺'), findsOneWidget);
  });
}
