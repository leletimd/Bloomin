import 'package:flutter/material.dart';

import '../../tema/cores.dart';

// ==========================================
// PEÇAS PARTILHADAS PELOS INSTRUMENTOS
// ==========================================
// Pedacinhos de ecrã que o piano, a bateria e o violão usam.
// Mudar aqui muda nos três instrumentos ao mesmo tempo.

/// Barra de cima com o botão de voltar e o nome do instrumento.
class BarraInstrumento extends StatelessWidget {
  final String titulo;
  final Widget? extra;

  const BarraInstrumento({super.key, required this.titulo, this.extra});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 12, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: roxo, size: 28),
          ),
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 23, // 📏 tamanho do título
                fontWeight: FontWeight.w900,
                color: roxo, // 🎨 cor do título
              ),
            ),
          ),
          // Um botão extra à direita (ex.: o "Ritmo" da bateria).
          ?extra,
        ],
      ),
    );
  }
}

/// Mostrado enquanto os sons estão a ser preparados.
class ACarregarSons extends StatelessWidget {
  const ACarregarSons({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: lilas), // 🎨 a rodinha
          SizedBox(height: 16),
          Text(
            'A afinar o instrumento... 🎶', // 🔤 frase de espera
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: roxo,
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão redondinho em forma de "pílula" (para escolher músicas,
/// acordes, ritmos...).
class BotaoPilula extends StatelessWidget {
  final String texto;
  final Color cor;
  final bool escolhido;
  final VoidCallback aoClicar;

  const BotaoPilula({
    super.key,
    required this.texto,
    required this.cor,
    required this.escolhido,
    required this.aoClicar,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: aoClicar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        // 📏 Espaço dentro do botão (dos lados e em cima/baixo).
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          // 🎨 Escolhido = pintado com a sua cor. Senão = branco.
          color: escolhido ? cor : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: escolhido ? roxo : cor,
            width: escolhido ? 3 : 2,
          ),
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 15, // 📏 tamanho da letra dos botões
            fontWeight: escolhido ? FontWeight.w900 : FontWeight.bold,
            color: roxo,
          ),
        ),
      ),
    );
  }
}
