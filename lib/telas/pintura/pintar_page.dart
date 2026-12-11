import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../tema/cores.dart';
import 'desenhos.dart';
import 'escolher_moldura_page.dart';
import 'molduras.dart';
import 'paleta_cores.dart';

// ==========================================
// FOLHA DE PINTAR
// ==========================================
// A criança escolhe um lápis (ou a borracha) e
// pinta com o dedo. As linhas do desenho ficam
// sempre por cima, por isso nunca se apagam.
//
// ONDE MUDAR AS COISAS NESTE FICHEIRO:
//   - As cores dos lápis              -> coresLapis
//   - As 3 grossuras do pincel        -> grossuras
//   - Barra de cima (título, OK)      -> _barraDeCima()
//   - A folha branca (borda, sombra)  -> _folha()
//   - Botões de grossura e borracha   -> _grossurasEBorracha()
//   - A caixa amarela dos lápis       -> _caixaDeLapis()
//   - O botão "Mais cores"            -> _botaoMaisCores()
//   - Janela "Queres sair?"           -> _confirmarSaida()
//   - O desenho de cada lápis         -> _LapisPainter (no fim)
//   - O desenho da borracha           -> _BorrachaPainter (no fim)

/// Um risco feito com o dedo.
///
/// Os pontos e a grossura são guardados "em proporção" à
/// largura da folha (de 0 a 1). Assim o desenho fica igual
/// mesmo que a folha mude de tamanho (telemóvel deitado)
/// ou quando voltamos a abrir a pintura da galeria.
class Traco {
  Traco({required this.cor, required this.largura, required this.borracha});

  final Color cor; // a cor do risco
  final double largura; // a grossura do risco
  final bool borracha; // true se foi feito com a borracha
  final List<Offset> pontos = []; // os pontos por onde o dedo passou

  // Transforma o risco em texto (JSON), para o guardar num ficheiro.
  // Os números ficam com 4 casas decimais para o ficheiro ser pequeno.
  Map<String, dynamic> paraJson() => {
    'cor': cor.toARGB32(),
    'largura': largura,
    'borracha': borracha,
    'pontos': [
      for (final p in pontos) ...[
        double.parse(p.dx.toStringAsFixed(4)),
        double.parse(p.dy.toStringAsFixed(4)),
      ],
    ],
  };

  // O contrário de paraJson(): lê o texto guardado e volta a
  // criar o risco. Os pontos estão guardados assim:
  // [x1, y1, x2, y2, ...], por isso lemos 2 números de cada vez.
  factory Traco.deJson(Map<String, dynamic> json) {
    final traco = Traco(
      cor: Color(json['cor'] as int),
      largura: (json['largura'] as num).toDouble(),
      borracha: json['borracha'] as bool,
    );
    final numeros = (json['pontos'] as List).cast<num>();
    for (var i = 0; i + 1 < numeros.length; i += 2) {
      traco.pontos.add(
        Offset(numeros[i].toDouble(), numeros[i + 1].toDouble()),
      );
    }
    return traco;
  }
}

// AS CORES DOS LÁPIS, pela ordem em que aparecem na caixa.
// Para acrescentar um lápis, copia uma linha e muda o código
// da cor (os 6 caracteres depois de 0xFF; ver lib/tema/cores.dart).
// Para tirar um lápis, apaga a linha.
// O primeiro lápis da lista é o que vem escolhido ao abrir.
const List<Color> coresLapis = [
  Color(0xFFE53935), // vermelho
  Color(0xFF9B1B30), // vinho
  Color(0xFFFF7F6E), // coral
  Color(0xFFFF8A26), // laranja
  Color(0xFFFFD54F), // amarelo
  Color(0xFFFFF59D), // amarelo claro
  Color(0xFFE0B13A), // dourado
  Color(0xFF9CCC65), // verde claro
  Color(0xFF2E9E5B), // verde
  Color(0xFF1B5E20), // verde escuro
  Color(0xFF4DD0C4), // verde-água
  Color(0xFF4FC3F7), // azul claro
  Color(0xFF1E66D0), // azul
  Color(0xFF1A2A6C), // azul-marinho
  Color(0xFFC9A7F0), // lilás
  Color(0xFF8E5BD6), // roxo
  Color(0xFFF48FB1), // rosa
  Color(0xFFD81B78), // rosa forte
  Color(0xFFFFCBA4), // pele clara
  Color(0xFFC68642), // pele morena
  Color(0xFF8D5A3B), // castanho
  Color(0xFFF5E6CC), // bege
  Color(0xFF9E9E9E), // cinzento
  Color(0xFF263238), // preto
  Color(0xFFFFFFFF), // branco
];

// AS GROSSURAS DO PINCEL: fino, médio e grosso (em pixels).
// Podes mudar os números ou pôr mais um (ex.: [6, 12, 20, 32]).
const List<double> grossuras = [8, 16, 28];

class PintarPage extends StatefulWidget {
  /// Se for null, é uma folha em branco.
  final Desenho? desenho;

  /// Quando a criança volta a abrir uma pintura da galeria:
  /// os riscos que já tinha, o ficheiro antigo e a moldura.
  final List<Traco>? tracosIniciais;
  final File? ficheiroOriginal;
  final TipoMoldura? molduraInicial;

  const PintarPage({
    super.key,
    this.desenho,
    this.tracosIniciais,
    this.ficheiroOriginal,
    this.molduraInicial,
  });

  @override
  State<PintarPage> createState() => _PintarPageState();
}

class _PintarPageState extends State<PintarPage> {
  // "Etiqueta" da folha, para sabermos o tamanho dela e para
  // a podermos "fotografar" no fim.
  final _chaveFolha = GlobalKey();
  // Todos os riscos feitos até agora (começa com os riscos
  // antigos, se a pintura veio da galeria).
  late final List<Traco> _tracos = [...?widget.tracosIniciais];
  // Um "sininho": cada vez que muda, a folha volta a ser desenhada.
  // Assim o risco aparece enquanto o dedo se mexe.
  final _repintar = ValueNotifier<int>(0);

  /// Os lápis da caixa: as cores normais mais as cores
  /// novas que a criança escolhe na paleta.
  final List<Color> _lapis = [...coresLapis];
  // Controla o deslizar da caixa de lápis (para voltar ao início).
  final _rolarLapis = ScrollController();

  Color _cor = coresLapis.first; // a cor escolhida (começa no 1.º lápis)
  bool _mudou = false; // há riscos novos por guardar?
  // A grossura escolhida ao abrir: grossuras[1] = a do meio.
  // ([0] = a 1.ª, a mais fina; [2] = a 3.ª, a mais grossa.)
  double _grossura = grossuras[1];
  bool _borracha = false; // true quando a borracha está escolhida
  int? _dedo; // o número do dedo que está a pintar (só 1 de cada vez)
  bool _aPreparar = false; // true enquanto prepara a imagem depois do OK

  @override
  void dispose() {
    _repintar.dispose();
    _rolarLapis.dispose();
    super.dispose();
  }

  // ---------- Pintar com o dedo ----------

  /// Largura da folha no ecrã, para guardar tudo em proporção.
  double get _larguraFolha => _chaveFolha.currentContext!.size!.width;

  // O dedo TOCOU na folha: começa um risco novo.
  void _comecar(PointerDownEvent e) {
    if (_dedo != null) return; // só um dedo de cada vez
    _dedo = e.pointer;
    final w = _larguraFolha;
    final traco = Traco(
      cor: _cor,
      // A borracha é 1.6 vezes mais grossa do que o lápis
      // (muda o 1.6 para uma borracha maior ou mais pequena).
      largura: (_borracha ? _grossura * 1.6 : _grossura) / w,
      borracha: _borracha,
    )..pontos.add(e.localPosition / w);
    setState(() {
      _tracos.add(traco);
      _mudou = true;
    });
  }

  // O dedo MEXEU-SE: junta mais um ponto ao risco atual.
  void _mexer(PointerMoveEvent e) {
    if (e.pointer != _dedo) return;
    _tracos.last.pontos.add(e.localPosition / _larguraFolha);
    _repintar.value++;
  }

  // O dedo SAIU da folha: o risco acabou.
  void _acabar(PointerEvent e) {
    if (e.pointer == _dedo) _dedo = null;
  }

  // Botão ↶ (desfazer): apaga o último risco feito.
  void _desfazer() {
    if (_tracos.isEmpty) return;
    setState(() {
      _tracos.removeLast();
      _mudou = true;
    });
  }

  // ---------- Botão OK ----------

  // Corre ao tocar em "OK ✓": "fotografa" a folha e abre o
  // ecrã de escolher a moldura.
  Future<void> _terminar() async {
    if (_aPreparar) return;
    setState(() => _aPreparar = true);

    // pixelRatio: 2.5 = imagem 2,5 vezes maior (mais qualidade).
    final fronteira =
        _chaveFolha.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final imagem = await fronteira.toImage(pixelRatio: 2.5);

    if (!mounted) return;
    setState(() => _aPreparar = false);

    final guardou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EscolherMolduraPage(
          pintura: imagem,
          // Guardamos também os riscos, para dar para
          // continuar a pintar mais tarde.
          dados: {
            'desenho': widget.desenho?.nome,
            'tracos': [for (final t in _tracos) t.paraJson()],
          },
          ficheiroOriginal: widget.ficheiroOriginal,
          molduraInicial: widget.molduraInicial,
        ),
      ),
    );

    // Se a pintura foi guardada, fecha também este ecrã.
    if (guardou == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  // Janela "Queres sair?" que aparece se a criança tentar sair
  // com riscos por guardar. Podes mudar os textos aqui.
  Future<bool> _confirmarSaida() async {
    final resposta = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: creme,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text(
          'Queres sair? 🥺',
          style: TextStyle(color: roxo, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'A tua pintura ainda não foi guardada.',
          style: TextStyle(color: texto),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Continuar a pintar',
              style: TextStyle(color: roxo),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair', style: TextStyle(color: texto)),
          ),
        ],
      ),
    );
    return resposta ?? false;
  }

  // ---------- Ecrã ----------

  @override
  Widget build(BuildContext context) {
    // PopScope = controla o botão "voltar". Se houver riscos por
    // guardar (_mudou), em vez de sair pergunta primeiro.
    return PopScope(
      canPop: !_mudou,
      onPopInvokedWithResult: (saiu, _) async {
        if (saiu) return;
        final navegador = Navigator.of(context);
        if (await _confirmarSaida()) navegador.pop();
      },
      child: Scaffold(
        body: SafeArea(
          // Telemóvel de pé (portrait): tudo de cima para baixo.
          child: MediaQuery.orientationOf(context) == Orientation.portrait
              ? Column(
                  children: [
                    _barraDeCima(),
                    Expanded(child: _folha()),
                    _grossurasEBorracha(),
                    _caixaDeLapis(),
                  ],
                )
              // Telemóvel deitado: ferramentas ao lado da folha.
              : Column(
                  children: [
                    _barraDeCima(),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(child: _folha()),
                          SizedBox(
                            width: 330, // largura da coluna das ferramentas
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  _grossurasEBorracha(deitado: true),
                                  _caixaDeLapis(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // BARRA DE CIMA: ← | nome do desenho | ↶ desfazer | OK ✓
  Widget _barraDeCima() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: roxo, size: 28),
          ),
          Expanded(
            child: Text(
              widget.desenho?.nome ?? 'Folha em branco',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: texto,
              ),
            ),
          ),
          // Botão desfazer (fica cinzento se não houver riscos).
          IconButton(
            onPressed: _tracos.isEmpty ? null : _desfazer,
            tooltip: 'Desfazer',
            icon: const Icon(Icons.undo_rounded, size: 28),
            color: roxo,
          ),
          const SizedBox(width: 6),
          // Botão "OK ✓" (verde).
          FilledButton(
            onPressed: _aPreparar ? null : _terminar,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF5DBB7A), // verde
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              'OK ✓',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  // A FOLHA BRANCA onde se pinta.
  Widget _folha() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Center(
        // 3 / 4 = a folha tem 3 de largura por 4 de altura (de pé).
        // ATENÇÃO: as molduras também usam 3 / 4; se mudares aqui,
        // muda também em molduras.dart.
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22), // cantos da folha
              border: Border.all(color: lilas, width: 3), // borda lilás
              // Sombra roxa clarinha por baixo da folha.
              boxShadow: [
                BoxShadow(
                  color: roxo.withValues(alpha: 0.15),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(19),
              child: RepaintBoundary(
                key: _chaveFolha,
                // Listener = "ouve" o dedo: quando toca, mexe e larga.
                child: Listener(
                  onPointerDown: _comecar,
                  onPointerMove: _mexer,
                  onPointerUp: _acabar,
                  onPointerCancel: _acabar,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _FolhaPainter(
                      tracos: _tracos,
                      contorno: widget.desenho?.contorno,
                      repintar: _repintar,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // OS BOTÕES DE GROSSURA (bolinhas) E A BORRACHA.
  Widget _grossurasEBorracha({bool deitado = false}) {
    // De pé: tudo numa linha. Deitado: pode passar para a linha
    // de baixo se não couber.
    Widget juntar(List<Widget> itens) =>
        deitado ? Wrap(runSpacing: 10, children: itens) : Row(children: itens);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 2),
      child: juntar([
        // Um botão redondo para cada grossura da lista "grossuras".
        for (final g in grossuras)
          GestureDetector(
            onTap: () => setState(() => _grossura = g),
            child: Container(
              width: 46, // tamanho do botão
              height: 46,
              margin: const EdgeInsets.only(right: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // Amarelo se for a grossura escolhida, branco se não.
                color: _grossura == g ? amarelo : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _grossura == g ? roxo : lilas,
                  width: _grossura == g ? 3 : 1.5,
                ),
              ),
              // A bolinha de dentro mostra o tamanho do risco,
              // pintada com a cor escolhida.
              child: Container(
                width: g * 0.9 + 4,
                height: g * 0.9 + 4,
                decoration: BoxDecoration(
                  color: _borracha ? texto : _cor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        if (!deitado) const Spacer(),
        // BOTÃO DA BORRACHA (fica rosa quando está escolhida).
        GestureDetector(
          onTap: () => setState(() => _borracha = true),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _borracha ? rosa : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _borracha ? roxo : lilas,
                width: _borracha ? 3 : 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 34,
                  height: 26,
                  child: CustomPaint(painter: _BorrachaPainter()),
                ),
                const SizedBox(width: 6),
                Text(
                  'Borracha',
                  style: TextStyle(
                    color: roxo,
                    fontWeight: _borracha ? FontWeight.w900 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  // A CAIXA AMARELA DOS LÁPIS (desliza para o lado).
  Widget _caixaDeLapis() {
    return Container(
      height: 112, // altura da caixa
      margin: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      decoration: BoxDecoration(
        color: amarelo, // cor da caixa
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: ListView.builder(
        controller: _rolarLapis,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _lapis.length + 1,
        itemBuilder: (context, i) {
          // O primeiro botão abre a paleta com muitas cores.
          if (i == 0) return _botaoMaisCores();
          final cor = _lapis[i - 1];
          final escolhido = !_borracha && cor == _cor;
          return GestureDetector(
            onTap: () => setState(() {
              _cor = cor;
              _borracha = false;
            }),
            // O lápis escolhido "salta" para cima: tem menos espaço
            // em cima (4) e mais em baixo (14) do que os outros (22 e 0).
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutBack, // efeito de "saltinho"
              padding: EdgeInsets.fromLTRB(
                5,
                escolhido ? 4 : 22,
                5,
                escolhido ? 14 : 0,
              ),
              child: SizedBox(
                width: 34, // largura de cada lápis
                child: CustomPaint(painter: _LapisPainter(cor)),
              ),
            ),
          );
        },
      ),
    );
  }

  // O BOTÃO "Mais cores": um círculo com as cores do arco-íris
  // e um "+" no meio. Abre a paleta (paleta_cores.dart).
  Widget _botaoMaisCores() {
    return GestureDetector(
      onTap: _abrirPaleta,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 8, 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                gradient: const SweepGradient(
                  colors: [
                    Color(0xFFFF6B6B),
                    Color(0xFFFFD43B),
                    Color(0xFF69DB7C),
                    Color(0xFF4DABF7),
                    Color(0xFFDA77F2),
                    Color(0xFFFF6B6B),
                  ],
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Mais cores',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: roxo,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Abre a paleta e, se a criança escolher uma cor, passa a usá-la.
  Future<void> _abrirPaleta() async {
    final cor = await mostrarPaletaCores(context, _cor);
    if (cor == null || !mounted) return;
    setState(() {
      // Uma cor nova vira um lápis novo no início da caixa.
      if (!_lapis.contains(cor)) _lapis.insert(0, cor);
      _cor = cor;
      _borracha = false;
    });
    // Desliza a caixa de lápis para o início, para se ver o novo.
    _rolarLapis.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }
}

// ==========================================
// DESENHAR A FOLHA
// ==========================================
// Um "CustomPainter" é uma classe que desenha à mão no ecrã
// (como numa tela), usando o "canvas".
// Este desenha: o fundo branco, depois os riscos da criança
// e, por cima de tudo, as linhas do desenho escolhido.

class _FolhaPainter extends CustomPainter {
  _FolhaPainter({
    required this.tracos,
    required this.contorno,
    required Listenable repintar,
  }) : super(repaint: repintar);

  final List<Traco> tracos;
  final Path? contorno;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(area, Paint()..color = Colors.white);

    // Os riscos ficam numa "camada" própria, para a
    // borracha só apagar a tinta e não as linhas.
    canvas.saveLayer(area, Paint());
    canvas.scale(size.width); // os riscos estão em proporção à largura
    for (final t in tracos) {
      final tinta = Paint()
        ..color = t.cor
        ..strokeWidth = t.largura
        ..strokeCap = StrokeCap
            .round // pontas redondas
        ..strokeJoin = StrokeJoin
            .round // curvas suaves
        // A borracha usa "clear" (apaga); o lápis pinta por cima.
        ..blendMode = t.borracha ? BlendMode.clear : BlendMode.srcOver;

      // Se a criança só tocou (sem arrastar), desenha uma bolinha.
      if (t.pontos.length == 1) {
        canvas.drawCircle(t.pontos.first, t.largura / 2, tinta);
        continue;
      }
      // Senão, liga todos os pontos com linhas.
      final caminho = Path()..moveTo(t.pontos.first.dx, t.pontos.first.dy);
      for (final p in t.pontos.skip(1)) {
        caminho.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(caminho, tinta..style = PaintingStyle.stroke);
    }
    canvas.restore();

    // Por fim, as linhas do desenho (se não for folha em branco).
    // A cor e a grossura destas linhas estão em desenhos.dart.
    if (contorno != null) {
      desenharContorno(canvas, size, contorno!);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ==========================================
// LÁPIS E BORRACHA (desenhados à mão)
// ==========================================
// Os lápis e a borracha não são imagens: são desenhados com
// código. Os tamanhos são em proporção (ex.: h * 0.28 = 28%
// da altura), para ficarem bem em qualquer tamanho.

// Desenha UM lápis da cor dada: corpo, bico de madeira e ponta.
class _LapisPainter extends CustomPainter {
  const _LapisPainter(this.cor);

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ponta = h * 0.28; // altura do bico (28% do lápis)
    const madeira = Color(0xFFF6D7A7); // cor da madeira do bico
    // Uma versão 25% mais escura da cor, para a sombra e o contorno.
    final escuro = Color.lerp(cor, Colors.black, 0.25)!;

    // corpo
    final corpo = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, ponta, w, h - ponta),
      bottomLeft: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
    );
    canvas.drawRRect(corpo, Paint()..color = cor);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.62, ponta, w * 0.38, h - ponta - 6),
      Paint()..color = escuro.withValues(alpha: 0.35),
    );

    // madeira afiada
    final bico = Path()
      ..moveTo(0, ponta)
      ..lineTo(w / 2, 0)
      ..lineTo(w, ponta)
      ..close();
    canvas.drawPath(bico, Paint()..color = madeira);

    // ponta colorida
    final mina = Path()
      ..moveTo(w * 0.32, ponta * 0.36)
      ..lineTo(w / 2, 0)
      ..lineTo(w * 0.68, ponta * 0.36)
      ..close();
    canvas.drawPath(mina, Paint()..color = cor);

    // contorno
    final linha = Paint()
      ..color = escuro
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(corpo, linha);
    canvas.drawPath(bico, linha);
  }

  @override
  bool shouldRepaint(covariant _LapisPainter oldDelegate) =>
      oldDelegate.cor != cor;
}

// Desenha a borracha: metade rosa, metade azul, inclinada.
class _BorrachaPainter extends CustomPainter {
  const _BorrachaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.4); // inclinação (0 = direita, sem inclinar)
    final w = size.width * 0.85;
    final h = size.height * 0.6;
    final rosaParte = RRect.fromRectAndCorners(
      Rect.fromLTWH(-w / 2, -h / 2, w * 0.55, h),
      topLeft: const Radius.circular(5),
      bottomLeft: const Radius.circular(5),
    );
    final azulParte = RRect.fromRectAndCorners(
      Rect.fromLTWH(-w / 2 + w * 0.55, -h / 2, w * 0.45, h),
      topRight: const Radius.circular(5),
      bottomRight: const Radius.circular(5),
    );
    // As duas cores da borracha (podes trocá-las).
    canvas.drawRRect(rosaParte, Paint()..color = const Color(0xFFFF8FAB));
    canvas.drawRRect(azulParte, Paint()..color = const Color(0xFF74C0FC));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w / 2, -h / 2, w, h),
        const Radius.circular(5),
      ),
      Paint()
        ..color = roxo
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
