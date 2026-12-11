import 'package:flutter/material.dart';

import '../../tema/cores.dart';

// ==========================================
// AS 4 MOLDURAS
// ==========================================
// As molduras que a criança pode pôr à volta da pintura
// antes de a guardar na galeria.
//
// ONDE MUDAR AS COISAS:
//   - O nome que aparece de cada moldura -> NomeMoldura, logo abaixo
//   - As cores de cada moldura           -> dentro de cada "case"
//   - Os emojis à volta (🌸, ⭐, ☁️...)  -> a lista "enfeites" de cada case
//   - A grossura de todas as molduras    -> "limites.maxWidth * 0.09"
//
// IMPORTANTE: os tamanhos aqui são calculados a partir de "p"
// (a grossura da moldura). Por exemplo "p * 0.3" = 30% da grossura.
// Assim a moldura fica bonita em qualquer tamanho de ecrã.

// A lista dos tipos de moldura que existem.
enum TipoMoldura { madeira, flores, estrelas, arcoIris }

// O nome de cada moldura, tal como aparece no ecrã.
// Podes mudar os textos entre plicas.
extension NomeMoldura on TipoMoldura {
  String get nome {
    switch (this) {
      case TipoMoldura.madeira:
        return 'Madeira';
      case TipoMoldura.flores:
        return 'Flores';
      case TipoMoldura.estrelas:
        return 'Estrelas';
      case TipoMoldura.arcoIris:
        return 'Arco-íris';
    }
  }
}

/// Põe uma moldura à volta do desenho (que tem
/// sempre o formato 3 x 4, como a folha de pintar).
class Moldura extends StatelessWidget {
  final TipoMoldura tipo;
  final Widget child;

  const Moldura({super.key, required this.tipo, required this.child});

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder diz-nos quanto espaço há disponível ("limites"),
    // para a moldura se ajustar ao tamanho.
    return LayoutBuilder(
      builder: (context, limites) {
        // GROSSURA DA MOLDURA: 9% (0.09) da largura disponível.
        // Aumenta (ex.: 0.12) para molduras mais grossas.
        final p = limites.maxWidth * 0.09; // grossura da moldura

        // A folha branca com o desenho, que fica dentro da moldura.
        // "raio" = quão redondos ficam os cantos da folha.
        Widget folha(double raio) => AspectRatio(
          aspectRatio: 3 / 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(raio),
            child: ColoredBox(color: Colors.white, child: child),
          ),
        );

        // "switch" escolhe o desenho conforme o tipo de moldura.
        switch (tipo) {
          // ---- MOLDURA DE MADEIRA ----
          case TipoMoldura.madeira:
            return Container(
              padding: EdgeInsets.all(p),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(p * 0.3),
                // Degradê de castanhos na diagonal (do canto de cima
                // à esquerda para o canto de baixo à direita),
                // para parecer madeira.
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFC08A56),
                    Color(0xFF8A5530),
                    Color(0xFFB07443),
                    Color(0xFF7A4724),
                  ],
                ),
              ),
              // Um fio dourado entre a madeira e a folha.
              child: Container(
                padding: EdgeInsets.all(p * 0.16),
                color: const Color(0xFFF3D27A), // cor do fio dourado
                child: folha(0), // 0 = folha com cantos retos
              ),
            );

          // ---- MOLDURA DE FLORES ----
          case TipoMoldura.flores:
            return _comEnfeites(
              p: p,
              base: Container(
                padding: EdgeInsets.all(p),
                decoration: BoxDecoration(
                  color: rosa, // cor de fundo da moldura
                  borderRadius: BorderRadius.circular(p * 0.9),
                  border: Border.all(color: Colors.white, width: p * 0.15),
                ),
                child: folha(p * 0.4),
              ),
              // Os emojis à volta da moldura e onde ficam:
              // topLeft = canto de cima à esquerda, topCenter = meio
              // de cima, centerLeft = meio da esquerda, etc.
              // Troca os emojis à vontade, ou apaga linhas.
              enfeites: {
                Alignment.topLeft: '🌸',
                Alignment.topRight: '🌸',
                Alignment.bottomLeft: '🌸',
                Alignment.bottomRight: '🌸',
                Alignment.topCenter: '🌷',
                Alignment.bottomCenter: '🌷',
                Alignment.centerLeft: '🌼',
                Alignment.centerRight: '🌼',
              },
            );

          // ---- MOLDURA DE ESTRELAS (céu à noite) ----
          case TipoMoldura.estrelas:
            return _comEnfeites(
              p: p,
              base: Container(
                padding: EdgeInsets.all(p),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(p * 0.6),
                  // Degradê de cima para baixo: azul-noite -> roxo.
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2C2A6B), Color(0xFF5B3F9E)],
                  ),
                ),
                child: folha(p * 0.2),
              ),
              enfeites: {
                Alignment.topLeft: '⭐',
                Alignment.topRight: '⭐',
                Alignment.bottomLeft: '⭐',
                Alignment.bottomRight: '⭐',
                Alignment.topCenter: '🌙',
                Alignment.bottomCenter: '✨',
                Alignment.centerLeft: '✨',
                Alignment.centerRight: '✨',
              },
            );

          // ---- MOLDURA ARCO-ÍRIS ----
          case TipoMoldura.arcoIris:
            return _comEnfeites(
              p: p,
              base: Container(
                padding: EdgeInsets.all(p * 0.85),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(p),
                  // SweepGradient = as cores dão a volta à moldura,
                  // como os ponteiros de um relógio. A primeira e a
                  // última cor são iguais para não haver um "corte".
                  gradient: const SweepGradient(
                    colors: [
                      Color(0xFFFF6B6B),
                      Color(0xFFFFA94D),
                      Color(0xFFFFE066),
                      Color(0xFF8CE99A),
                      Color(0xFF74C0FC),
                      Color(0xFFB197FC),
                      Color(0xFFFF6B6B),
                    ],
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.all(p * 0.15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(p * 0.4),
                  ),
                  child: folha(p * 0.3),
                ),
              ),
              enfeites: {
                Alignment.topLeft: '☁️',
                Alignment.topRight: '☁️',
                Alignment.bottomLeft: '☁️',
                Alignment.bottomRight: '☁️',
                Alignment.topCenter: '🌈',
              },
            );
        }
      },
    );
  }

  // Põe os emojis (enfeites) por cima da moldura, nos sítios
  // indicados (cantos, meio de cima, etc.).
  Widget _comEnfeites({
    required double p,
    required Widget base,
    required Map<Alignment, String> enfeites,
  }) {
    // TAMANHO DOS EMOJIS: um pouco maior do que a grossura da
    // moldura (1.05). Aumenta para emojis maiores.
    final tamanho = p * 1.05;
    return Stack(
      children: [
        base,
        for (final e in enfeites.entries)
          Positioned.fill(
            child: Align(
              alignment: e.key,
              child: SizedBox(
                width: tamanho,
                height: tamanho,
                child: FittedBox(child: Text(e.value)),
              ),
            ),
          ),
      ],
    );
  }
}
