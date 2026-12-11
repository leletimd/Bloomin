import 'package:flutter/material.dart';

import '../../tema/cores.dart';

// ==========================================
// PALETA COM MUITAS CORES
// ==========================================
// Abre uma janela por baixo com muitas cores.
// Cada linha é uma cor (vermelho, laranja, ...)
// e vai da mais clarinha à mais escura.

/// Devolve a cor escolhida, ou null se a criança fechar.
/// "atual" é a cor que está escolhida agora (fica marcada).
Future<Color?> mostrarPaletaCores(BuildContext context, Color atual) {
  // showModalBottomSheet = janela que sobe do fundo do ecrã.
  return showModalBottomSheet<Color>(
    context: context,
    backgroundColor: creme, // cor de fundo da janela
    isScrollControlled: true,
    // Cantos de cima redondos (30 = quão redondos).
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (context) => _Paleta(atual: atual),
  );
}

/// 12 cores do arco-íris x 6 tons + uma linha de cinzentos.
///
/// As cores não estão escritas uma a uma: são CALCULADAS.
/// Usamos o sistema HSL, que descreve uma cor com 3 números:
///   - H (matiz): a cor do arco-íris, de 0 a 360 graus
///       (0 = vermelho, 60 = amarelo, 120 = verde, 240 = azul...)
///   - S (saturação): quão viva é a cor, de 0 (cinzento) a 1 (viva)
///   - L (luz): de 0 (preto) a 1 (branco)
///
/// PARA MUDAR A PALETA:
///   - "12" = quantas cores do arco-íris (e "i * 30.0" = o salto
///     entre elas; 12 x 30 = 360, a volta completa).
///   - A lista [0.88, 0.76, ...] = os tons de cada cor, do mais
///     clarinho ao mais escuro. Tira ou põe números para ter
///     menos ou mais tons.
///   - 0.85 = a saturação. Baixa para cores mais suaves (pastel).
final List<List<Color>> _linhasDeCores = [
  for (var i = 0; i < 12; i++)
    [
      for (final luz in [0.88, 0.76, 0.64, 0.52, 0.40, 0.28])
        HSLColor.fromAHSL(1, i * 30.0, 0.85, luz).toColor(),
    ],
  // A última coluna: do branco ao preto, passando pelos cinzentos.
  [
    for (final luz in [1.0, 0.85, 0.65, 0.45, 0.25, 0.08])
      HSLColor.fromAHSL(1, 0, 0, luz).toColor(),
  ],
];

class _Paleta extends StatelessWidget {
  const _Paleta({required this.atual});

  final Color atual;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        // A janela ocupa no máximo 80% (0.8) da altura do ecrã.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // O tracinho lilás no topo (mostra que dá para arrastar).
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: lilas,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Escolhe uma cor nova 🌈',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),
              const SizedBox(height: 14),
              // Cada coluna é uma cor do arco-íris.
              // maxWidth = largura máxima da paleta (em tablets
              // não fica gigante).
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Row(
                  children: [
                    for (final linha in _linhasDeCores)
                      Expanded(
                        child: Column(
                          children: [
                            for (final cor in linha) _bolinha(context, cor),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Desenha UMA bolinha de cor. Ao tocar, fecha a janela
  // e devolve essa cor.
  Widget _bolinha(BuildContext context, Color cor) {
    final escolhida = cor == atual; // é a cor que está escolhida?
    return GestureDetector(
      onTap: () => Navigator.pop(context, cor),
      child: AspectRatio(
        aspectRatio: 1, // 1 = tão larga como alta (um círculo certinho)
        child: Container(
          margin: const EdgeInsets.all(2.5), // espaço entre bolinhas
          decoration: BoxDecoration(
            color: cor,
            shape: BoxShape.circle,
            // A cor escolhida tem uma borda roxa e grossa (3);
            // as outras têm uma borda cinzenta e fina (1).
            // "condição ? a : b" = se for verdade usa a, senão usa b.
            border: Border.all(
              color: escolhida ? roxo : Colors.black12,
              width: escolhida ? 3 : 1,
            ),
          ),
        ),
      ),
    );
  }
}
