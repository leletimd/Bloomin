import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../servicos/sons_musica.dart';
import '../../tema/cores.dart';
import 'componentes_musica.dart';

// ==========================================
// BATERIA
// ==========================================
// Este ecrã desenha uma bateria a sério, vista de frente:
//
//      🟡 prato de choque          🟡 prato grande
//           (esquerda)    🥁 tom       (direita)
//        🥁 tarola      ⭕ BOMBO      🥁 tom de chão
//
// Cada peça é desenhada com formas simples (elipses, retângulos,
// linhas) num "CustomPainter" (um pintor que desenha à mão).
// Tocar numa peça faz o som e uma pequena animação.
// O botão "Ritmo" toca uma batida para a criança acompanhar.
//
// 📌 COMO MUDAR AS COISAS MAIS COMUNS:
//  - Cores das peças          → lista _pecas (campo "cor")
//  - Nomes das peças          → lista _pecas (campo "nome")
//  - Posição e tamanho        → lista _pecas (campos "deitado" e "aoAlto")
//  - Cor dos pratos (dourado) → constantes _dourado e _douradoEscuro
//  - Velocidade do ritmo      → procura "milliseconds: 300"
//  - Frases do ecrã           → procura o texto entre aspas

// 🎨 Cores dos pratos e dos ferros (suportes).
const _dourado = Color(0xFFF7CF5E);
const _douradoEscuro = Color(0xFFD9A93A);
const _ferro = Color(0xFFB9B3C2);

// A bateria é desenhada numa "folha" com tamanho fixo.
// Depois o Flutter aumenta ou diminui essa folha para caber
// no ecrã. Há duas folhas: uma larga para o telemóvel deitado
// e uma comprida para o telemóvel ao alto.
const _folhaDeitado = Size(400, 300);
const _folhaAoAlto = Size(400, 560);

// Os tipos de desenho que uma peça pode ter.
enum _Forma { bombo, tambor, prato, pratoDeChoque }

// ------------------------------------------
// AS PEÇAS DA BATERIA
// ------------------------------------------
class _Peca {
  final PecaBateria som; // que som toca (ver sons_musica.dart)
  final String nome; // 🔤 nome escrito junto da peça
  final _Forma forma; // como é desenhada
  final Color cor; // 🎨 cor do corpo (nos pratos não se usa)
  // 📏 Onde fica e que tamanho tem, em cada folha.
  // Rect.fromLTWH(esquerda, topo, largura, altura).
  final Rect deitado;
  final Rect aoAlto;

  const _Peca({
    required this.som,
    required this.nome,
    required this.forma,
    required this.cor,
    required this.deitado,
    required this.aoAlto,
  });
}

// A ORDEM importa: as peças mais abaixo na lista ficam desenhadas
// POR CIMA das outras (o tom fica à frente do bombo, por exemplo).
const _pecas = [
  _Peca(
    som: PecaBateria.bombo,
    nome: 'Bombo',
    forma: _Forma.bombo,
    cor: lilas,
    deitado: Rect.fromLTWH(125, 118, 150, 150),
    aoAlto: Rect.fromLTWH(100, 285, 200, 200),
  ),
  _Peca(
    som: PecaBateria.tarola,
    nome: 'Tarola',
    forma: _Forma.tambor,
    cor: Color(0xFFFF9AA2),
    deitado: Rect.fromLTWH(28, 165, 100, 62),
    aoAlto: Rect.fromLTWH(4, 262, 132, 84),
  ),
  _Peca(
    som: PecaBateria.tomGrave,
    nome: 'Tom de chão',
    forma: _Forma.tambor,
    cor: Color(0xFF9AD0F5),
    deitado: Rect.fromLTWH(280, 160, 100, 90),
    aoAlto: Rect.fromLTWH(266, 300, 130, 118),
  ),
  _Peca(
    som: PecaBateria.tomAgudo,
    nome: 'Tom',
    forma: _Forma.tambor,
    cor: Color(0xFFB5EAD7),
    deitado: Rect.fromLTWH(160, 62, 80, 58),
    aoAlto: Rect.fromLTWH(140, 192, 120, 82),
  ),
  _Peca(
    som: PecaBateria.pratoChoque,
    nome: 'Prato de choque',
    forma: _Forma.pratoDeChoque,
    cor: _dourado,
    deitado: Rect.fromLTWH(6, 92, 96, 40),
    aoAlto: Rect.fromLTWH(4, 150, 136, 56),
  ),
  _Peca(
    som: PecaBateria.prato,
    nome: 'Prato',
    forma: _Forma.prato,
    cor: _dourado,
    deitado: Rect.fromLTWH(278, 38, 116, 44),
    aoAlto: Rect.fromLTWH(240, 92, 156, 60),
  ),
];

// ------------------------------------------
// O RITMO
// ------------------------------------------
// 8 passos que se repetem. Em cada passo tocam as peças da lista.
// Para mudar a batida, troca as peças de cada passo.
const _ritmo = <List<PecaBateria>>[
  [PecaBateria.bombo, PecaBateria.pratoChoque], // 1
  [PecaBateria.pratoChoque], // e
  [PecaBateria.tarola, PecaBateria.pratoChoque], // 2
  [PecaBateria.pratoChoque], // e
  [PecaBateria.bombo, PecaBateria.pratoChoque], // 3
  [PecaBateria.bombo, PecaBateria.pratoChoque], // e
  [PecaBateria.tarola, PecaBateria.pratoChoque], // 4
  [PecaBateria.pratoChoque], // e
];

class BateriaPage extends StatefulWidget {
  const BateriaPage({super.key});

  @override
  State<BateriaPage> createState() => _BateriaPageState();
}

class _BateriaPageState extends State<BateriaPage> {
  final Map<PecaBateria, Som> _sons = {};
  bool _pronto = false; // fica true quando os sons estão prontos

  // Cada peça tem um contador de batidas. Quando o número muda,
  // a peça sabe que tem de fazer a animação.
  final Map<PecaBateria, int> _batidas = {};

  Timer? _relogioRitmo; // o "relógio" do ritmo (null = parado)
  int _passoRitmo = 0;

  // Corre uma vez, quando o ecrã abre.
  @override
  void initState() {
    super.initState();
    _prepararSons();
  }

  // Cria os sons de todas as peças.
  Future<void> _prepararSons() async {
    await Future.wait(
      PecaBateria.values.map((peca) async {
        _sons[peca] = await Som.carregar(
          'bateria_${peca.name}',
          () => Sintetizador.bateria(peca),
        );
      }),
    );
    if (mounted) setState(() => _pronto = true);
  }

  // Corre quando se sai do ecrã: para o ritmo e desliga os sons.
  @override
  void dispose() {
    _relogioRitmo?.cancel();
    for (final som in _sons.values) {
      som.libertar();
    }
    super.dispose();
  }

  // Toca uma peça: faz o som e conta mais uma batida (animação).
  void _bater(PecaBateria peca) {
    _sons[peca]?.tocar();
    setState(() => _batidas[peca] = (_batidas[peca] ?? 0) + 1);
  }

  // Liga ou desliga o ritmo automático.
  void _ligarDesligarRitmo() {
    setState(() {
      if (_relogioRitmo != null) {
        _relogioRitmo!.cancel();
        _relogioRitmo = null;
      } else {
        _passoRitmo = 0;
        // ⏱ 300 milissegundos entre cada passo = 100 batidas por
        // minuto. Número mais pequeno = ritmo mais rápido.
        _relogioRitmo = Timer.periodic(const Duration(milliseconds: 300), (_) {
          // As peças também se mexem quando o ritmo as toca.
          for (final peca in _ritmo[_passoRitmo]) {
            _bater(peca);
          }
          _passoRitmo = (_passoRitmo + 1) % _ritmo.length;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final aTocarRitmo = _relogioRitmo != null;
    final deitado = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: creme, // 🎨 cor do fundo
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🔤 Título e botão do ritmo.
            BarraInstrumento(
              titulo: 'Bateria 🥁',
              extra: _pronto
                  ? BotaoPilula(
                      texto: aTocarRitmo ? '⏹ Parar' : '▶ Ritmo',
                      cor: aTocarRitmo ? rosa : verde,
                      escolhido: aTocarRitmo,
                      aoClicar: _ligarDesligarRitmo,
                    )
                  : null,
            ),
            // 🔤 Frase de ajuda. Ao alto, sugere virar o telemóvel,
            // porque deitado a bateria fica maior.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Text(
                deitado
                    ? 'Bate nos tambores e nos pratos! 🙌'
                    : 'Bate nos tambores e nos pratos! 🙌\n'
                          'Vira o telemóvel para a bateria ficar maior 🔄',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16, // 📏 tamanho da letra
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),
            ),
            Expanded(child: _pronto ? _bateria() : const ACarregarSons()),
          ],
        ),
      ),
    );
  }

  // Desenha a bateria inteira numa das folhas (deitado ou ao alto).
  // O FittedBox estica a folha para caber no espaço que houver.
  Widget _bateria() {
    return LayoutBuilder(
      builder: (context, limites) {
        final deitado = limites.maxWidth > limites.maxHeight;
        final folha = deitado ? _folhaDeitado : _folhaAoAlto;
        // Para cada peça, escolhemos a posição certa.
        Rect lugar(_Peca peca) => deitado ? peca.deitado : peca.aoAlto;

        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
          child: Center(
            child: FittedBox(
              child: SizedBox(
                width: folha.width,
                height: folha.height,
                child: Stack(
                  children: [
                    // 1) O tapete e os ferros (ficam atrás de tudo).
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _PintorFundo(
                          lugares: {
                            for (final peca in _pecas) peca.som: lugar(peca),
                          },
                        ),
                      ),
                    ),
                    // 2) As peças, pela ordem da lista _pecas.
                    for (final peca in _pecas)
                      Positioned.fromRect(
                        rect: lugar(peca),
                        child: _PecaTocavel(
                          peca: peca,
                          batidas: _batidas[peca.som] ?? 0,
                          aoBater: () => _bater(peca.som),
                        ),
                      ),
                    // 3) Os nomes das peças. IgnorePointer quer dizer
                    // que os nomes não "roubam" os toques.
                    for (final peca in _pecas) _nomeDaPeca(peca, lugar(peca)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _nomeDaPeca(_Peca peca, Rect lugar) {
    // Os pratos e o tom têm o nome por cima (por baixo ficaria
    // escondido atrás de outras peças). Os outros têm por baixo.
    final porCima =
        peca.som == PecaBateria.tomAgudo ||
        peca.som == PecaBateria.prato ||
        peca.som == PecaBateria.pratoChoque;
    return Positioned(
      left: lugar.left - 20,
      width: lugar.width + 40,
      top: porCima ? lugar.top - 20 : lugar.bottom + 2,
      child: IgnorePointer(
        child: Center(
          // Uma "etiqueta" branca para o nome se ler bem.
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              peca.nome,
              style: const TextStyle(
                fontSize: 11, // 📏 tamanho dos nomes das peças
                fontWeight: FontWeight.w900,
                color: roxo,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------
// UMA PEÇA QUE SE PODE TOCAR
// ------------------------------------------
class _PecaTocavel extends StatefulWidget {
  final _Peca peca;
  final int batidas;
  final VoidCallback aoBater;

  const _PecaTocavel({
    required this.peca,
    required this.batidas,
    required this.aoBater,
  });

  @override
  State<_PecaTocavel> createState() => _PecaTocavelState();
}

class _PecaTocavelState extends State<_PecaTocavel>
    with SingleTickerProviderStateMixin {
  // A animação vai de 0 (acabou de levar uma pancada) até 1 (parada).
  late final AnimationController _animacao = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450), // ⏱ duração
    value: 1,
  );

  // Quando o contador de batidas muda, recomeça a animação.
  @override
  void didUpdateWidget(covariant _PecaTocavel antigo) {
    super.didUpdateWidget(antigo);
    if (widget.batidas != antigo.batidas) {
      _animacao.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animacao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ePrato =
        widget.peca.forma == _Forma.prato ||
        widget.peca.forma == _Forma.pratoDeChoque;

    // Listener reage logo que o dedo toca (mais rápido que um botão).
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => widget.aoBater(),
      child: AnimatedBuilder(
        animation: _animacao,
        builder: (context, _) {
          final t = _animacao.value;
          final forca = 1 - t; // 1 logo após a pancada, 0 no fim
          final pintura = CustomPaint(
            painter: _PintorPeca(
              forma: widget.peca.forma,
              cor: widget.peca.cor,
              brilho: forca,
            ),
            size: Size.infinite,
          );
          if (ePrato) {
            // Os pratos abanam de um lado para o outro.
            final angulo = sin(t * pi * 6) * 0.12 * forca;
            return Transform.rotate(angle: angulo, child: pintura);
          }
          // Os tambores encolhem um bocadinho e voltam ao normal.
          return Transform.scale(scale: 1 - 0.06 * forca, child: pintura);
        },
      ),
    );
  }
}

// ------------------------------------------
// OS PINTORES (desenham as formas)
// ------------------------------------------

/// Desenha o tapete e os ferros que seguram os pratos.
class _PintorFundo extends CustomPainter {
  // Onde está cada peça (para saber onde pôr os ferros).
  final Map<PecaBateria, Rect> lugares;

  const _PintorFundo({required this.lugares});

  @override
  void paint(Canvas canvas, Size size) {
    // O "chão" fica um bocadinho acima do fundo da folha.
    final chao = size.height - 36;

    // 🎨 O tapete por baixo da bateria.
    final tapete = Paint()..color = rosa.withValues(alpha: 0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, chao - 26, size.width - 20, 56),
        const Radius.circular(28),
      ),
      tapete,
    );

    final ferro = Paint()
      ..color = _ferro
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Ferros dos dois pratos: do centro do prato até ao chão.
    for (final prato in [PecaBateria.pratoChoque, PecaBateria.prato]) {
      final r = lugares[prato]!;
      _suporte(canvas, ferro, x: r.center.dx, topo: r.center.dy, chao: chao);
    }

    // Ferro da tarola: do fundo da tarola até ao chão.
    final tarola = lugares[PecaBateria.tarola]!;
    _suporte(
      canvas,
      ferro,
      x: tarola.center.dx + 10,
      topo: tarola.bottom - 10,
      chao: chao,
      alturaPernas: 14,
    );

    // As duas pernas do tom de chão.
    final tomChao = lugares[PecaBateria.tomGrave]!;
    canvas.drawLine(
      Offset(tomChao.left + 12, tomChao.bottom - 20),
      Offset(tomChao.left + 8, chao + 4),
      ferro,
    );
    canvas.drawLine(
      Offset(tomChao.right - 12, tomChao.bottom - 20),
      Offset(tomChao.right - 8, chao + 4),
      ferro,
    );

    // Ferro que liga o tom ao bombo.
    final tom = lugares[PecaBateria.tomAgudo]!;
    final bombo = lugares[PecaBateria.bombo]!;
    canvas.drawLine(
      Offset(tom.center.dx, tom.bottom - 10),
      Offset(tom.center.dx, bombo.top + 18),
      ferro,
    );
  }

  // Um ferro: uma linha a direito e três "pernas" no chão.
  void _suporte(
    Canvas canvas,
    Paint ferro, {
    required double x,
    required double topo,
    required double chao,
    double alturaPernas = 22,
  }) {
    canvas.drawLine(Offset(x, topo), Offset(x, chao - alturaPernas), ferro);
    canvas.drawLine(
      Offset(x, chao - alturaPernas),
      Offset(x - 18, chao),
      ferro,
    );
    canvas.drawLine(
      Offset(x, chao - alturaPernas),
      Offset(x + 18, chao),
      ferro,
    );
    canvas.drawLine(Offset(x, chao - alturaPernas), Offset(x, chao), ferro);
  }

  @override
  bool shouldRepaint(_PintorFundo antigo) => antigo.lugares != lugares;
}

/// Desenha uma peça (bombo, tambor ou prato).
class _PintorPeca extends CustomPainter {
  final _Forma forma;
  final Color cor;
  final double brilho; // 0 = normal, 1 = acabou de levar pancada

  _PintorPeca({required this.forma, required this.cor, required this.brilho});

  @override
  void paint(Canvas canvas, Size size) {
    switch (forma) {
      case _Forma.bombo:
        _bombo(canvas, size);
      case _Forma.tambor:
        _tambor(canvas, size);
      case _Forma.prato:
        _prato(canvas, size, duplo: false);
      case _Forma.pratoDeChoque:
        _prato(canvas, size, duplo: true);
    }
  }

  // O bombo visto de frente: um círculo grande com a pele clara.
  void _bombo(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final raio = size.shortestSide / 2;

    // Corpo colorido (o aro de fora).
    canvas.drawCircle(centro, raio, Paint()..color = cor);
    // Aro branco.
    canvas.drawCircle(
      centro,
      raio - 8,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    // 🎨 A pele: creme, e fica amarelada quando se bate.
    final pele = Color.lerp(creme, const Color(0xFFFFF1B8), brilho)!;
    canvas.drawCircle(centro, raio - 12, Paint()..color = pele);

    // Os parafusos à volta (bolinhas).
    final parafuso = Paint()..color = Colors.white;
    for (var i = 0; i < 10; i++) {
      final angulo = i * 2 * pi / 10;
      canvas.drawCircle(
        centro + Offset(cos(angulo), sin(angulo)) * (raio - 4),
        2.6,
        parafuso,
      );
    }

    // 🔤 O nome da marca na pele do bombo.
    _escrever(canvas, 'Bloomin 🌷', centro, 20, roxo);
  }

  // Um tambor visto um bocadinho de cima: a pele é uma elipse
  // e o corpo é um retângulo com o fundo arredondado.
  void _tambor(Canvas canvas, Size size) {
    final alturaPele = size.width * 0.32;
    final pele = Rect.fromLTWH(0, 0, size.width, alturaPele);
    final fundo = Rect.fromLTWH(
      0,
      size.height - alturaPele,
      size.width,
      alturaPele,
    );

    // Corpo: retângulo do meio da pele até ao meio do fundo,
    // mais a metade de baixo da elipse do fundo.
    final corpo = Path()
      ..moveTo(0, alturaPele / 2)
      ..lineTo(0, size.height - alturaPele / 2)
      ..arcTo(fundo, pi, -pi, false)
      ..lineTo(size.width, alturaPele / 2)
      ..close();
    canvas.drawPath(corpo, Paint()..color = cor);

    // Riscas brancas no corpo (os ferrinhos de afinar).
    final risca = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 2.5;
    for (var i = 1; i <= 4; i++) {
      final x = size.width * i / 5;
      canvas.drawLine(
        Offset(x, alturaPele * 0.8),
        Offset(x, size.height - alturaPele * 0.3),
        risca,
      );
    }

    // 🎨 Pele por cima: creme, amarelada quando se bate.
    final corPele = Color.lerp(creme, const Color(0xFFFFF1B8), brilho)!;
    canvas.drawOval(pele, Paint()..color = corPele);
    canvas.drawOval(
      pele.deflate(1.5),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  // Um prato: uma elipse dourada fininha com uma "bossa" no meio.
  // O prato de choque são dois pratos, um em cima do outro.
  void _prato(Canvas canvas, Size size, {required bool duplo}) {
    final alturaPrato = duplo ? size.height * 0.42 : size.height * 0.6;
    final corPrato = Color.lerp(_dourado, Colors.white, brilho * 0.5)!;

    void umPrato(double y) {
      final rect = Rect.fromLTWH(0, y, size.width, alturaPrato);
      canvas.drawOval(rect, Paint()..color = corPrato);
      canvas.drawOval(
        rect,
        Paint()
          ..color = _douradoEscuro
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      // A bossa (o bocadinho levantado no centro).
      canvas.drawOval(
        Rect.fromCenter(
          center: rect.center,
          width: size.width * 0.22,
          height: alturaPrato * 0.5,
        ),
        Paint()..color = _douradoEscuro,
      );
    }

    if (duplo) {
      umPrato(size.height * 0.08);
      umPrato(size.height * 0.45);
    } else {
      umPrato(size.height * 0.2);
    }
  }

  void _escrever(
    Canvas canvas,
    String texto,
    Offset centro,
    double tamanho,
    Color corTexto,
  ) {
    final pintor = TextPainter(
      text: TextSpan(
        text: texto,
        style: TextStyle(
          fontSize: tamanho,
          fontWeight: FontWeight.w900,
          color: corTexto,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    pintor.paint(canvas, centro - Offset(pintor.width / 2, pintor.height / 2));
  }

  @override
  bool shouldRepaint(_PintorPeca antigo) =>
      antigo.brilho != brilho || antigo.cor != cor;
}
