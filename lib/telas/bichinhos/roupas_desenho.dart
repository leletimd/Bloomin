import 'dart:math';

import 'package:flutter/material.dart';

import 'bichinho_desenho.dart';
import 'precos.dart';

// ==========================================
// AS ROUPAS DESENHADAS (E OS ÓCULOS DO BLOO)
// ==========================================
// As roupas não são imagens: são desenhadas aqui com formas
// simples (círculos, retângulos...). Assim podem ter várias cores
// e encaixam na cabeça do Bloo e da Min em TODAS as caras.
//
// Como funciona o encaixe:
//   Cada imagem de reação tem 3 pontos medidos (em píxeis da
//   imagem, que tem 261 x 261):
//     topo    -> o cimo da cabeça, ao meio (para os chapéus)
//     olhos   -> o meio entre os dois olhos (para os óculos)
//     pescoco -> onde começa a camisa (para cachecóis e medalhas)
//   e "espaco", a distância entre os olhos. As roupas crescem
//   ou encolhem conforme esta distância (cabeça maior = roupa maior).
//
// ONDE MUDAR AS COISAS:
//   - Uma roupa está um bocadinho fora do sítio numa cara
//       -> muda os números dessa cara em encaixes (lá em baixo)
//   - A forma de uma roupa -> a função com o nome dela (_coroa,
//       _cartola, _bone, ...)
//   - Os óculos do Bloo   -> lentesBloo e _oculosDoBloo
//   - As cores            -> em precos.dart (lista roupas)

/// Os pontos de encaixe de UMA imagem (em píxeis da imagem 261 x 261).
class Encaixe {
  final Offset topo;
  final Offset olhos;
  final double espaco; // distância entre os olhos
  final Offset pescoco;
  const Encaixe(this.topo, this.olhos, this.espaco, this.pescoco);
}

/// Tamanho das imagens das reações (são quadradas).
const double ladoImagem = 261;

// 📌 OS PONTOS DE CADA CARA
// (medidos nas imagens; aumenta o segundo número para DESCER,
// o primeiro para ir para a DIREITA).
// As caras que não estão aqui usam os pontos da cara "tranquilo".
const Map<String, Map<Reacao, Encaixe>> encaixes = {
  'bloo': {
    // folha nova
    Reacao.tranquilo: Encaixe(Offset(128, 48), Offset(130, 115), 60, Offset(131, 176)),
    Reacao.fome: Encaixe(Offset(130, 49), Offset(130, 115), 60, Offset(130, 173)),
    Reacao.sono: Encaixe(Offset(131, 63), Offset(135, 123), 57, Offset(128, 178)),
    Reacao.infeliz: Encaixe(Offset(130, 58), Offset(133, 117), 65, Offset(130, 177)),
    Reacao.banho: Encaixe(Offset(131, 62), Offset(133, 118), 59, Offset(131, 175)),
    Reacao.lavar: Encaixe(Offset(130, 52), Offset(130, 117), 55, Offset(130, 178)),
    Reacao.carinho: Encaixe(Offset(135, 59), Offset(138, 113), 59, Offset(135, 175)),
    Reacao.bem: Encaixe(Offset(131, 57), Offset(135, 117), 57, Offset(131, 187)),
    // folha antiga
    Reacao.feliz: Encaixe(
      Offset(131, 44),
      Offset(133, 99),
      58,
      Offset(135, 160),
    ),
    Reacao.preocupado: Encaixe(
      Offset(130, 52),
      Offset(131, 114),
      57,
      Offset(130, 172),
    ),
    Reacao.chorar: Encaixe(
      Offset(129, 47),
      Offset(129, 107),
      58,
      Offset(130, 165),
    ),
    Reacao.tonto: Encaixe(
      Offset(133, 60),
      Offset(128, 121),
      55,
      Offset(135, 177),
    ),
    Reacao.dormir: Encaixe(
      Offset(131, 65),
      Offset(139, 126),
      51,
      Offset(128, 174),
    ),
    Reacao.coracao: Encaixe(
      Offset(134, 73),
      Offset(136, 126),
      50,
      Offset(135, 172),
    ),
    Reacao.estrelas: Encaixe(
      Offset(130, 46),
      Offset(130, 114),
      60,
      Offset(130, 176),
    ),
    Reacao.aborrecido: Encaixe(
      Offset(125, 69),
      Offset(124, 121),
      50,
      Offset(127, 174),
    ),
  },
  'min': {
    // folha nova
    Reacao.tranquilo: Encaixe(Offset(130, 43), Offset(130, 111), 65, Offset(132, 176)),
    Reacao.fome: Encaixe(Offset(129, 40), Offset(128, 113), 73, Offset(132, 176)),
    Reacao.sono: Encaixe(Offset(130, 50), Offset(130, 125), 59, Offset(132, 174)),
    Reacao.infeliz: Encaixe(Offset(126, 55), Offset(128, 124), 67, Offset(129, 182)),
    Reacao.banho: Encaixe(Offset(130, 51), Offset(126, 118), 73, Offset(132, 175)),
    Reacao.lavar: Encaixe(Offset(130, 48), Offset(129, 115), 63, Offset(130, 170)),
    Reacao.carinho: Encaixe(Offset(129, 53), Offset(128, 116), 67, Offset(129, 172)),
    Reacao.bem: Encaixe(Offset(130, 49), Offset(130, 103), 65, Offset(132, 181)),
    // folha antiga
    Reacao.feliz: Encaixe(
      Offset(137, 37),
      Offset(134, 92),
      63,
      Offset(142, 160),
    ),
    Reacao.preocupado: Encaixe(
      Offset(132, 42),
      Offset(135, 115),
      57,
      Offset(131, 175),
    ),
    Reacao.chorar: Encaixe(
      Offset(132, 47),
      Offset(132, 116),
      57,
      Offset(133, 177),
    ),
    Reacao.tonto: Encaixe(
      Offset(133, 42),
      Offset(133, 115),
      58,
      Offset(132, 175),
    ),
    Reacao.dormir: Encaixe(
      Offset(136, 69),
      Offset(140, 126),
      55,
      Offset(128, 189),
    ),
    Reacao.coracao: Encaixe(
      Offset(138, 64),
      Offset(140, 121),
      52,
      Offset(140, 186),
    ),
    Reacao.estrelas: Encaixe(
      Offset(133, 39),
      Offset(133, 101),
      63,
      Offset(138, 174),
    ),
    Reacao.aborrecido: Encaixe(
      Offset(127, 56),
      Offset(128, 123),
      57,
      Offset(122, 176),
    ),
  },
};

Encaixe encaixeDe(String quem, Reacao r) {
  final deste = encaixes[quem] ?? encaixes['bloo']!;
  return deste[r] ?? deste[Reacao.tranquilo]!;
}

// 👓 OS ÓCULOS DO BLOO
// Na folha nova o Bloo tem sempre óculos, por isso isto só serve
// para as caras da folha antiga (menu, câmara, celebrações).
// Nalgumas imagens o Bloo aparece sem óculos (ou com os óculos
// meio apagados), por isso desenhamo-los sempre por cima, para
// ele ter SEMPRE os óculos bem feitos.
// (centro da lente esquerda, centro da lente direita, raio)
const Map<Reacao, (Offset, Offset, double)> lentesBloo = {
  Reacao.feliz: (Offset(103.8, 99.5), Offset(162.0, 99.1), 22.1),
  Reacao.preocupado: (Offset(102.5, 113.5), Offset(159.3, 114.9), 21.9),
  Reacao.tonto: (Offset(100.9, 116.9), Offset(155.8, 125.3), 21.7),
  Reacao.estrelas: (Offset(99.6, 113.8), Offset(159.5, 113.9), 23.8),
  Reacao.aborrecido: (Offset(98.9, 122.4), Offset(149.0, 120.3), 19.4),
  Reacao.confuso: (Offset(100.1, 114.3), Offset(153.0, 114.1), 20.8),
  Reacao.surpreso: (Offset(98.0, 113.4), Offset(153.6, 111.3), 21.9),
  Reacao.gritar: (Offset(98.6, 103.3), Offset(159.8, 105.1), 24.0),
  // estas três imagens não têm óculos: posição medida nos olhos
  Reacao.chorar: (Offset(100, 107), Offset(158, 107), 22),
  Reacao.dormir: (Offset(114, 126), Offset(165, 126), 21),
  Reacao.coracao: (Offset(111, 126), Offset(161, 126), 21),
};

// 🎨 Cor dos óculos do Bloo.
const Color _corOculosBloo = Color(0xFF6E7B8C);

/// Desenha os óculos do Bloo e as roupas vestidas, por cima da
/// imagem (o desenho ocupa o mesmo quadrado que a imagem).
class VestuarioPainter extends CustomPainter {
  final String quem;
  final Reacao reacao;
  final List<(Roupa, Color)> vestidas;

  VestuarioPainter({
    required this.quem,
    required this.reacao,
    required this.vestidas,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / ladoImagem);
    final e = encaixeDe(quem, reacao);
    final temOculosPorCima = vestidas.any((v) => v.$1.sitio == Sitio.olhos);
    if (quem == 'bloo' && !temOculosPorCima) {
      final lentes = lentesBloo[reacao];
      if (lentes != null) _oculosDoBloo(canvas, lentes);
    }
    // Primeiro o pescoço, depois os olhos e por fim a cabeça.
    for (final sitio in [Sitio.pescoco, Sitio.olhos, Sitio.cabeca]) {
      for (final (roupa, cor) in vestidas) {
        if (roupa.sitio == sitio) pintarRoupa(canvas, roupa, cor, e);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(VestuarioPainter antigo) =>
      antigo.quem != quem ||
      antigo.reacao != reacao ||
      antigo.vestidas.length != vestidas.length ||
      [
        for (var i = 0; i < vestidas.length; i++)
          vestidas[i] != antigo.vestidas[i],
      ].contains(true);
}

void _oculosDoBloo(Canvas c, (Offset, Offset, double) lentes) {
  final (esq, dir, r) = lentes;
  final aro = Paint()
    ..color = _corOculosBloo
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.6
    ..strokeCap = StrokeCap.round;
  c.drawCircle(esq, r, aro);
  c.drawCircle(dir, r, aro);
  // ponte entre as lentes
  final meio = (esq + dir) / 2;
  final ponte = Path()
    ..moveTo(esq.dx + r, esq.dy - 2)
    ..quadraticBezierTo(meio.dx, meio.dy - 9, dir.dx - r, dir.dy - 2);
  c.drawPath(ponte, aro);
  // hastes para os lados da cabeça
  c.drawLine(esq + Offset(-r, -3), esq + Offset(-r - r * 0.7, -6), aro);
  c.drawLine(dir + Offset(r, -3), dir + Offset(r + r * 0.7, -6), aro);
  // brilhinho nas lentes
  final brilho = Paint()
    ..color = const Color(0x66FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5
    ..strokeCap = StrokeCap.round;
  for (final l in [esq, dir]) {
    c.drawArc(
      Rect.fromCircle(center: l, radius: r * 0.7),
      -2.6,
      0.8,
      false,
      brilho,
    );
  }
}

// ---------- AJUDANTES DE CORES ----------
Color _escuro(Color c) => Color.lerp(c, Colors.black, 0.32)!;
Color _claro(Color c) => Color.lerp(c, Colors.white, 0.45)!;

Paint _tinta(Color c) => Paint()..color = c;
Paint _contorno(Color c, double u) => Paint()
  ..color = _escuro(c)
  ..style = PaintingStyle.stroke
  ..strokeWidth = u * 0.06
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round;

/// Desenha uma roupa no sítio certo do encaixe "e".
/// "icone" = true desenha-a centrada (para a loja e o roupeiro).
void pintarRoupa(
  Canvas c,
  Roupa roupa,
  Color cor,
  Encaixe e, {
  bool icone = false,
}) {
  final u = e.espaco;
  switch (roupa.id) {
    case 'coroa':
      _coroa(c, e.topo, u, cor);
    case 'cartola':
      _cartola(c, e.topo, u, cor);
    case 'bone':
      _bone(c, e.topo, u, cor);
    case 'palha':
      _palha(c, e.topo, u, cor);
    case 'formatura':
      _formatura(c, e.topo, u, cor);
    case 'laco':
      _laco(
        c,
        icone ? e.topo : e.topo + Offset(u * 0.62, u * 0.32),
        u,
        cor,
        icone ? 0 : 0.35,
      );
    case 'flor':
      _flor(c, icone ? e.topo : e.topo + Offset(u * 0.66, u * 0.34), u, cor);
    case 'oculos':
      _oculosDeSol(c, e.olhos, u, cor);
    case 'mergulho':
      _mergulho(c, e.olhos, u, cor);
    case 'cachecol':
      _cachecol(c, e.pescoco, u, cor);
    case 'lacinho':
      _laco(c, e.pescoco + Offset(0, u * 0.08), u * 0.75, cor, 0);
    case 'medalha':
      _medalha(c, e.pescoco, u, cor);
  }
}

// ---------- CABEÇA ----------
// "t" é o cimo da cabeça; as coordenadas estão em "u" (distância
// entre os olhos). y positivo = para baixo.

void _coroa(Canvas c, Offset t, double u, Color cor) {
  Offset p(double x, double y) => t + Offset(x * u, y * u);
  final forma = Path()
    ..moveTo(p(-0.62, 0.38).dx, p(-0.62, 0.38).dy)
    ..lineTo(p(-0.66, -0.42).dx, p(-0.66, -0.42).dy)
    ..lineTo(p(-0.32, -0.08).dx, p(-0.32, -0.08).dy)
    ..lineTo(p(0, -0.62).dx, p(0, -0.62).dy)
    ..lineTo(p(0.32, -0.08).dx, p(0.32, -0.08).dy)
    ..lineTo(p(0.66, -0.42).dx, p(0.66, -0.42).dy)
    ..lineTo(p(0.62, 0.38).dx, p(0.62, 0.38).dy)
    ..close();
  c.drawPath(forma, _tinta(cor));
  // faixa de baixo mais clara
  c.drawRect(
    Rect.fromPoints(p(-0.62, 0.18), p(0.62, 0.38)),
    _tinta(_claro(cor)),
  );
  c.drawPath(forma, _contorno(cor, u));
  // bolinhas nas pontas e pedras preciosas
  for (final (x, y) in [(-0.66, -0.42), (0.0, -0.62), (0.66, -0.42)]) {
    c.drawCircle(p(x, y), u * 0.09, _tinta(_claro(cor)));
    c.drawCircle(p(x, y), u * 0.09, _contorno(cor, u));
  }
  c.drawCircle(p(0, 0.06), u * 0.11, _tinta(const Color(0xFFE8443A)));
  c.drawCircle(p(-0.38, 0.1), u * 0.08, _tinta(const Color(0xFF3DBE9B)));
  c.drawCircle(p(0.38, 0.1), u * 0.08, _tinta(const Color(0xFF3D8BFF)));
}

void _cartola(Canvas c, Offset t, double u, Color cor) {
  Rect r(double x1, double y1, double x2, double y2) =>
      Rect.fromPoints(t + Offset(x1 * u, y1 * u), t + Offset(x2 * u, y2 * u));
  final corpo = RRect.fromRectAndRadius(
    r(-0.55, -1.0, 0.55, 0.28),
    Radius.circular(u * 0.08),
  );
  final aba = RRect.fromRectAndRadius(
    r(-0.92, 0.18, 0.92, 0.42),
    Radius.circular(u * 0.12),
  );
  c.drawRRect(corpo, _tinta(cor));
  c.drawRect(r(-0.55, -0.05, 0.55, 0.16), _tinta(const Color(0xFFFF7EB0)));
  c.drawRRect(corpo, _contorno(cor, u));
  c.drawRRect(aba, _tinta(cor));
  c.drawRRect(aba, _contorno(cor, u));
  // brilho
  c.drawRect(r(-0.4, -0.88, -0.3, -0.15), _tinta(_claro(cor).withAlpha(120)));
}

void _bone(Canvas c, Offset t, double u, Color cor) {
  final base = t + Offset(0, u * 0.42);
  final cupula = Path()
    ..addArc(
      Rect.fromCenter(center: base, width: u * 1.9, height: u * 1.6),
      pi,
      pi,
    )
    ..close();
  // pala (vista de frente, por baixo da cúpula)
  final pala = Rect.fromCenter(
    center: base + Offset(0, u * 0.06),
    width: u * 2.05,
    height: u * 0.36,
  );
  c.drawOval(pala, _tinta(_escuro(cor)));
  c.drawPath(cupula, _tinta(cor));
  c.drawPath(cupula, _contorno(cor, u));
  // costuras e botão
  final costura = _contorno(cor, u)..strokeWidth = u * 0.035;
  c.drawLine(base, base + Offset(0, -u * 0.8), costura);
  c.drawArc(
    Rect.fromCenter(center: base, width: u * 1.0, height: u * 1.6),
    pi,
    pi,
    false,
    costura,
  );
  c.drawCircle(base + Offset(0, -u * 0.8), u * 0.09, _tinta(_claro(cor)));
  // emblema
  c.drawCircle(base + Offset(0, -u * 0.32), u * 0.16, _tinta(Colors.white));
  c.drawCircle(base + Offset(0, -u * 0.32), u * 0.08, _tinta(_claro(cor)));
}

void _palha(Canvas c, Offset t, double u, Color fita) {
  const palha = Color(0xFFF2CF7A);
  final base = t + Offset(0, u * 0.3);
  final aba = Rect.fromCenter(
    center: base + Offset(0, u * 0.06),
    width: u * 2.9,
    height: u * 0.62,
  );
  c.drawOval(aba, _tinta(palha));
  c.drawOval(aba, _contorno(palha, u));
  final copa = Path()
    ..addArc(
      Rect.fromCenter(center: base, width: u * 1.45, height: u * 1.5),
      pi,
      pi,
    )
    ..close();
  c.drawPath(copa, _tinta(palha));
  // fita à volta
  c.drawRect(
    Rect.fromLTRB(
      base.dx - u * 0.72,
      base.dy - u * 0.24,
      base.dx + u * 0.72,
      base.dy,
    ),
    _tinta(fita),
  );
  c.drawPath(copa, _contorno(palha, u));
  // lacinho da fita
  _laco(c, base + Offset(u * 0.55, -u * 0.12), u * 0.55, fita, 0.2);
}

void _formatura(Canvas c, Offset t, double u, Color cor) {
  final base = t + Offset(0, u * 0.36);
  final barrete = Path()
    ..addArc(
      Rect.fromCenter(center: base, width: u * 1.4, height: u * 0.9),
      pi,
      pi,
    )
    ..close();
  c.drawPath(barrete, _tinta(cor));
  c.drawPath(barrete, _contorno(cor, u));
  final topo = base + Offset(0, -u * 0.48);
  final placa = Path()
    ..moveTo(topo.dx - u * 1.15, topo.dy)
    ..lineTo(topo.dx, topo.dy - u * 0.34)
    ..lineTo(topo.dx + u * 1.15, topo.dy)
    ..lineTo(topo.dx, topo.dy + u * 0.34)
    ..close();
  c.drawPath(placa, _tinta(cor));
  c.drawPath(placa, _contorno(cor, u));
  // borla amarela
  const amarelo = Color(0xFFFFC93D);
  final fio = Paint()
    ..color = amarelo
    ..strokeWidth = u * 0.05
    ..style = PaintingStyle.stroke;
  final ponta = topo + Offset(u * 0.85, u * 0.1);
  c.drawLine(topo, ponta, fio);
  c.drawLine(ponta, ponta + Offset(0, u * 0.45), fio);
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: ponta + Offset(0, u * 0.55),
        width: u * 0.16,
        height: u * 0.28,
      ),
      Radius.circular(u * 0.06),
    ),
    _tinta(amarelo),
  );
  c.drawCircle(topo, u * 0.08, _tinta(amarelo));
}

/// Um laço (na cabeça, no chapéu ou ao pescoço).
void _laco(Canvas c, Offset centro, double u, Color cor, double inclinar) {
  c.save();
  c.translate(centro.dx, centro.dy);
  c.rotate(inclinar);
  for (final lado in [-1.0, 1.0]) {
    final asa = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(lado * u * 0.35, -u * 0.45, lado * u * 0.6, -u * 0.25)
      ..quadraticBezierTo(lado * u * 0.7, 0, lado * u * 0.6, u * 0.25)
      ..quadraticBezierTo(lado * u * 0.35, u * 0.45, 0, 0)
      ..close();
    c.drawPath(asa, _tinta(cor));
    c.drawPath(asa, _contorno(cor, u));
    // dobra
    c.drawLine(
      Offset(lado * u * 0.15, 0),
      Offset(lado * u * 0.42, -u * 0.08),
      _contorno(cor, u)..strokeWidth = u * 0.03,
    );
  }
  c.drawCircle(Offset.zero, u * 0.14, _tinta(_claro(cor)));
  c.drawCircle(Offset.zero, u * 0.14, _contorno(cor, u));
  c.restore();
}

void _flor(Canvas c, Offset centro, double u, Color cor) {
  for (var i = 0; i < 5; i++) {
    final a = -pi / 2 + i * 2 * pi / 5;
    final p = centro + Offset(cos(a), sin(a)) * (u * 0.22);
    c.drawCircle(p, u * 0.2, _tinta(cor));
    c.drawCircle(p, u * 0.2, _contorno(cor, u)..strokeWidth = u * 0.04);
  }
  final meio = cor == const Color(0xFFFFC93D)
      ? const Color(0xFFFF8A3D)
      : const Color(0xFFFFC93D);
  c.drawCircle(centro, u * 0.15, _tinta(meio));
  c.drawCircle(centro, u * 0.15, _contorno(meio, u)..strokeWidth = u * 0.04);
}

// ---------- OLHOS ----------
// "o" é o meio entre os olhos.

void _oculosDeSol(Canvas c, Offset o, double u, Color cor) {
  final lente = Paint()..color = cor.withAlpha(235);
  final aro = _contorno(cor, u)..strokeWidth = u * 0.07;
  for (final lado in [-1.0, 1.0]) {
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: o + Offset(lado * u * 0.5, 0),
        width: u * 0.88,
        height: u * 0.78,
      ),
      Radius.circular(u * 0.3),
    );
    c.drawRRect(r, lente);
    c.drawRRect(r, aro);
    // brilho
    c.drawLine(
      o + Offset(lado * u * 0.5 - u * 0.22, -u * 0.12),
      o + Offset(lado * u * 0.5 - u * 0.05, -u * 0.2),
      Paint()
        ..color = const Color(0x99FFFFFF)
        ..strokeWidth = u * 0.07
        ..strokeCap = StrokeCap.round,
    );
  }
  c.drawArc(
    Rect.fromCenter(center: o, width: u * 0.24, height: u * 0.2),
    pi,
    pi,
    false,
    aro,
  );
  c.drawLine(
    o + Offset(-u * 0.9, -u * 0.08),
    o + Offset(-u * 1.2, -u * 0.12),
    aro,
  );
  c.drawLine(
    o + Offset(u * 0.9, -u * 0.08),
    o + Offset(u * 1.2, -u * 0.12),
    aro,
  );
}

void _mergulho(Canvas c, Offset o, double u, Color cor) {
  // elástico
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: o, width: u * 2.5, height: u * 0.2),
      Radius.circular(u * 0.1),
    ),
    _tinta(_escuro(cor)),
  );
  final mascara = RRect.fromRectAndRadius(
    Rect.fromCenter(center: o, width: u * 1.75, height: u * 0.82),
    Radius.circular(u * 0.38),
  );
  c.drawRRect(mascara, _tinta(cor));
  c.drawRRect(mascara, _contorno(cor, u));
  final vidro = RRect.fromRectAndRadius(
    Rect.fromCenter(center: o, width: u * 1.45, height: u * 0.56),
    Radius.circular(u * 0.26),
  );
  c.drawRRect(vidro, Paint()..color = const Color(0x8CBDEBFF));
  c.drawLine(
    o + Offset(-u * 0.5, -u * 0.12),
    o + Offset(-u * 0.25, -u * 0.18),
    Paint()
      ..color = const Color(0xCCFFFFFF)
      ..strokeWidth = u * 0.07
      ..strokeCap = StrokeCap.round,
  );
}

// ---------- PESCOÇO ----------
// "p" é onde começa a camisa.

void _cachecol(Canvas c, Offset p, double u, Color cor) {
  final volta = RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: p + Offset(0, -u * 0.04),
      width: u * 1.7,
      height: u * 0.4,
    ),
    Radius.circular(u * 0.2),
  );
  // ponta pendurada
  final ponta = RRect.fromRectAndRadius(
    Rect.fromLTWH(p.dx + u * 0.22, p.dy, u * 0.36, u * 0.82),
    Radius.circular(u * 0.1),
  );
  c.drawRRect(ponta, _tinta(cor));
  final riscas = _tinta(_claro(cor));
  for (var i = 0; i < 3; i++) {
    c.drawRect(
      Rect.fromLTWH(
        p.dx + u * 0.22,
        p.dy + u * (0.18 + i * 0.22),
        u * 0.36,
        u * 0.08,
      ),
      riscas,
    );
  }
  c.drawRRect(ponta, _contorno(cor, u));
  // franjas
  final franja = _contorno(cor, u)..strokeWidth = u * 0.04;
  for (var i = 0; i < 4; i++) {
    final x = p.dx + u * (0.26 + i * 0.09);
    c.drawLine(Offset(x, p.dy + u * 0.82), Offset(x, p.dy + u * 0.95), franja);
  }
  c.drawRRect(volta, _tinta(cor));
  for (var i = 0; i < 5; i++) {
    c.drawRect(
      Rect.fromLTWH(
        p.dx + u * (-0.7 + i * 0.32),
        p.dy - u * 0.22,
        u * 0.1,
        u * 0.36,
      ),
      riscas,
    );
  }
  c.drawRRect(volta, _contorno(cor, u));
}

void _medalha(Canvas c, Offset p, double u, Color cor) {
  const fita = Color(0xFF3D8BFF);
  final traco = Paint()
    ..color = fita
    ..strokeWidth = u * 0.18
    ..strokeCap = StrokeCap.round;
  final centro = p + Offset(0, u * 0.72);
  c.drawLine(
    p + Offset(-u * 0.42, -u * 0.1),
    centro + Offset(-u * 0.06, -u * 0.2),
    traco,
  );
  c.drawLine(
    p + Offset(u * 0.42, -u * 0.1),
    centro + Offset(u * 0.06, -u * 0.2),
    traco,
  );
  c.drawCircle(centro, u * 0.3, _tinta(cor));
  c.drawCircle(centro, u * 0.3, _contorno(cor, u));
  // estrela no meio
  final estrela = Path();
  for (var i = 0; i < 10; i++) {
    final a = -pi / 2 + i * pi / 5;
    final r = i.isEven ? u * 0.18 : u * 0.08;
    final q = centro + Offset(cos(a), sin(a)) * r;
    if (i == 0) {
      estrela.moveTo(q.dx, q.dy);
    } else {
      estrela.lineTo(q.dx, q.dy);
    }
  }
  estrela.close();
  c.drawPath(estrela, _tinta(_claro(cor)));
}

/// Uma roupa desenhada sozinha, centrada num quadrado
/// (para a loja e o guarda-roupa).
class DesenhoRoupa extends StatelessWidget {
  final Roupa roupa;
  final Color cor;
  final double tamanho;
  const DesenhoRoupa({
    super.key,
    required this.roupa,
    required this.cor,
    this.tamanho = 48,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: CustomPaint(painter: _IconeRoupa(roupa, cor)),
    );
  }
}

class _IconeRoupa extends CustomPainter {
  final Roupa roupa;
  final Color cor;
  _IconeRoupa(this.roupa, this.cor);

  @override
  void paint(Canvas canvas, Size s) {
    final meio = s.center(Offset.zero);
    // Cada tipo de roupa ocupa um espaço diferente à volta do
    // ponto de encaixe; estes números centram-na no quadrado.
    final (u, ponto) = switch (roupa.sitio) {
      Sitio.cabeca => switch (roupa.id) {
        'laco' || 'flor' => (s.width * 0.75, meio),
        'palha' => (s.width * 0.33, meio + Offset(0, s.height * 0.08)),
        'cartola' => (s.width * 0.45, meio + Offset(0, s.height * 0.18)),
        _ => (s.width * 0.42, meio + Offset(0, s.height * 0.1)),
      },
      Sitio.olhos => (s.width * 0.38, meio),
      Sitio.pescoco => switch (roupa.id) {
        'lacinho' => (s.width * 0.75, meio - Offset(0, s.height * 0.06)),
        'medalha' => (s.width * 0.75, meio - Offset(0, s.height * 0.36)),
        _ => (s.width * 0.5, meio - Offset(0, s.height * 0.2)),
      },
    };
    final e = Encaixe(ponto, ponto, u, ponto);
    pintarRoupa(canvas, roupa, cor, e, icone: true);
  }

  @override
  bool shouldRepaint(_IconeRoupa antigo) =>
      antigo.roupa != roupa || antigo.cor != cor;
}
