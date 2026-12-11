import 'dart:math';

import 'package:flutter/material.dart';

// ==========================================
// OS CENÁRIOS DA CASA DO BLOO E DA MIN
// ==========================================
// Cada divisão da casa tem um fundo desenhado com código
// (paredes, chão, janelas, móveis). Assim não é preciso
// nenhuma imagem e o estilo é só da Bloomin.
//
// Alguns cenários têm também uma parte da FRENTE, que fica
// por cima dos bichinhos para parecer que estão:
//   - sentados à mesa (cozinha) -> MesaPainter
//   - dentro da banheira (banho) -> BanheiraPainter
//
// As posições usam "frações" do ecrã: 0.5 * l = metade da
// largura, 0.7 * a = 70% da altura a contar de cima.
// (l = largura, a = altura)
//
// ONDE MUDAR AS COISAS:
//   - Cores de cada divisão -> as constantes no início de cada
//     painter (parede, chao, ...)
//   - Altura do chão        -> _alturaChao
//   - Mesa da cozinha       -> MesaPainter (e alturaMesa)
//   - Banheira              -> BanheiraPainter (e alturaBanheira)
//   - Sala, livros e piano  -> SalaPainter, LivrosPainter, PianoPainter

const double _alturaChao = 0.72; // o chão começa a 72% da altura

/// Onde fica o tampo da mesa (fração da altura).
const double alturaMesa = 0.62;

/// Onde fica a borda da banheira (fração da altura).
const double alturaBanheira = 0.64;

// ---------- PEÇAS QUE SE REPETEM ----------

void _paredeEChao(Canvas c, Size s, Color parede, Color chao) {
  c.drawRect(Offset.zero & s, Paint()..color = parede);
  final yChao = s.height * _alturaChao;
  c.drawRect(Rect.fromLTRB(0, yChao, s.width, s.height), Paint()..color = chao);
  // rodapé
  c.drawRect(
    Rect.fromLTRB(0, yChao - 6, s.width, yChao + 2),
    Paint()..color = Colors.white.withValues(alpha: 0.8),
  );
}

void _janela(Canvas c, Rect r, {required bool noite}) {
  final moldura = Paint()..color = Colors.white;
  c.drawRRect(
    RRect.fromRectAndRadius(r.inflate(6), const Radius.circular(14)),
    moldura,
  );
  final ceu = Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: noite
          ? const [Color(0xFF2B2A5C), Color(0xFF5B4B8A)]
          : const [Color(0xFF9FD8F7), Color(0xFFDDF3FF)],
    ).createShader(r);
  c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), ceu);
  if (noite) {
    // lua e estrelas
    c.drawCircle(
      Offset(r.right - r.width * 0.28, r.top + r.height * 0.3),
      r.width * 0.13,
      Paint()..color = const Color(0xFFFFF3B0),
    );
    final estrela = Paint()..color = Colors.white;
    for (final (x, y) in [(0.2, 0.25), (0.4, 0.55), (0.15, 0.7), (0.6, 0.2)]) {
      c.drawCircle(
        Offset(r.left + r.width * x, r.top + r.height * y),
        2,
        estrela,
      );
    }
  } else {
    // sol e nuvem
    c.drawCircle(
      Offset(r.right - r.width * 0.25, r.top + r.height * 0.3),
      r.width * 0.12,
      Paint()..color = const Color(0xFFFFE07A),
    );
    final nuvem = Paint()..color = Colors.white;
    final n = Offset(r.left + r.width * 0.32, r.top + r.height * 0.6);
    c.drawCircle(n, r.width * 0.1, nuvem);
    c.drawCircle(n + Offset(r.width * 0.1, -4), r.width * 0.12, nuvem);
    c.drawCircle(n + Offset(r.width * 0.21, 0), r.width * 0.09, nuvem);
  }
  // cruz da janela
  final barra = Paint()
    ..color = Colors.white
    ..strokeWidth = 5;
  c.drawLine(r.topCenter, r.bottomCenter, barra);
  c.drawLine(r.centerLeft, r.centerRight, barra);
}

// ==========================================
// 🍽️ COZINHA
// ==========================================
class CozinhaPainter extends CustomPainter {
  static const parede = Color(0xFFFFF0C9); // amarelo clarinho
  static const azulejo = Color(0xFFFFE1A1);
  static const chao = Color(0xFFE3B58A); // madeira

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    _paredeEChao(c, s, parede, chao);
    // faixa de azulejos aos quadrados
    final lado = l / 12;
    for (var i = 0; i < 12; i++) {
      for (var j = 0; j < 2; j++) {
        if ((i + j).isEven) {
          c.drawRect(
            Rect.fromLTWH(i * lado, a * 0.44 + j * lado, lado, lado),
            Paint()..color = azulejo,
          );
        }
      }
    }
    // tábuas do chão
    final linha = Paint()
      ..color = const Color(0x33000000)
      ..strokeWidth = 2;
    for (var y = a * _alturaChao + 22; y < a; y += 26) {
      c.drawLine(Offset(0, y), Offset(l, y), linha);
    }
    _janela(
      c,
      Rect.fromLTWH(l * 0.08, a * 0.08, l * 0.3, a * 0.22),
      noite: false,
    );
    // prateleira com frascos
    final madeira = Paint()..color = const Color(0xFFC98E5C);
    c.drawRect(Rect.fromLTWH(l * 0.55, a * 0.24, l * 0.38, 8), madeira);
    final cores = [
      const Color(0xFFFF9AA2),
      const Color(0xFFB5EAD7),
      const Color(0xFFC7CEEA),
      const Color(0xFFFFDAC1),
    ];
    for (var i = 0; i < 4; i++) {
      final x = l * 0.58 + i * l * 0.085;
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, a * 0.24 - 34, l * 0.06, 34),
          const Radius.circular(6),
        ),
        Paint()..color = cores[i],
      );
      c.drawRect(
        Rect.fromLTWH(x - 2, a * 0.24 - 40, l * 0.06 + 4, 8),
        Paint()..color = const Color(0xFFB07A4F),
      );
    }
    // relógio
    final centro = Offset(l * 0.74, a * 0.1);
    c.drawCircle(centro, l * 0.055, Paint()..color = Colors.white);
    c.drawCircle(
      centro,
      l * 0.055,
      Paint()
        ..color = const Color(0xFFFF9AA2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    final ponteiro = Paint()
      ..color = const Color(0xFF594D65)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    c.drawLine(centro, centro + Offset(0, -l * 0.035), ponteiro);
    c.drawLine(centro, centro + Offset(l * 0.025, 0), ponteiro);
  }

  @override
  bool shouldRepaint(CozinhaPainter antigo) => false;
}

/// A mesa da cozinha, desenhada POR CIMA dos bichinhos
/// (assim parecem sentadinhos à mesa).
class MesaPainter extends CustomPainter {
  static const toalha = Color(0xFFFFB3C7); // cor-de-rosa
  static const bolinhas = Colors.white;

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    final topo = a * alturaMesa;
    // pernas
    final perna = Paint()..color = const Color(0xFFB07A4F);
    c.drawRect(Rect.fromLTWH(l * 0.2, topo, 12, a - topo), perna);
    c.drawRect(Rect.fromLTWH(l * 0.8 - 12, topo, 12, a - topo), perna);
    // toalha com bainha em "ondas"
    final fundoToalha = a * 0.76;
    final caminho = Path()
      ..moveTo(l * 0.12, topo)
      ..lineTo(l * 0.88, topo)
      ..lineTo(l * 0.88, fundoToalha);
    const ondas = 7;
    for (var i = ondas; i > 0; i--) {
      final x1 = l * 0.12 + (l * 0.76) * (i - 0.5) / ondas;
      final x2 = l * 0.12 + (l * 0.76) * (i - 1) / ondas;
      caminho.quadraticBezierTo(x1, fundoToalha + 18, x2, fundoToalha);
    }
    caminho.close();
    c.drawPath(caminho, Paint()..color = toalha);
    final ponto = Paint()..color = bolinhas;
    var fila = 0;
    for (var y = topo + 16; y < fundoToalha - 4; y += 22) {
      final desvio = fila.isOdd ? 13.0 : 0.0; // bolinhas desencontradas
      for (var x = l * 0.16; x < l * 0.86; x += 26) {
        c.drawCircle(Offset(x + desvio, y), 3, ponto);
      }
      fila++;
    }
    // tampo (uma faixa mais escura em cima)
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l * 0.11, topo - 8, l * 0.78, 14),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFFFF9AB5),
    );
    // dois pratos, um à frente de cada bichinho
    for (final x in [0.3, 0.7]) {
      final centro = Offset(l * x, topo - 2);
      c.drawOval(
        Rect.fromCenter(center: centro, width: l * 0.2, height: 14),
        Paint()..color = Colors.white,
      );
      c.drawOval(
        Rect.fromCenter(center: centro, width: l * 0.13, height: 8),
        Paint()..color = const Color(0xFFEDEDF5),
      );
    }
  }

  @override
  bool shouldRepaint(MesaPainter antigo) => false;
}

// ==========================================
// 🛁 CASA DE BANHO
// ==========================================
class BanhoPainter extends CustomPainter {
  static const parede = Color(0xFFD8F0FA); // azul clarinho
  static const juntas = Color(0xFFBFE3F2);
  static const chao = Color(0xFFF4F7FB);

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    _paredeEChao(c, s, parede, chao);
    // azulejos
    final junta = Paint()
      ..color = juntas
      ..strokeWidth = 2;
    for (var x = 0.0; x < l; x += 34) {
      c.drawLine(Offset(x, 0), Offset(x, a * _alturaChao), junta);
    }
    for (var y = 0.0; y < a * _alturaChao; y += 34) {
      c.drawLine(Offset(0, y), Offset(l, y), junta);
    }
    // espelho redondo
    final espelho = Rect.fromCenter(
      center: Offset(l * 0.5, a * 0.17),
      width: l * 0.3,
      height: a * 0.2,
    );
    c.drawOval(espelho.inflate(7), Paint()..color = const Color(0xFFFFC7D6));
    c.drawOval(espelho, Paint()..color = const Color(0xFFEAF8FF));
    c.drawLine(
      espelho.center + Offset(-espelho.width * 0.2, -espelho.height * 0.1),
      espelho.center + Offset(-espelho.width * 0.05, -espelho.height * 0.3),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    // toalha pendurada
    c.drawRect(
      Rect.fromLTWH(l * 0.06, a * 0.12, l * 0.18, 6),
      Paint()..color = const Color(0xFFB0B7C3),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l * 0.08, a * 0.12, l * 0.14, a * 0.18),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFC49BE8),
    );
    // (o chuveiro não está desenhado aqui: é o que se arrasta)
  }

  @override
  bool shouldRepaint(BanhoPainter antigo) => false;
}

/// A banheira, desenhada POR CIMA dos bichinhos.
class BanheiraPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    final topo = a * alturaBanheira;
    final corpo = RRect.fromRectAndCorners(
      Rect.fromLTWH(l * 0.12, topo, l * 0.76, a * 0.2),
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: const Radius.circular(60),
      bottomRight: const Radius.circular(60),
    );
    // pezinhos
    final pe = Paint()..color = const Color(0xFFFFC94D);
    c.drawCircle(Offset(l * 0.24, topo + a * 0.21), 11, pe);
    c.drawCircle(Offset(l * 0.76, topo + a * 0.21), 11, pe);
    c.drawRRect(corpo, Paint()..color = Colors.white);
    c.drawRRect(
      corpo,
      Paint()
        ..color = const Color(0xFF9FD3F5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    // borda e água
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l * 0.1, topo - 8, l * 0.8, 16),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFEAF6FD),
    );
    // patinho de borracha
    final pato = Offset(l * 0.84, topo - 14);
    c.drawCircle(pato, 12, Paint()..color = const Color(0xFFFFD54F));
    c.drawCircle(
      pato + const Offset(-8, -10),
      8,
      Paint()..color = const Color(0xFFFFD54F),
    );
    c.drawCircle(
      pato + const Offset(-10, -12),
      2,
      Paint()..color = const Color(0xFF3B2A2A),
    );
    c.drawOval(
      Rect.fromCenter(
        center: pato + const Offset(-17, -9),
        width: 8,
        height: 5,
      ),
      Paint()..color = const Color(0xFFFF9A4D),
    );
  }

  @override
  bool shouldRepaint(BanheiraPainter antigo) => false;
}

// ==========================================
// 🛏️ QUARTO
// ==========================================
class QuartoPainter extends CustomPainter {
  final bool noite; // true = luz apagada
  QuartoPainter({required this.noite});

  static const parede = Color(0xFFE6D6F7); // lilás clarinho
  static const chao = Color(0xFFCDB4E8);

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    _paredeEChao(c, s, parede, chao);
    // papel de parede com estrelinhas
    final estrela = Paint()..color = Colors.white.withValues(alpha: 0.6);
    final sorte = Random(3);
    for (var i = 0; i < 26; i++) {
      c.drawCircle(
        Offset(sorte.nextDouble() * l, sorte.nextDouble() * a * 0.65),
        2 + sorte.nextDouble() * 2,
        estrela,
      );
    }
    _janela(
      c,
      Rect.fromLTWH(l * 0.62, a * 0.07, l * 0.3, a * 0.22),
      noite: noite,
    );
    // cama ao fundo (cabeceira, colchão e almofadas)
    final cabeceira = RRect.fromRectAndCorners(
      Rect.fromLTWH(l * 0.06, a * 0.36, l * 0.5, a * 0.3),
      topLeft: const Radius.circular(40),
      topRight: const Radius.circular(40),
    );
    c.drawRRect(cabeceira, Paint()..color = const Color(0xFFC98E5C));
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l * 0.04, a * 0.56, l * 0.54, a * 0.14),
        const Radius.circular(14),
      ),
      Paint()..color = const Color(0xFF8FD3FF),
    );
    for (final x in [0.12, 0.33]) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(l * x, a * 0.5, l * 0.17, a * 0.08),
          const Radius.circular(14),
        ),
        Paint()..color = Colors.white,
      );
    }
    // mesinha de cabeceira com candeeiro
    c.drawRect(
      Rect.fromLTWH(l * 0.68, a * 0.52, l * 0.2, a * 0.18),
      Paint()..color = const Color(0xFFB07A4F),
    );
    c.drawRect(
      Rect.fromLTWH(l * 0.77, a * 0.42, 6, a * 0.1),
      Paint()..color = const Color(0xFF8C6A55),
    );
    final abajur = Path()
      ..moveTo(l * 0.72, a * 0.43)
      ..lineTo(l * 0.86, a * 0.43)
      ..lineTo(l * 0.82, a * 0.35)
      ..lineTo(l * 0.76, a * 0.35)
      ..close();
    c.drawPath(
      abajur,
      Paint()
        ..color = noite ? const Color(0xFF8C7AA8) : const Color(0xFFFFE07A),
    );
    // tapete redondo
    c.drawOval(
      Rect.fromCenter(
        center: Offset(l * 0.5, a * 0.9),
        width: l * 0.9,
        height: a * 0.14,
      ),
      Paint()..color = const Color(0xFFFFC7D6),
    );
    // luz apagada: tudo mais escuro
    if (noite) {
      c.drawRect(
        Offset.zero & s,
        Paint()..color = const Color(0xFF1B1640).withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(QuartoPainter antigo) => antigo.noite != noite;
}

// ==========================================
// 👕 ROUPEIRO
// ==========================================
class RoupeiroPainter extends CustomPainter {
  static const parede = Color(0xFFFFE3EC); // rosa clarinho
  static const riscas = Color(0xFFFFD1DF);
  static const chao = Color(0xFFE9C9A8);

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    _paredeEChao(c, s, parede, chao);
    // riscas na parede
    for (var x = 0.0; x < l; x += 40) {
      c.drawRect(
        Rect.fromLTWH(x, 0, 20, a * _alturaChao - 6),
        Paint()..color = riscas,
      );
    }
    // dois armários abertos, um de cada lado
    for (final x in [0.02, 0.74]) {
      final armario = Rect.fromLTWH(l * x, a * 0.12, l * 0.24, a * 0.6);
      c.drawRRect(
        RRect.fromRectAndRadius(armario, const Radius.circular(10)),
        Paint()..color = const Color(0xFFC98E5C),
      );
      c.drawRect(armario.deflate(8), Paint()..color = const Color(0xFF8C6A55));
      // varão e cabides com roupinhas
      c.drawLine(
        Offset(armario.left + 10, armario.top + 24),
        Offset(armario.right - 10, armario.top + 24),
        Paint()
          ..color = const Color(0xFFD9D9D9)
          ..strokeWidth = 4,
      );
      final cores = [
        const Color(0xFF8FD3FF),
        const Color(0xFFFFB3C7),
        const Color(0xFFFFE07A),
      ];
      for (var i = 0; i < 3; i++) {
        final cx = armario.left + armario.width * (0.25 + i * 0.25);
        final roupa = Path()
          ..moveTo(cx - 12, armario.top + 30)
          ..lineTo(cx + 12, armario.top + 30)
          ..lineTo(cx + 16, armario.top + 80)
          ..lineTo(cx - 16, armario.top + 80)
          ..close();
        c.drawPath(roupa, Paint()..color = cores[i]);
      }
      // gavetas
      for (var g = 0; g < 2; g++) {
        final gaveta = Rect.fromLTWH(
          armario.left + 10,
          armario.bottom - 70 + g * 32,
          armario.width - 20,
          26,
        );
        c.drawRect(gaveta, Paint()..color = const Color(0xFFD9A273));
        c.drawCircle(gaveta.center, 4, Paint()..color = Colors.white);
      }
    }
    // espelho de corpo inteiro atrás do bichinho
    final espelho = Rect.fromCenter(
      center: Offset(l * 0.5, a * 0.4),
      width: l * 0.36,
      height: a * 0.58,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(espelho.inflate(8), const Radius.circular(90)),
      Paint()..color = const Color(0xFFFFC94D),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(espelho, const Radius.circular(84)),
      Paint()..color = const Color(0xFFF1FAFF),
    );
    // pódio redondo
    c.drawOval(
      Rect.fromCenter(
        center: Offset(l * 0.5, a * 0.86),
        width: l * 0.6,
        height: a * 0.1,
      ),
      Paint()..color = const Color(0xFFC49BE8),
    );
  }

  @override
  bool shouldRepaint(RoupeiroPainter antigo) => false;
}

// ==========================================
// 🛒 LOJA
// ==========================================
class LojaPainter extends CustomPainter {
  static const parede = Color(0xFFFFF5E7); // creme

  @override
  void paint(Canvas c, Size s) {
    final l = s.width;
    c.drawRect(Offset.zero & s, Paint()..color = parede);
    // toldo às riscas com bainha em ondas
    const riscas = [Color(0xFFFF9AB5), Colors.white];
    final larg = l / 8;
    for (var i = 0; i < 8; i++) {
      c.drawRect(
        Rect.fromLTWH(i * larg, 0, larg, 40),
        Paint()..color = riscas[i % 2],
      );
      c.drawArc(
        Rect.fromLTWH(i * larg, 26, larg, 28),
        0,
        pi,
        true,
        Paint()..color = riscas[i % 2],
      );
    }
  }

  @override
  bool shouldRepaint(LojaPainter antigo) => false;
}

// ==========================================
// 🛋️ SALA
// ==========================================
// A sala onde eles ficam. A pilha de livros (LivrosPainter) e o
// piano (PianoPainter) são desenhados à parte, porque se pode
// tocar neles (ver cuidar_page.dart, procura "Divisao.sala").
class SalaPainter extends CustomPainter {
  static const parede = Color(0xFFFFE3C4); // pêssego clarinho
  static const chao = Color(0xFFD9A877); // madeira

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    _paredeEChao(c, s, parede, chao);
    // riscas do papel de parede
    final risca = Paint()..color = Colors.white.withValues(alpha: 0.35);
    for (var x = 0.0; x < l; x += 34) {
      c.drawRect(Rect.fromLTWH(x, 0, 12, a * _alturaChao - 6), risca);
    }
    // tábuas do chão
    final tabua = Paint()
      ..color = const Color(0xFFC4925F)
      ..strokeWidth = 2;
    for (var y = a * _alturaChao + 18; y < a; y += 22) {
      c.drawLine(Offset(0, y), Offset(l, y), tabua);
    }
    _janela(
      c,
      Rect.fromLTWH(l * 0.38, a * 0.07, l * 0.24, a * 0.18),
      noite: false,
    );
    // sofá ao fundo (costas, assento e braços)
    final sofa = Paint()..color = const Color(0xFF9B8CE0);
    final sofaEscuro = Paint()..color = const Color(0xFF7F6FCC);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l * 0.16, a * 0.5, l * 0.68, a * 0.16),
        const Radius.circular(22),
      ),
      sofa,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l * 0.14, a * 0.62, l * 0.72, a * 0.11),
        const Radius.circular(16),
      ),
      sofaEscuro,
    );
    for (final x in [0.1, 0.8]) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(l * x, a * 0.57, l * 0.1, a * 0.16),
          const Radius.circular(16),
        ),
        sofa,
      );
    }
    // tapete
    c.drawOval(
      Rect.fromCenter(
        center: Offset(l * 0.5, a * 0.9),
        width: l * 0.92,
        height: a * 0.14,
      ),
      Paint()..color = const Color(0xFFB8E4C9),
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(l * 0.5, a * 0.9),
        width: l * 0.7,
        height: a * 0.09,
      ),
      Paint()..color = const Color(0xFFD9F2E2),
    );
  }

  @override
  bool shouldRepaint(SalaPainter antigo) => false;
}

/// 📚 Pilha de livros (toca -> jogos educativos).
class LivrosPainter extends CustomPainter {
  // 🎨 Cores dos livros, de baixo para cima.
  static const cores = [
    Color(0xFFE57373),
    Color(0xFF64B5F6),
    Color(0xFFFFD54F),
    Color(0xFF81C784),
    Color(0xFFBA68C8),
    Color(0xFFFF8A65),
  ];

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    final alto = a / (cores.length + 0.4);
    for (var i = 0; i < cores.length; i++) {
      // cada livro um bocadinho torto e de largura diferente
      final largura = l * (0.92 - (i % 3) * 0.1);
      final desvio = (i.isEven ? 1 : -1) * l * 0.04;
      final r = Rect.fromCenter(
        center: Offset(l / 2 + desvio, a - alto * (i + 0.5)),
        width: largura,
        height: alto * 0.92,
      );
      c.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(5)),
        Paint()..color = cores[i],
      );
      // páginas (lado branco) e risca da lombada
      c.drawRect(
        Rect.fromLTWH(r.right - 7, r.top + 3, 4, r.height - 6),
        Paint()..color = Colors.white,
      );
      c.drawRect(
        Rect.fromLTWH(r.left + 8, r.center.dy - 2, r.width * 0.4, 4),
        Paint()..color = Colors.white.withValues(alpha: 0.6),
      );
    }
  }

  @override
  bool shouldRepaint(LivrosPainter antigo) => false;
}

/// 🎹 Piano de parede (toca -> jogos de música).
class PianoPainter extends CustomPainter {
  static const madeira = Color(0xFF6D4C41);
  static const madeiraClara = Color(0xFF8D6E63);

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    // corpo
    c.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, 0, l, a * 0.92),
        topLeft: const Radius.circular(14),
        topRight: const Radius.circular(14),
      ),
      Paint()..color = madeira,
    );
    c.drawRect(
      Rect.fromLTWH(l * 0.08, a * 0.1, l * 0.84, a * 0.32),
      Paint()..color = madeiraClara,
    );
    // pernas
    for (final x in [0.06, 0.86]) {
      c.drawRect(
        Rect.fromLTWH(l * x, a * 0.9, l * 0.08, a * 0.1),
        Paint()..color = madeira,
      );
    }
    // teclas brancas e pretas
    final teclado = Rect.fromLTWH(l * 0.04, a * 0.5, l * 0.92, a * 0.2);
    c.drawRect(teclado, Paint()..color = Colors.white);
    const nTeclas = 9;
    final largura = teclado.width / nTeclas;
    final linha = Paint()
      ..color = const Color(0xFF9E9E9E)
      ..strokeWidth = 1.5;
    for (var i = 1; i < nTeclas; i++) {
      final x = teclado.left + largura * i;
      c.drawLine(Offset(x, teclado.top), Offset(x, teclado.bottom), linha);
    }
    for (final i in [1, 2, 4, 5, 6, 8]) {
      final x = teclado.left + largura * i;
      c.drawRect(
        Rect.fromLTWH(
          x - largura * 0.3,
          teclado.top,
          largura * 0.6,
          teclado.height * 0.6,
        ),
        Paint()..color = const Color(0xFF263238),
      );
    }
    // notas musicais por cima
    final tp = TextPainter(
      text: TextSpan(
        text: '♪',
        style: TextStyle(fontSize: a * 0.22, color: const Color(0xFFFFE07A)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(l * 0.62, a * 0.1));
  }

  @override
  bool shouldRepaint(PianoPainter antigo) => false;
}
