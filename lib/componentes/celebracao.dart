import 'dart:math';

import 'package:flutter/material.dart';

import '../tema/cores.dart';

// ==========================================
// CELEBRAÇÃO: ESTRELINHAS E CONFETES 🎉
// ==========================================
// Uma "explosão" de estrelinhas e confetes que aparece por
// cima de tudo quando a criança acaba alguma coisa (guardar
// uma pintura, tocar uma música até ao fim, ...).
//
// COMO USAR NUM ECRÃ (também nos jogos novos):
//   1. No início do ficheiro:
//        import '../../componentes/celebracao.dart';
//      (o número de "../" depende de onde está o ficheiro)
//   2. Quando a criança acaba alguma coisa:
//        mostrarCelebracao(context);
//      ou com uma frase no meio do ecrã:
//        mostrarCelebracao(context, mensagem: '+5 🪙');
//      ou com uma imagem por cima da frase (ex.: a Min em festa):
//        mostrarCelebracao(context, mensagem: '+5 🪙',
//            imagem: 'assets/images/bichinhos/min_festa.png');
//
// A celebração não tapa os toques: a criança pode continuar a
// brincar enquanto os confetes caem. Ela desaparece sozinha.
//
// ONDE MUDAR AS COISAS:
//   - Cores dos confetes         -> lista _coresConfetes
//   - Quantos confetes/estrelas  -> _quantidade
//   - Quanto tempo dura          -> _duracao
//   - Aspeto da frase do meio    -> _Mensagem, no fim do ficheiro
//   - Tamanho da imagem do meio  -> _Mensagem (height: 170)

// Cores dos confetes. Podes pôr cores da Bloomin (cores.dart)
// ou códigos novos, por exemplo Color(0xFFFF8FAB).
const List<Color> _coresConfetes = [
  rosa,
  lilas,
  verde,
  amarelo,
  Color(0xFFFFB86B), // laranja
  Color(0xFF8FD3FF), // azul clarinho
  Color(0xFFFF8FAB), // rosa forte
];

const int _quantidade = 70; // quantos bocadinhos saltam
const Duration _duracao = Duration(milliseconds: 2600); // quanto tempo dura

/// Mostra a celebração por cima de TODOS os ecrãs.
/// Funciona mesmo que o ecrã atual feche logo a seguir
/// (por exemplo, depois de guardar uma pintura).
void mostrarCelebracao(
  BuildContext context, {
  String? mensagem,
  String? imagem,
}) {
  final overlay = Navigator.of(context, rootNavigator: true).overlay;
  if (overlay == null) return;
  late OverlayEntry entrada;
  entrada = OverlayEntry(
    builder: (_) => Celebracao(
      mensagem: mensagem,
      imagem: imagem,
      aoAcabar: () => entrada.remove(),
    ),
  );
  overlay.insert(entrada);
}

/// O widget da celebração. Normalmente usa-se através de
/// mostrarCelebracao(...), mas também se pode pôr dentro de
/// um Stack num jogo novo.
class Celebracao extends StatefulWidget {
  final String? mensagem; // frase no meio (ou null = sem frase)
  final String? imagem; // imagem no meio (ou null = sem imagem)
  final VoidCallback? aoAcabar; // corre quando a animação acaba

  const Celebracao({super.key, this.mensagem, this.imagem, this.aoAcabar});

  @override
  State<Celebracao> createState() => _CelebracaoState();
}

class _CelebracaoState extends State<Celebracao>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controlo = AnimationController(
    vsync: this,
    duration: _duracao,
  );
  late final List<_Particula> _particulas;

  @override
  void initState() {
    super.initState();
    final sorte = Random();
    _particulas = List.generate(_quantidade, (_) => _Particula(sorte));
    _controlo.forward().whenComplete(() => widget.aoAcabar?.call());
  }

  @override
  void dispose() {
    _controlo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // IgnorePointer = os toques passam através da celebração.
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controlo,
        builder: (context, _) {
          final t = _controlo.value; // vai de 0 (início) a 1 (fim)
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _ConfetesPainter(_particulas, t)),
              ),
              if (widget.mensagem != null || widget.imagem != null)
                Center(
                  child: _Mensagem(
                    texto: widget.mensagem,
                    imagem: widget.imagem,
                    t: t,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ------------------------------------------
// CADA BOCADINHO (estrela, confete ou bolinha)
// ------------------------------------------
enum _Forma { estrela, confete, bolinha }

class _Particula {
  late final _Forma forma;
  late final Color cor;
  late final double angulo; // para onde salta
  late final double forca; // com que força salta
  late final double tamanho;
  late final double rodar; // quanto roda enquanto cai
  late final double atraso; // começa um bocadinho depois das outras

  _Particula(Random sorte) {
    final n = sorte.nextDouble();
    // 35% estrelas, 45% confetes, 20% bolinhas.
    forma = n < 0.35
        ? _Forma.estrela
        : (n < 0.8 ? _Forma.confete : _Forma.bolinha);
    cor = forma == _Forma.estrela && sorte.nextBool()
        ? const Color(0xFFFFD54F) // estrelas douradas
        : _coresConfetes[sorte.nextInt(_coresConfetes.length)];
    // Saltam para cima (entre -160º e -20º), em leque.
    angulo = -pi * (0.12 + 0.76 * sorte.nextDouble());
    forca = 0.55 + sorte.nextDouble() * 0.6;
    tamanho = forma == _Forma.estrela
        ? 9 + sorte.nextDouble() * 9
        : 5 + sorte.nextDouble() * 6;
    rodar = (sorte.nextDouble() - 0.5) * 14;
    atraso = sorte.nextDouble() * 0.12;
  }
}

class _ConfetesPainter extends CustomPainter {
  final List<_Particula> particulas;
  final double t;

  _ConfetesPainter(this.particulas, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Os bocadinhos saem de um ponto um pouco abaixo do meio.
    final origem = Offset(size.width / 2, size.height * 0.55);
    final escala = size.shortestSide;

    for (final p in particulas) {
      final tp = ((t - p.atraso) / (1 - p.atraso)).clamp(0.0, 1.0);
      if (tp <= 0) continue;

      // Física simples: saltam para cima e a gravidade puxa-os
      // para baixo. Os números grandes = mais longe.
      final velocidade = p.forca * escala * 1.4;
      final x = origem.dx + cos(p.angulo) * velocidade * tp;
      final y =
          origem.dy +
          sin(p.angulo) * velocidade * tp +
          escala * 1.3 * tp * tp; // gravidade

      // Desaparecem devagarinho no último terço.
      final opacidade = tp < 0.65 ? 1.0 : (1 - (tp - 0.65) / 0.35);
      final pincel = Paint()
        ..color = p.cor.withValues(alpha: opacidade.clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rodar * tp);
      switch (p.forma) {
        case _Forma.estrela:
          canvas.drawPath(_estrela(p.tamanho), pincel);
        case _Forma.confete:
          // Confete a "virar": a altura encolhe e cresce.
          final virar = cos(tp * 18 + p.rodar).abs();
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: p.tamanho * 1.6,
                height: p.tamanho * (0.3 + 0.7 * virar),
              ),
              const Radius.circular(2),
            ),
            pincel,
          );
        case _Forma.bolinha:
          canvas.drawCircle(Offset.zero, p.tamanho / 2, pincel);
      }
      canvas.restore();
    }
  }

  // Desenha uma estrela de 5 pontas com o centro no (0, 0).
  Path _estrela(double raio) {
    final caminho = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? raio : raio * 0.45;
      final a = -pi / 2 + i * pi / 5;
      final ponto = Offset(cos(a) * r, sin(a) * r);
      if (i == 0) {
        caminho.moveTo(ponto.dx, ponto.dy);
      } else {
        caminho.lineTo(ponto.dx, ponto.dy);
      }
    }
    return caminho..close();
  }

  @override
  bool shouldRepaint(_ConfetesPainter antigo) => antigo.t != t;
}

// ------------------------------------------
// A FRASE DO MEIO (ex.: "+5 🪙")
// ------------------------------------------
// Aparece a "saltar", fica um bocadinho e desaparece.
// Podes mudar o tamanho da letra (fontSize) e as cores aqui.
class _Mensagem extends StatelessWidget {
  final String? texto;
  final String? imagem;
  final double t;

  const _Mensagem({required this.texto, required this.imagem, required this.t});

  @override
  Widget build(BuildContext context) {
    // Cresce no primeiro terço do tempo, com um pequeno "salto".
    final crescer = Curves.elasticOut.transform((t / 0.35).clamp(0.0, 1.0));
    final opacidade = t < 0.75 ? 1.0 : (1 - (t - 0.75) / 0.25);
    return Opacity(
      opacity: opacidade.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: crescer,
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (imagem != null)
                Image.asset(imagem!, height: 170), // 📏 tamanho da imagem
              if (texto != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: creme,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: lilas, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Color(0x33000000), blurRadius: 12),
                    ],
                  ),
                  child: Text(
                    texto!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: roxo,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
