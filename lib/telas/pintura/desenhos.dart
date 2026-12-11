import 'dart:math' as math;

import 'package:flutter/material.dart';

// ==========================================
// DESENHOS PARA PINTAR
// ==========================================
// Cada desenho é feito só com linhas (um "Path"),
// numa folha imaginária de 100 x 100. Depois é
// aumentado para o tamanho do ecrã.
//
// A FOLHA IMAGINÁRIA DE 100 x 100:
//   - x vai de 0 (esquerda) a 100 (direita)
//   - y vai de 0 (em CIMA) a 100 (em BAIXO)  <- atenção: ao contrário
//     da matemática da escola, aqui o y cresce para baixo!
//   - O centro da folha é (50, 50).
//
// COMO CRIAR UM DESENHO NOVO (passo a passo):
//   1. Lá em baixo, copia uma função de desenho, por exemplo _sol(),
//      e muda-lhe o nome (ex.: _lua()).
//   2. Junta formas com os "ajudantes":
//        _circulo(x, y, raio)
//        _retangulo(x, y, largura, altura, [cantos redondos])
//        _triangulo(ponto1, ponto2, ponto3)
//        _linha(x1, y1, x2, y2)
//   3. Acrescenta uma linha na lista "desenhos" aqui em baixo:
//        Desenho('Lua', _lua()),
//   O cartão aparece sozinho no ecrã "Mundo das cores".

// "Molde" de um desenho: um nome e as linhas do contorno.
class Desenho {
  final String nome; // nome que aparece no cartão
  final Path contorno; // as linhas do desenho

  Desenho(this.nome, this.contorno);
}

// A LISTA DE DESENHOS que aparecem para pintar, por esta ordem.
// Para mudar o nome que aparece no cartão, muda o texto entre plicas.
// Para mudar a ordem, muda a ordem das linhas.
// Para esconder um desenho, apaga a linha (ou põe // no início).
final List<Desenho> desenhos = [
  Desenho('Sol', _sol()),
  Desenho('Flor', _flor()),
  Desenho('Casinha', _casa()),
  Desenho('Peixinho', _peixe()),
  Desenho('Gatinho', _gato()),
  Desenho('Árvore', _arvore()),
  Desenho('Borboleta', _borboleta()),
  Desenho('Carro', _carro()),
  Desenho('Arco-íris', _arcoIris()),
];

/// Desenha as linhas do desenho no centro da área dada.
/// - margem: espaço livre à volta (0.07 = 7% de cada lado)
/// - grossura: grossura das linhas do contorno
void desenharContorno(
  Canvas canvas,
  Size size,
  Path contorno, {
  double margem = 0.07,
  double grossura = 1.4,
}) {
  // Calcula o tamanho do quadrado onde o desenho cabe e
  // quanto é preciso aumentar a folha de 100 x 100.
  final lado = math.min(size.width, size.height) * (1 - 2 * margem);
  final escala = lado / 100;

  canvas.save();
  // Move o desenho para o centro e aumenta-o.
  canvas.translate((size.width - lado) / 2, (size.height - lado) / 2);
  canvas.scale(escala);
  canvas.drawPath(
    contorno,
    Paint()
      // COR DAS LINHAS DO CONTORNO (um roxo muito escuro).
      // Muda o código para outra cor, ex.: 0xFF000000 = preto.
      ..color = const Color(0xFF3B3146)
      ..style = PaintingStyle
          .stroke // só a linha, sem pintar por dentro
      ..strokeWidth = grossura
      ..strokeCap = StrokeCap
          .round // pontas das linhas redondas
      ..strokeJoin = StrokeJoin.round, // cantos das linhas redondos
  );
  canvas.restore();
}

// ------------------------------------------
// Ajudantes para formas simples
// ------------------------------------------
// Pequenas funções que criam formas básicas. Os desenhos
// são feitos juntando estas formas.

// Um círculo com centro em (x, y) e raio r.
Path _circulo(double x, double y, double r) =>
    Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));

// Um retângulo com o canto de cima à esquerda em (x, y),
// largura l e altura a. O r (opcional) arredonda os cantos.
Path _retangulo(double x, double y, double l, double a, [double r = 0]) =>
    Path()..addRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, l, a), Radius.circular(r)),
    );

// Um triângulo com os 3 cantos dados. Cada canto escreve-se
// assim: const Offset(x, y).
Path _triangulo(Offset a, Offset b, Offset c) => Path()
  ..moveTo(a.dx, a.dy)
  ..lineTo(b.dx, b.dy)
  ..lineTo(c.dx, c.dy)
  ..close();

// Funde várias formas numa só (as linhas de dentro, onde
// as formas se tocam, desaparecem). Ex.: a copa da árvore.
Path _juntar(List<Path> formas) =>
    formas.reduce((a, b) => Path.combine(PathOperation.union, a, b));

// Tira um "buraco" a uma forma (como cortar com uma tesoura).
// Ex.: o tronco da árvore sem a parte que fica atrás da copa.
Path _tirar(Path forma, Path buraco) =>
    Path.combine(PathOperation.difference, forma, buraco);

// Uma linha reta do ponto (x1, y1) ao ponto (x2, y2).
Path _linha(double x1, double y1, double x2, double y2) => Path()
  ..moveTo(x1, y1)
  ..lineTo(x2, y2);

// Põe várias partes juntas num só desenho, mas SEM as fundir
// (cada parte continua com as suas linhas todas).
Path _todos(List<Path> partes) {
  final resultado = Path();
  for (final p in partes) {
    resultado.addPath(p, Offset.zero);
  }
  return resultado;
}

// ------------------------------------------
// Os desenhos
// ------------------------------------------
// Cada função devolve as linhas de um desenho.
// Para mexer num desenho, muda os números (posições e tamanhos)
// e vê o resultado no ecrã com "hot reload" (tecla r no terminal).
//
// Algumas palavras que aparecem aqui:
//   - math.pi = meia volta (180 graus); math.pi / 4 = 45 graus.
//   - math.cos / math.sin = ajudam a pôr coisas à volta de um
//     círculo (raios do sol, pétalas da flor).
//   - quadraticBezierTo = uma linha CURVA. O 1.º ponto "puxa"
//     a curva, o 2.º é onde a linha acaba.
//   - addArc / arcTo = um pedaço de círculo (um arco).

// SOL: um círculo com 8 raios à volta e uma cara sorridente.
Path _sol() {
  // Círculo do meio: centro (50, 50), raio 20.
  final partes = <Path>[_circulo(50, 50, 20)];
  // 8 raios (muda o 8 para ter mais ou menos raios; se mudares,
  // muda também o 4 em "math.pi / 4" para metade desse número).
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    partes.add(
      _linha(
        50 + math.cos(a) * 26,
        50 + math.sin(a) * 26,
        50 + math.cos(a) * 40,
        50 + math.sin(a) * 40,
      ),
    );
  }
  // Olhos e sorriso.
  partes.add(_circulo(43, 45, 2.2));
  partes.add(_circulo(57, 45, 2.2));
  partes.add(
    Path()..addArc(
      Rect.fromCircle(center: const Offset(50, 51), radius: 9),
      0.4,
      math.pi - 0.8,
    ),
  );
  return _todos(partes);
}

// FLOR: 6 pétalas redondas, miolo, caule, 2 folhas e o chão.
Path _flor() {
  final petalas = <Path>[];
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    petalas.add(_circulo(50 + math.cos(a) * 14, 36 + math.sin(a) * 14, 10));
  }
  final miolo = _circulo(50, 36, 8);
  final folhaDireita = Path()
    ..moveTo(50, 78)
    ..quadraticBezierTo(62, 62, 75, 68)
    ..quadraticBezierTo(64, 82, 50, 78);
  final folhaEsquerda = Path()
    ..moveTo(50, 72)
    ..quadraticBezierTo(38, 56, 25, 62)
    ..quadraticBezierTo(36, 76, 50, 72);
  return _todos([
    _tirar(_juntar(petalas), miolo),
    miolo,
    _linha(50, 60, 50, 92),
    folhaDireita,
    folhaEsquerda,
    _linha(22, 92, 78, 92),
  ]);
}

// CASINHA: telhado, chaminé, paredes, porta e 2 janelas.
Path _casa() {
  final telhado = _triangulo(
    const Offset(16, 48),
    const Offset(50, 16),
    const Offset(84, 48),
  );
  final chamine = _tirar(_retangulo(62, 20, 9, 20), telhado);
  return _todos([
    telhado,
    chamine,
    _retangulo(24, 48, 52, 38),
    _retangulo(43, 64, 14, 22, 2),
    _circulo(54, 76, 1),
    _retangulo(29, 55, 11, 11),
    _linha(34.5, 55, 34.5, 66),
    _linha(29, 60.5, 40, 60.5),
    _retangulo(60, 55, 11, 11),
    _linha(65.5, 55, 65.5, 66),
    _linha(60, 60.5, 71, 60.5),
  ]);
}

// PEIXINHO: corpo oval, cauda, barbatana, olho e 3 bolhas.
Path _peixe() {
  final corpo = Path()..addOval(const Rect.fromLTWH(18, 34, 52, 32));
  final cauda = _tirar(
    _triangulo(
      const Offset(64, 50),
      const Offset(86, 34),
      const Offset(86, 66),
    ),
    corpo,
  );
  final barbatana = Path()
    ..moveTo(38, 35)
    ..quadraticBezierTo(46, 22, 58, 36);
  final risca = Path()
    ..moveTo(48, 35)
    ..quadraticBezierTo(41, 50, 48, 65);
  final boca = Path()
    ..moveTo(19, 52)
    ..quadraticBezierTo(23, 54, 26, 52);
  return _todos([
    corpo,
    cauda,
    barbatana,
    risca,
    boca,
    _circulo(30, 45, 3.5),
    _circulo(14, 30, 3),
    _circulo(10, 20, 2.2),
    _circulo(15, 11, 2.6),
  ]);
}

// GATINHO: cabeça com 2 orelhas, olhos, nariz, boca e bigodes.
Path _gato() {
  final cabeca = _juntar([
    _circulo(50, 56, 24),
    _triangulo(
      const Offset(30, 44),
      const Offset(28, 18),
      const Offset(47, 33),
    ),
    _triangulo(
      const Offset(70, 44),
      const Offset(72, 18),
      const Offset(53, 33),
    ),
  ]);
  final boca = Path()
    ..moveTo(50, 64)
    ..quadraticBezierTo(46, 70, 42, 67)
    ..moveTo(50, 64)
    ..quadraticBezierTo(54, 70, 58, 67);
  return _todos([
    cabeca,
    _circulo(41, 52, 3.5),
    _circulo(59, 52, 3.5),
    _triangulo(
      const Offset(47, 60),
      const Offset(53, 60),
      const Offset(50, 64),
    ),
    boca,
    _linha(38, 61, 16, 57),
    _linha(38, 65, 16, 67),
    _linha(62, 61, 84, 57),
    _linha(62, 65, 84, 67),
  ]);
}

// ÁRVORE: copa feita de 4 círculos, tronco, 5 frutos e o chão.
Path _arvore() {
  final copa = _juntar([
    _circulo(50, 32, 20),
    _circulo(32, 45, 15),
    _circulo(68, 45, 15),
    _circulo(50, 52, 16),
  ]);
  return _todos([
    copa,
    _tirar(_retangulo(43, 58, 14, 32), copa),
    _circulo(40, 34, 3.5),
    _circulo(60, 28, 3.5),
    _circulo(53, 48, 3.5),
    _circulo(32, 50, 3.5),
    _circulo(68, 50, 3.5),
    _linha(18, 90, 82, 90),
  ]);
}

// BORBOLETA: 4 asas, corpo, antenas e pintinhas nas asas.
Path _borboleta() {
  final corpo = Path()..addOval(const Rect.fromLTWH(45, 28, 10, 46));
  final asas = _tirar(
    _juntar([
      _circulo(32, 40, 16),
      _circulo(68, 40, 16),
      _circulo(36, 65, 11),
      _circulo(64, 65, 11),
    ]),
    corpo,
  );
  final antenas = Path()
    ..moveTo(48, 30)
    ..quadraticBezierTo(44, 18, 37, 14)
    ..moveTo(52, 30)
    ..quadraticBezierTo(56, 18, 63, 14);
  return _todos([
    asas,
    corpo,
    antenas,
    _circulo(36, 13, 2),
    _circulo(64, 13, 2),
    _circulo(30, 40, 5),
    _circulo(70, 40, 5),
    _circulo(36, 66, 3.5),
    _circulo(64, 66, 3.5),
  ]);
}

// CARRO: corpo, 2 rodas, 2 janelas e um farol.
Path _carro() {
  final rodas = _juntar([_circulo(30, 72, 10.5), _circulo(70, 72, 10.5)]);
  final corpo = _tirar(
    _juntar([_retangulo(10, 50, 80, 22, 6), _retangulo(26, 32, 46, 22, 8)]),
    rodas,
  );
  return _todos([
    corpo,
    _circulo(30, 72, 9),
    _circulo(70, 72, 9),
    _circulo(30, 72, 3),
    _circulo(70, 72, 3),
    _retangulo(31, 36, 17, 12, 3),
    _retangulo(52, 36, 15, 12, 3),
    _circulo(85, 56, 2.5),
  ]);
}

// ARCO-ÍRIS: 4 faixas em meio círculo e uma nuvem em cada ponta.
Path _arcoIris() {
  const centro = Offset(50, 72);

  Path meioCirculo(double r) => Path()
    ..moveTo(centro.dx - r, centro.dy)
    ..arcTo(Rect.fromCircle(center: centro, radius: r), math.pi, math.pi, false)
    ..close();

  Path nuvem(double x) => _juntar([
    _circulo(x - 10, 78, 8),
    _circulo(x, 71, 11),
    _circulo(x + 10, 78, 8),
    _retangulo(x - 10, 76, 20, 10),
  ]);

  final nuvens = _juntar([nuvem(22), nuvem(78)]);
  final partes = <Path>[];
  // Tamanhos dos meios círculos, do maior para o mais pequeno.
  // Cada faixa fica entre dois destes números (5 números = 4 faixas).
  const raios = [40.0, 33.0, 26.0, 19.0, 12.0];
  for (var i = 0; i < raios.length - 1; i++) {
    final faixa = _tirar(meioCirculo(raios[i]), meioCirculo(raios[i + 1]));
    partes.add(_tirar(faixa, nuvens));
  }
  partes.add(nuvens);
  return _todos(partes);
}
