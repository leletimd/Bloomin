import 'dart:math';

import 'package:flutter/material.dart';

import 'precos.dart';
import 'roupas_desenho.dart';

// ==========================================
// O BLOO E A MIN (AS IMAGENS E AS REAÇÕES)
// ==========================================
// Cada bichinho tem 16 reações, em imagens PNG na pasta
// assets/images/bichinhos/. O nome de cada imagem é
//     <quem>_<reação>.png
// por exemplo: bloo_feliz.png, min_chorar.png.
//
// As imagens foram recortadas da folha de reações da Letícia
// (fundo transparente, todas do mesmo tamanho e com os pés no
// mesmo sítio, para o bichinho não "saltar" ao mudar de cara).
//
// ONDE MUDAR AS COISAS:
//   - Que reação aparece em cada situação -> reacaoDoMomento()
//   - Trocar uma imagem   -> substitui o PNG com o MESMO nome
//   - Onde ficam as roupas e os óculos do Bloo -> roupas_desenho.dart
//   - Manchinhas de sujidade e espuma -> _Manchas e _Espuma, no fim
//   - Nome que aparece no ecrã -> aspetoBloo e aspetoMin

/// As reações. O nome de cada uma é o fim do nome da imagem.
enum Reacao {
  feliz, // braços no ar, a sorrir
  chorar, // lágrimas
  confuso, // olhos em espiral e um rabisco por cima
  festa, // chapéu de festa e confetes
  fixe, // óculos de sol
  estrelas, // olhos de estrela (adorou!)
  surpreso, // olhos muito abertos
  apertado, // olhos fechados com força (> <)
  gritar, // boca muito aberta
  zangado, // sobrancelhas zangadas
  dormir, // a dormir (zzz)
  coracao, // abraçado a um coração
  preocupado, // uma gotinha de suor
  tonto, // olhos em espiral, a abanar
  corado, // muito vermelho (envergonhado)
  aborrecido, // olhos meio fechados e "..."

  // Da folha nova numerada (a casa usa estas):
  tranquilo, // 1 e 12: calmos, a olhar
  fome, // 27 e 23: a babar
  sono, // 10 e 21: a dormir
  infeliz, // 30 e 20: amuados
  banho, // 29 e 25: olhos fechados com força (quando lhes batem)
  lavar, // 7 e 14: no banho (Min de olhos ><, Bloo com olhos em espiral)
  carinho, // 11 e 22: abraçados a um coração
  bem, // 5 e 16: olhos de estrela (barras todas cheias, ou a comer)
}

/// O caminho da imagem de uma reação, ex.: imagemReacao('bloo', Reacao.feliz)
String imagemReacao(String quem, Reacao reacao) =>
    'assets/images/bichinhos/${quem}_${reacao.name}.png';

/// O nome e o começo do nome das imagens de cada bichinho.
class AspetoBichinho {
  final String nome;
  final String imagem; // começo do nome das imagens (ex.: 'bloo')
  const AspetoBichinho({required this.nome, required this.imagem});
}

const AspetoBichinho aspetoBloo = AspetoBichinho(nome: 'Bloo', imagem: 'bloo');
const AspetoBichinho aspetoMin = AspetoBichinho(nome: 'Min', imagem: 'min');

AspetoBichinho aspetoDe(String id) => id == 'min' ? aspetoMin : aspetoBloo;

/// 📌 A cara "normal" do bichinho, conforme as barras.
/// (Quando a criança faz alguma coisa, aparece durante uns
/// segundos outra reação, ver cuidar_page.dart.)
/// Os limites estão em precos.dart (limiteFome, limiteTriste...).
Reacao reacaoDoMomento({
  required double barriga,
  required double felicidade,
  required double energia,
  double limpeza = 100,
  required bool aDormir,
}) {
  if (aDormir) return Reacao.sono; // luz do quarto apagada
  if (barriga < limiteFome) return Reacao.fome; // a babar (fome ganha à tristeza)
  if (felicidade < limiteTriste) return Reacao.infeliz; // amuado
  if (energia < limiteCansado) return Reacao.sono; // cheio de sono
  // Tudo bem: a cara normal, calmos (1 e 12). Os olhos de estrela
  // (Reacao.bem) só aparecem uns segundos ao comer e no fim do banho.
  return Reacao.tranquilo;
}

/// Mostra só a imagem de uma reação (sem roupas).
/// Serve para usar noutros ecrãs, ex.: ImagemBichinho('min', Reacao.festa)
class ImagemBichinho extends StatelessWidget {
  final String quem; // 'bloo' ou 'min'
  final Reacao reacao;
  final double tamanho;
  final bool oculosDoBloo; // desenha os óculos do Bloo por cima

  const ImagemBichinho(
    this.quem,
    this.reacao, {
    super.key,
    this.tamanho = 100,
    this.oculosDoBloo = true,
  });

  @override
  Widget build(BuildContext context) {
    final imagem = _imagem();
    if (quem != 'bloo' || !oculosDoBloo) return imagem;
    return Stack(
      children: [
        imagem,
        Positioned.fill(
          child: CustomPaint(
            painter: VestuarioPainter(
              quem: quem,
              reacao: reacao,
              vestidas: const [],
            ),
          ),
        ),
      ],
    );
  }

  Widget _imagem() {
    return Image.asset(
      imagemReacao(quem, reacao),
      width: tamanho,
      height: tamanho,
      fit: BoxFit.contain,
      // Sem "piscar" quando a imagem muda para outra reação.
      gaplessPlayback: true,
      // Se a imagem faltar, aparece um hamster emoji.
      errorBuilder: (context, erro, pilha) => SizedBox(
        width: tamanho,
        height: tamanho,
        child: Center(
          child: Text('🐹', style: TextStyle(fontSize: tamanho * 0.6)),
        ),
      ),
    );
  }
}

/// O bichinho com a reação, as roupas vestidas e, se for o caso,
/// manchinhas de sujidade ou espuma do banho.
class BichinhoDesenho extends StatelessWidget {
  final AspetoBichinho aspeto;
  final Reacao reacao;
  final Map<Sitio, String> vestido; // sítio -> id da roupa
  final Map<String, int> cores; // id da roupa -> n.º da cor escolhida
  final double tamanho;
  final bool sujo; // mostra manchinhas
  final double espuma; // 0 = sem espuma, 1 = cheio de espuma

  const BichinhoDesenho({
    super.key,
    required this.aspeto,
    required this.reacao,
    this.vestido = const {},
    this.cores = const {},
    this.tamanho = 160,
    this.sujo = false,
    this.espuma = 0,
  });

  @override
  Widget build(BuildContext context) {
    final vestidas = [
      for (final id in vestido.values)
        if (roupaPorId(id) case final r?)
          (r, r.cores[(cores[id] ?? 0).clamp(0, r.cores.length - 1)]),
    ];
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ImagemBichinho(
            aspeto.imagem,
            reacao,
            tamanho: tamanho,
            oculosDoBloo: false, // quem os desenha é o VestuarioPainter
          ),
          if (sujo)
            Positioned.fill(
              child: CustomPaint(painter: _Manchas(aspeto.imagem)),
            ),
          // Os óculos do Bloo e as roupas, por cima da imagem.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: VestuarioPainter(
                  quem: aspeto.imagem,
                  reacao: reacao,
                  vestidas: vestidas,
                ),
              ),
            ),
          ),
          if (espuma > 0)
            Positioned.fill(child: CustomPaint(painter: _Espuma(espuma))),
        ],
      ),
    );
  }
}

/// A imagem de uma reação do Bloo OU da Min (escolhido à sorte).
/// Útil nas celebrações, para aparecerem os dois à vez.
String imagemDeUmBichinho(Reacao reacao) =>
    imagemReacao(Random().nextBool() ? 'bloo' : 'min', reacao);

// Manchinhas castanhas quando a limpeza está baixa.
// 🎨 Cor das manchas: Color(0x88...) — o "88" é a transparência.
class _Manchas extends CustomPainter {
  final String quem;
  _Manchas(this.quem);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 200);
    final cor = Paint()..color = const Color(0x887A5230);
    final dx = quem == 'min' ? 10.0 : 0.0; // a Min está mais à direita
    for (final (x, y, r) in [
      (70.0, 60.0, 6.0),
      (138.0, 70.0, 5.0),
      (84.0, 150.0, 7.0),
      (126.0, 160.0, 5.0),
      (60.0, 112.0, 4.0),
      (150.0, 120.0, 6.0),
    ]) {
      canvas.drawCircle(Offset(x + dx, y), r, cor);
      canvas.drawCircle(Offset(x + dx + r, y + r * 0.6), r * 0.6, cor);
    }
  }

  @override
  bool shouldRepaint(_Manchas antigo) => antigo.quem != quem;
}

// Bolhas de espuma do banho. "quanto" vai de 0 a 1: quanto mais
// se esfrega o sabão, mais bolhas aparecem.
class _Espuma extends CustomPainter {
  final double quanto;
  _Espuma(this.quanto);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 200);
    final branco = Paint()..color = const Color(0xEEFFFFFF);
    final contorno = Paint()
      ..color = const Color(0xFF9FD3F5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final sorte = Random(7); // sempre as mesmas bolhas
    final quantas = (40 * quanto).round();
    for (var i = 0; i < quantas; i++) {
      final c = Offset(
        50 + sorte.nextDouble() * 110,
        25 + sorte.nextDouble() * 105, // mais na cabeça e no peito
      );
      final r = 6 + sorte.nextDouble() * 10;
      canvas.drawCircle(c, r, branco);
      canvas.drawCircle(c, r, contorno);
    }
  }

  @override
  bool shouldRepaint(_Espuma antigo) => antigo.quanto != quanto;
}
