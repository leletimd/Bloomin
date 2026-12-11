import 'package:flutter/material.dart';

import '../../tema/cores.dart';
import 'desenhos.dart';
import 'galeria_page.dart';
import 'pintar_page.dart';

// ==========================================
// MUNDO DAS CORES
// ==========================================
// Aqui a criança escolhe o que quer pintar:
// uma folha em branco ou um dos desenhos.
// Também pode abrir a galeria.
//
// ONDE MUDAR AS COISAS:
//   - Título "Mundo das cores"         -> logo no início do build()
//   - Cartão da galeria (cores, textos) -> "Botão da galeria"
//   - Frase "O que vamos pintar hoje?"  -> por baixo da galeria
//   - Cores dos cartões dos desenhos    -> _coresCartoes
//   - Tamanho dos cartões dos desenhos  -> maxCrossAxisExtent
//   - Que desenhos aparecem             -> lib/telas/pintura/desenhos.dart

class MundoCoresPage extends StatelessWidget {
  const MundoCoresPage({super.key});

  // Cores de fundo dos cartões dos desenhos, usadas à vez
  // (1.º rosa, 2.º verde, 3.º amarelo, 4.º lilás, e repete).
  static const _coresCartoes = [rosa, verde, amarelo, lilas];

  // Abre o ecrã de pintar. "desenho" é null quando se escolhe
  // a folha em branco.
  Future<void> _pintar(BuildContext context, Desenho? desenho) async {
    final guardou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => PintarPage(desenho: desenho)),
    );
    // Depois de guardar, mostramos logo a galeria.
    if (guardou == true && context.mounted) {
      _abrirGaleria(context);
    }
  }

  // Abre o ecrã da galeria (galeria_page.dart).
  void _abrirGaleria(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GaleriaPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // CustomScrollView = uma lista que desliza com o dedo e que
        // pode misturar partes normais com uma grelha.
        // Cada "Sliver..." é um pedaço dessa lista.
        child: CustomScrollView(
          slivers: [
            // TOPO: seta para voltar + título
            SliverToBoxAdapter(
              child: Padding(
                // fromLTRB = espaço à Esquerda, em Cima, à Direita, em Baixo
                // (Left, Top, Right, Bottom).
                padding: const EdgeInsets.fromLTRB(10, 8, 20, 0),
                child: Row(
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
                      'Mundo das cores 🎨',
                      style: TextStyle(
                        fontSize: 24, // tamanho do título
                        fontWeight: FontWeight.w900,
                        color: roxo,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Botão da galeria
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                child: InkWell(
                  onTap: () => _abrirGaleria(context),
                  borderRadius: BorderRadius.circular(25),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      // Degradê de lilás para rosa (podes trocar as cores).
                      gradient: const LinearGradient(colors: [lilas, rosa]),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Row(
                      children: [
                        Text('🖼️', style: TextStyle(fontSize: 38)),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Galeria',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Vê todas as tuas pinturas!',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(22, 16, 22, 4),
                child: Text(
                  'O que vamos pintar hoje? ✏️',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: texto,
                  ),
                ),
              ),
            ),

            // Folha em branco + desenhos
            // Uma grelha (como uma tabela) com um cartão por desenho.
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  // Largura MÁXIMA de cada cartão. Mais pequeno = cabem
                  // mais cartões por linha; maior = menos e maiores.
                  maxCrossAxisExtent: 230,
                  mainAxisSpacing: 14, // espaço entre linhas
                  crossAxisSpacing: 14, // espaço entre colunas
                  // Largura a dividir pela altura. 0.85 = um pouco
                  // mais alto do que largo. 1 = quadrado.
                  childAspectRatio: 0.85,
                ),
                // +1 porque o primeiro cartão é a folha em branco.
                itemCount: desenhos.length + 1,
                itemBuilder: (context, i) {
                  // O cartão 0 é a folha em branco (sem desenho);
                  // os outros são os desenhos da lista, por ordem.
                  final desenho = i == 0 ? null : desenhos[i - 1];
                  return _CartaoDesenho(
                    desenho: desenho,
                    cor: _coresCartoes[i % _coresCartoes.length],
                    aoClicar: () => _pintar(context, desenho),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------
// CARTÃO DE UM DESENHO
// ------------------------------------------
// Um cartão colorido com a miniatura do desenho num quadrado
// branco e o nome por baixo. Mudar aqui muda em todos os cartões.
class _CartaoDesenho extends StatelessWidget {
  final Desenho? desenho;
  final Color cor;
  final VoidCallback aoClicar;

  const _CartaoDesenho({
    required this.desenho,
    required this.cor,
    required this.aoClicar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: aoClicar,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                // Se for a folha em branco, mostra ✨;
                // senão, desenha a miniatura do contorno.
                child: desenho == null
                    ? const Center(
                        child: Text('✨', style: TextStyle(fontSize: 40)),
                      )
                    : CustomPaint(painter: _MiniaturaPainter(desenho!)),
              ),
            ),
            const SizedBox(height: 8),
            // O nome do desenho. "??" = se não houver desenho,
            // escreve 'Folha em branco'.
            Text(
              desenho?.nome ?? 'Folha em branco',
              style: const TextStyle(
                fontSize: 15, // tamanho do nome
                fontWeight: FontWeight.bold,
                color: texto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Desenha a miniatura (o contorno pequenino) dentro do cartão.
// margem: 0.1 = 10% de espaço à volta; grossura = grossura da linha.
class _MiniaturaPainter extends CustomPainter {
  const _MiniaturaPainter(this.desenho);

  final Desenho desenho;

  @override
  void paint(Canvas canvas, Size size) {
    desenharContorno(
      canvas,
      size,
      desenho.contorno,
      margem: 0.1,
      grossura: 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniaturaPainter oldDelegate) =>
      oldDelegate.desenho != desenho;
}
