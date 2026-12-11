import 'dart:math';

import 'package:flutter/material.dart';

import '../../servicos/sons_musica.dart';
import '../../tema/cores.dart';
import 'componentes_musica.dart';

// ==========================================
// VIOLÃO
// ==========================================
// 6 cordas. A criança escolhe um acorde (Dó, Ré, Sol...) e
// depois passa o dedo pelas cordas, como num violão a sério.
// Também pode tocar numa corda de cada vez.
//
// 📌 COMO MUDAR AS COISAS MAIS COMUNS:
//  - Cor e grossura das cordas → listas _coresCordas e _grossuras
//  - Acordes (nome, cor, notas) → lista _acordes
//  - Cor da madeira do violão   → procura "colors: [" (degradê)
//  - Cor da "boca" (buraco)     → procura "0xFF8B5E3C"
//  - Florzinhas de decoração    → procura '🌸' e '🌼'
//  - Frases do ecrã             → procura o texto entre aspas

// Notas MIDI das cordas soltas, da mais grossa (Mi grave)
// à mais fina (Mi agudo).
const _cordasSoltas = [40, 45, 50, 55, 59, 64];

// 📏 Grossura de cada corda, da de cima para a de baixo.
// 🎨 E a cor de cada uma (as 3 graves são douradas, as outras
// prateadas).
const _grossuras = [5.0, 4.3, 3.6, 2.9, 2.3, 1.8];
const _coresCordas = [
  Color(0xFFD4A55A),
  Color(0xFFD4A55A),
  Color(0xFFD4A55A),
  Color(0xFFF3F0F7),
  Color(0xFFF3F0F7),
  Color(0xFFF3F0F7),
];

class _Acorde {
  final String nome;
  final Color cor;
  // Em que "casa" (traste) se carrega em cada corda.
  // 0 = corda solta, null = essa corda não se toca.
  final List<int?> casas;
  const _Acorde(this.nome, this.cor, this.casas);
}

// 🎸 Os acordes que aparecem nos botões lá em cima.
// Cada um tem: nome 🔤, cor 🎨 e as casas de cada corda
// (da corda de cima para a de baixo).
// Para acrescentar um acorde, procura na internet o "desenho"
// dele para violão e copia os números (x = null).
const _acordes = [
  _Acorde('Dó', Color(0xFFFF9AA2), [null, 3, 2, 0, 1, 0]),
  _Acorde('Ré', Color(0xFFFFC48C), [null, null, 0, 2, 3, 2]),
  _Acorde('Mi menor', amarelo, [0, 2, 2, 0, 0, 0]),
  _Acorde('Fá', verde, [null, null, 3, 2, 1, 1]),
  _Acorde('Sol', Color(0xFF9AD0F5), [3, 2, 0, 0, 0, 3]),
  _Acorde('Lá menor', lilas, [null, 0, 2, 2, 1, 0]),
  _Acorde('Cordas soltas', rosa, [0, 0, 0, 0, 0, 0]),
];

class ViolaoPage extends StatefulWidget {
  const ViolaoPage({super.key});

  @override
  State<ViolaoPage> createState() => _ViolaoPageState();
}

class _ViolaoPageState extends State<ViolaoPage> with TickerProviderStateMixin {
  final Map<int, Som> _sons = {};
  bool _pronto = false;
  _Acorde _acorde = _acordes.first;

  // Uma animação por corda, para ela "tremer" quando é tocada.
  late final List<AnimationController> _vibracoes = List.generate(
    6,
    (_) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    ),
  );

  // Para cada dedo no ecrã: onde estava e qual a última corda que tocou.
  final Map<int, double> _ultimoY = {};
  final Map<int, int> _ultimaCorda = {};

  @override
  void initState() {
    super.initState();
    _prepararSons();
  }

  Future<void> _prepararSons() async {
    // Todas as notas que algum acorde pode precisar.
    final notas = <int>{};
    for (final acorde in _acordes) {
      for (var corda = 0; corda < 6; corda++) {
        final casa = acorde.casas[corda];
        if (casa != null) notas.add(_cordasSoltas[corda] + casa);
      }
    }
    await Future.wait(
      notas.map((nota) async {
        _sons[nota] = await Som.carregar(
          'violao_$nota',
          () => Sintetizador.violao(frequenciaDaNota(nota)),
        );
      }),
    );
    if (mounted) setState(() => _pronto = true);
  }

  @override
  void dispose() {
    for (final vibracao in _vibracoes) {
      vibracao.dispose();
    }
    for (final som in _sons.values) {
      som.libertar();
    }
    super.dispose();
  }

  void _tocarCorda(int corda) {
    final casa = _acorde.casas[corda];
    if (casa == null) return; // corda que não faz parte do acorde
    _sons[_cordasSoltas[corda] + casa]?.tocar();
    _vibracoes[corda].forward(from: 0);
  }

  /// Toca as cordas todas, uma a seguir à outra (rasgado).
  Future<void> _tocarAcorde() async {
    for (var corda = 0; corda < 6; corda++) {
      _tocarCorda(corda);
      await Future.delayed(const Duration(milliseconds: 35));
      if (!mounted) return;
    }
  }

  // ------------------------------------------
  // Dedos a passar pelas cordas
  // ------------------------------------------

  int _cordaMaisPerto(double y, double altura) {
    final espaco = altura / 6;
    return (y / espaco).floor().clamp(0, 5);
  }

  void _dedoPousou(PointerDownEvent e, double altura) {
    final corda = _cordaMaisPerto(e.localPosition.dy, altura);
    _tocarCorda(corda);
    _ultimoY[e.pointer] = e.localPosition.dy;
    _ultimaCorda[e.pointer] = corda;
  }

  void _dedoMexeu(PointerMoveEvent e, double altura) {
    final antes = _ultimoY[e.pointer];
    if (antes == null) return;
    final agora = e.localPosition.dy;
    final espaco = altura / 6;

    // Ver que cordas ficaram entre a posição antiga e a nova.
    final aDescer = agora > antes;
    final ordem = aDescer ? [0, 1, 2, 3, 4, 5] : [5, 4, 3, 2, 1, 0];
    for (final corda in ordem) {
      final yCorda = espaco * (corda + 0.5);
      final passou = aDescer
          ? (antes < yCorda && agora >= yCorda)
          : (antes > yCorda && agora <= yCorda);
      if (passou && _ultimaCorda[e.pointer] != corda) {
        _tocarCorda(corda);
        _ultimaCorda[e.pointer] = corda;
      }
    }
    _ultimoY[e.pointer] = agora;
  }

  void _dedoSaiu(PointerEvent e) {
    _ultimoY.remove(e.pointer);
    _ultimaCorda.remove(e.pointer);
  }

  // ------------------------------------------
  // Desenho do ecrã
  // ------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creme, // 🎨 cor do fundo do ecrã
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🔤 Título lá em cima.
            const BarraInstrumento(titulo: 'Violão 🎸'),
            // A fila de botões dos acordes (dá para arrastar para o lado).
            SizedBox(
              height: 52, // 📏 altura da fila de botões
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                children: [
                  for (final acorde in _acordes) ...[
                    BotaoPilula(
                      texto: acorde.nome,
                      cor: acorde.cor,
                      escolhido: acorde == _acorde,
                      // Ao escolher um acorde, ele toca logo uma vez.
                      aoClicar: () {
                        setState(() => _acorde = acorde);
                        if (_pronto) _tocarAcorde();
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            // 🔤 Frase de ajuda por cima do violão.
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                'Escolhe um acorde e passa o dedo pelas cordas! 👆',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16, // 📏 tamanho da letra
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),
            ),
            // O violão ocupa o espaço que sobra (Expanded).
            Expanded(
              child: _pronto
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                      child: _corpoDoViolao(),
                    )
                  : const ACarregarSons(),
            ),
            // O botão grande de baixo: toca o acorde todo.
            // 🎨 Tem a mesma cor do acorde escolhido.
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 12, 40, 16),
              child: FilledButton.icon(
                onPressed: _pronto ? _tocarAcorde : null,
                style: FilledButton.styleFrom(
                  backgroundColor: _acorde.cor,
                  foregroundColor: texto,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: const BorderSide(color: Colors.white, width: 3),
                  ),
                ),
                icon: const Text('🎶', style: TextStyle(fontSize: 22)),
                // 🔤 Texto do botão, ex.: "Tocar Dó".
                label: Text(
                  'Tocar ${_acorde.nome}',
                  style: const TextStyle(
                    fontSize: 18, // 📏 tamanho da letra do botão
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Desenha o corpo do violão com as cordas.
  // O Listener apanha os dedos em qualquer sítio do corpo.
  Widget _corpoDoViolao() {
    return LayoutBuilder(
      builder: (context, limites) {
        final altura = limites.maxHeight;
        final espaco = altura / 6;
        // 📏 Tamanho da boca: 0.32 = 32% do lado mais pequeno.
        final raioBoca = min(limites.maxWidth, altura) * 0.32;

        return Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => _dedoPousou(e, altura),
          onPointerMove: (e) => _dedoMexeu(e, altura),
          onPointerUp: _dedoSaiu,
          onPointerCancel: _dedoSaiu,
          child: Container(
            decoration: BoxDecoration(
              // 🎨 A madeira: um degradê de duas cores.
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF6C99B), Color(0xFFE9A97A)],
              ),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: roxo.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Stack(
              children: [
                // A "boca" do violão (o buraco redondo).
                Center(
                  child: Container(
                    width: raioBoca * 2,
                    height: raioBoca * 2,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B5E3C), // 🎨 buraco castanho
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFFFE4A5), // 🎨 aro amarelo
                        width: 6, // 📏 grossura do aro
                      ),
                    ),
                  ),
                ),
                // Florzinhas de decoração.
                const Positioned(
                  left: 14,
                  top: 10,
                  child: Text('🌸', style: TextStyle(fontSize: 26)),
                ),
                const Positioned(
                  right: 14,
                  bottom: 10,
                  child: Text('🌼', style: TextStyle(fontSize: 26)),
                ),
                // As 6 cordas.
                for (var corda = 0; corda < 6; corda++)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: espaco * (corda + 0.5) - 12,
                    height: 24,
                    child: _Corda(
                      vibracao: _vibracoes[corda],
                      grossura: _grossuras[corda],
                      cor: _coresCordas[corda],
                      tocavel: _acorde.casas[corda] != null,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Uma corda: uma linha que treme quando é tocada.
class _Corda extends StatelessWidget {
  final AnimationController vibracao;
  final double grossura;
  final Color cor;
  final bool tocavel;

  const _Corda({
    required this.vibracao,
    required this.grossura,
    required this.cor,
    required this.tocavel,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: tocavel ? 1 : 0.35,
      child: Row(
        children: [
          // Um ✕ mostra as cordas que não se tocam neste acorde.
          SizedBox(
            width: 28,
            child: tocavel
                ? null
                : const Center(
                    child: Text(
                      '✕',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: vibracao,
              builder: (context, _) => CustomPaint(
                painter: _PintorCorda(
                  progresso: vibracao.isAnimating ? vibracao.value : 1,
                  grossura: grossura,
                  cor: cor,
                ),
                size: Size.infinite,
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}

class _PintorCorda extends CustomPainter {
  final double progresso; // 0 = acabou de ser tocada, 1 = parada
  final double grossura;
  final Color cor;

  _PintorCorda({
    required this.progresso,
    required this.grossura,
    required this.cor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final meio = size.height / 2;
    // A amplitude começa grande e vai diminuindo.
    final amplitude = 7 * (1 - progresso);
    // A corda balança para cima e para baixo várias vezes.
    final balanco = sin(progresso * pi * 14) * amplitude;

    final caminho = Path()..moveTo(0, meio);
    caminho.quadraticBezierTo(
      size.width / 2,
      meio + balanco * 2,
      size.width,
      meio,
    );

    // Sombra por baixo, para a corda parecer "levantada".
    canvas.drawPath(
      caminho.shift(const Offset(0, 2)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = grossura,
    );
    canvas.drawPath(
      caminho,
      Paint()
        ..color = cor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = grossura,
    );
  }

  @override
  bool shouldRepaint(_PintorCorda antigo) =>
      antigo.progresso != progresso || antigo.cor != cor;
}
