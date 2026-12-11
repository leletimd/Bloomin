import 'package:flutter/material.dart';

import '../../tema/cores.dart';
import 'bateria_page.dart';
import 'piano_page.dart';
import 'violao_page.dart';

// ==========================================
// PEQUENOS MÚSICOS
// ==========================================
// Ecrã onde a criança escolhe o instrumento que quer tocar.
//
// 📌 Para mudar o emoji, nome, frase ou cor de um instrumento,
// muda os valores dentro de cada _CartaoInstrumento(...) abaixo.
// Para acrescentar um instrumento novo, copia um desses blocos.

class PequenosMusicosPage extends StatelessWidget {
  const PequenosMusicosPage({super.key});

  void _abrir(BuildContext context, Widget pagina) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => pagina));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creme,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(10, 8, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: roxo,
                    size: 28,
                  ),
                ),
                const Text(
                  'Pequenos músicos 🎵', // 🔤 título
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: roxo,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 12, 0, 16),
              child: Text(
                'Que instrumento queres tocar? 🎶', // 🔤 pergunta
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Column(
                children: [
                  _CartaoInstrumento(
                    emoji: '🎹',
                    nome: 'Piano',
                    descricao: 'Toca as notas e aprende músicas!',
                    cor: rosa,
                    aoClicar: () => _abrir(context, const PianoPage()),
                  ),
                  _CartaoInstrumento(
                    emoji: '🥁',
                    nome: 'Bateria',
                    descricao: 'Bate nos tambores e faz barulho!',
                    cor: amarelo,
                    aoClicar: () => _abrir(context, const BateriaPage()),
                  ),
                  _CartaoInstrumento(
                    emoji: '🎸',
                    nome: 'Violão',
                    descricao: 'Passa o dedo pelas cordas!',
                    cor: verde,
                    aoClicar: () => _abrir(context, const ViolaoPage()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoInstrumento extends StatelessWidget {
  final String emoji;
  final String nome;
  final String descricao;
  final Color cor;
  final VoidCallback aoClicar;

  const _CartaoInstrumento({
    required this.emoji,
    required this.nome,
    required this.descricao,
    required this.cor,
    required this.aoClicar,
  });

  // Desenha um cartão: bolinha branca com o emoji + nome + frase.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16), // 📏 espaço entre cartões
      child: InkWell(
        onTap: aoClicar,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: roxo.withValues(alpha: 0.12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 74, // 📏 tamanho da bolinha do emoji
                height: 74,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 40),
                ), // 📏 emoji
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome,
                      style: const TextStyle(
                        fontSize: 22, // 📏 tamanho do nome
                        fontWeight: FontWeight.w900,
                        color: texto,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(descricao, style: const TextStyle(color: roxo)),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill_rounded, color: roxo, size: 34),
            ],
          ),
        ),
      ),
    );
  }
}
