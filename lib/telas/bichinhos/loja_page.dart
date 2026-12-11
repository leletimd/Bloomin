import 'package:flutter/material.dart';

import '../../componentes/celebracao.dart';
import '../../servicos/sons_bichinhos.dart';
import '../../tema/cores.dart';
import 'bichinho_desenho.dart';
import 'estado_bichinhos.dart';
import 'precos.dart';
import 'roupas_desenho.dart';

// ==========================================
// LOJA DO BLOO E DA MIN 🛒
// ==========================================
// É a divisão "Loja" da casa (ver cuidar_page.dart).
// Quase sem palavras (as crianças ainda estão a aprender a ler):
// cada cartão mostra o desenho e o preço em moedas 🪙.
// Três abas:
//   🍎 Comida -> cada compra põe 1 na despensa (é dos dois)
//   👕 Roupas -> vão para o guarda-roupa do bichinho escolhido
//                lá em cima (a carinha dele aparece no topo)
//   🧪 Poções -> enchem logo UMA barra do bichinho escolhido até 100
//
// Os PREÇOS e as coisas à venda estão em precos.dart.
//
// ONDE MUDAR AS COISAS:
//   - Ícones das abas             -> Tab(...), no build()
//   - Aviso quando faltam moedas  -> _comprar()
//   - Aspeto dos cartões          -> _CartaoLoja, no fim
//   - Desenho das poções          -> _PocaoPainter, no fim
//   - Quantos cartões por linha   -> crossAxisCount: 3

class LojaConteudo extends StatelessWidget {
  final Bichinho paraQuem; // para quem são as roupas e as poções

  const LojaConteudo({super.key, required this.paraQuem});

  void _comprar(
    BuildContext context,
    ResultadoCompra resultado,
    int preco, {
    Efeito som = Efeito.moeda,
  }) {
    final estado = EstadoBichinhos.instancia;
    switch (resultado) {
      case ResultadoCompra.comprado:
        SonsBichinhos.instancia.tocar(som);
        mostrarCelebracao(
          context,
          imagem: imagemReacao(paraQuem.id, Reacao.bem),
        );
      case ResultadoCompra.semMoedas:
        final faltam = preco - estado.moedas;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              // "faltam X moedas -> vai pintar ou tocar música"
              content: Text(
                '🪙 −$faltam   ➜   🎨 🎵',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22),
              ),
              backgroundColor: roxo,
              behavior: SnackBarBehavior.floating,
            ),
          );
      case ResultadoCompra.jaTem:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoBichinhos.instancia;
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const TabBar(
            indicatorColor: lilas,
            labelStyle: TextStyle(fontSize: 28),
            tabs: [
              Tab(text: '🍎'),
              Tab(text: '👕'),
              Tab(text: '🧪'),
            ],
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: estado,
              builder: (context, _) => TabBarView(
                children: [
                  _grelha([
                    for (final c in comidas)
                      _CartaoLoja(
                        desenho: Text(
                          c.emoji,
                          style: const TextStyle(fontSize: 44),
                        ),
                        preco: c.preco,
                        quantas: estado.despensa[c.id] ?? 0,
                        aoComprar: () =>
                            _comprar(context, estado.comprarComida(c), c.preco),
                      ),
                  ]),
                  _comCarinha(
                    _grelha([
                      for (final r in roupas)
                        _CartaoLoja(
                          desenho: DesenhoRoupa(
                            roupa: r,
                            cor: r.cores.first,
                            tamanho: 58,
                          ),
                          preco: r.preco,
                          jaTem: paraQuem.roupeiro.contains(r.id),
                          aoComprar: () => _comprar(
                            context,
                            estado.comprarRoupa(paraQuem, r),
                            r.preco,
                          ),
                        ),
                    ]),
                  ),
                  _comCarinha(
                    _grelha([
                      for (final p in pocoes)
                        _CartaoLoja(
                          desenho: SizedBox(
                            width: 58,
                            height: 58,
                            child: CustomPaint(
                              painter: _PocaoPainter(aspetoBarra[p.barra]!.$2),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 18),
                                  child: Text(
                                    aspetoBarra[p.barra]!.$1,
                                    style: const TextStyle(fontSize: 20),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          preco: p.preco,
                          aoComprar: () => _comprar(
                            context,
                            estado.comprarPocao(paraQuem, p),
                            p.preco,
                            som: Efeito.pocao,
                          ),
                        ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // A carinha de quem vai receber (em vez de uma frase).
  Widget _comCarinha(Widget grelha) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('➜', style: TextStyle(fontSize: 22, color: roxo)),
              const SizedBox(width: 6),
              Container(
                decoration: const BoxDecoration(
                  color: lilas,
                  shape: BoxShape.circle,
                ),
                child: ImagemBichinho(paraQuem.id, Reacao.feliz, tamanho: 48),
              ),
            ],
          ),
        ),
        Expanded(child: grelha),
      ],
    );
  }

  Widget _grelha(List<Widget> cartoes) {
    return GridView.count(
      crossAxisCount: 3, // 📏 cartões por linha
      padding: const EdgeInsets.all(12),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.85,
      children: cartoes,
    );
  }
}

class _CartaoLoja extends StatelessWidget {
  final Widget desenho;
  final int preco;
  final int? quantas; // quantas já há na despensa
  final bool jaTem; // roupa já comprada
  final VoidCallback aoComprar;

  const _CartaoLoja({
    required this.desenho,
    required this.preco,
    required this.aoComprar,
    this.quantas,
    this.jaTem = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: jaTem ? null : aoComprar,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6)],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                desenho,
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: jaTem ? verde : lilas,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    jaTem ? '✓' : '🪙 $preco',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: jaTem ? roxo : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            // Quantas já há na despensa (bolinha no canto).
            if ((quantas ?? 0) > 0)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: amarelo,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$quantas',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: roxo,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Um frasco de poção redondinho, com o líquido da cor da barra.
class _PocaoPainter extends CustomPainter {
  final Color cor;
  _PocaoPainter(this.cor);

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    final contorno = Paint()
      ..color = const Color(0xFF7A6A8C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    // rolha
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l * 0.4, 0, l * 0.2, a * 0.14),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFC98E5C),
    );
    // gargalo e bola
    final vidro = Path()
      ..addRect(Rect.fromLTWH(l * 0.38, a * 0.12, l * 0.24, a * 0.2))
      ..addOval(
        Rect.fromCenter(
          center: Offset(l / 2, a * 0.64),
          width: l * 0.8,
          height: a * 0.68,
        ),
      );
    c.drawPath(vidro, Paint()..color = const Color(0x66FFFFFF));
    // líquido (metade de baixo da bola)
    c.save();
    c.clipPath(vidro);
    c.drawRect(Rect.fromLTWH(0, a * 0.48, l, a), Paint()..color = cor);
    c.restore();
    c.drawPath(vidro, contorno);
    // brilho
    c.drawCircle(
      Offset(l * 0.34, a * 0.52),
      l * 0.06,
      Paint()..color = const Color(0xCCFFFFFF),
    );
  }

  @override
  bool shouldRepaint(_PocaoPainter antigo) => antigo.cor != cor;
}
