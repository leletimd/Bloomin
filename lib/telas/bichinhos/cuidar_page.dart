import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../servicos/sons_bichinhos.dart';
import '../musica/pequenos_musicos_page.dart';
import '../../tema/cores.dart';
import 'bichinho_desenho.dart';
import 'cenarios.dart';
import 'estado_bichinhos.dart';
import 'loja_page.dart';
import 'precos.dart';
import 'roupas_desenho.dart';

// ==========================================
// A CASA DO BLOO E DA MIN
// ==========================================
// O jogo de cuidar. Quase sem palavras: tudo funciona com
// desenhos e ícones, para as crianças que ainda não leem.
//
// Em cima: as carinhas para escolher o Bloo ou a Min, as moedas
// e as 4 barras do bichinho escolhido:
//   🍽️ barriga   😊 felicidade   🫧 limpeza   ⚡ energia
//
// Em baixo há um botão para cada divisão da casa. Cada uma tem o
// seu cenário (desenhado em cenarios.dart):
//   🍽️ Cozinha  -> sentados à mesa; ARRASTA a comida até eles
//   🛁 Banho     -> ARRASTA o sabão por cima deles (espuma) e
//                  depois ARRASTA o chuveiro para tirar a espuma
//   🛋️ Sala      -> onde eles ficam; livros = jogos educativos,
//                  piano = jogos de música
//   🛏️ Quarto    -> botão da luz: apagada = a dormir (energia sobe)
//   👕 Roupeiro  -> o guarda-roupa de cada um; ARRASTA (ou toca)
//                  uma roupa para a vestir e escolhe a cor
//   🛒 Loja      -> comida, roupas e poções
//
// Toca num bichinho e ele salta para trás; passa o dedo por cima
// (festinhas) para lhe fazer um carinho ❤️.
//
// AS CARAS (números da folha da Letícia: Min e Bloo):
//   tranquilos 1 e 12 · com fome 27 e 23 · com sono 10 e 21
//   não felizes 30 e 20 · no banho 7 e 14
//   normal = 1 e 12; olhos de estrela 5 e 16 só ao comer e no fim do banho
//   A cara normal vem de reacaoDoMomento() em bichinho_desenho.dart.
//   Toque rápido -> saltam para trás com 29 e 25 (_tocarBichinho)
//   Alisar com o dedo -> carinho, 11 e 22, com corações (_alisar)
//
// SONS: servicos/sons_bichinhos.dart (toque, carinho, comer,
// sabão, chuveiro, vestir, luz...).
//
// ONDE MUDAR AS COISAS:
//   - Botões das divisões        -> lista _divisoes
//   - Tamanho e sítio dos bichinhos em cada divisão -> _cena()
//     (procura "colocar(")
//   - Desenho do sabão e do chuveiro -> _SabaoPainter, _ChuveiroPainter
//   - Números (preços, sono, banho) -> precos.dart

/// As divisões da casa.
enum Divisao { sala, cozinha, banho, quarto, roupeiro, loja }

// 🔘 Os botões de baixo: (divisão, ícone).
const List<(Divisao, String)> _divisoes = [
  (Divisao.sala, '🛋️'),
  (Divisao.cozinha, '🍽️'),
  (Divisao.banho, '🛁'),
  (Divisao.quarto, '🛏️'),
  (Divisao.roupeiro, '👕'),
  (Divisao.loja, '🛒'),
];

/// O que se arrasta no banho.
const String _sabao = 'sabão';
const String _chuveiro = 'chuveiro';

class CuidarPage extends StatefulWidget {
  const CuidarPage({super.key});

  @override
  State<CuidarPage> createState() => _CuidarPageState();
}

class _CuidarPageState extends State<CuidarPage> {
  final _estado = EstadoBichinhos.instancia;
  bool _pronto = false;
  Timer? _relogio;
  late Bichinho _escolhido = _estado.bloo;
  Divisao _divisao = Divisao.sala; // a casa abre na sala

  // Reação "rápida" de cada bichinho e o relógio que a apaga.
  final Map<String, Reacao> _reacaoRapida = {};
  final Map<String, Timer> _apagarReacao = {};

  // Contadores que fazem as animações recomeçar.
  final Map<String, int> _coracoes = {'bloo': 0, 'min': 0};
  final Map<String, int> _saltos = {'bloo': 0, 'min': 0};
  final Map<String, int> _recuos = {'bloo': 0, 'min': 0}; // salto para trás

  // Carinho a alisar: quanto o dedo já andou por cima do bichinho.
  final Map<String, double> _alisado = {'bloo': 0, 'min': 0};

  // Banho: quanta espuma tem cada um (0 até esfregadelasBanho)
  // e se já chegou a ter espuma suficiente para o banho contar.
  final Map<String, int> _espuma = {'bloo': 0, 'min': 0};
  final Map<String, bool> _ensaboado = {'bloo': false, 'min': false};

  // No roupeiro: a roupa a que se está a escolher a cor.
  Roupa? _roupaDaCor;

  @override
  void initState() {
    super.initState();
    _estado.carregar().then((_) {
      if (!mounted) return;
      setState(() {
        _pronto = true;
        // Se ficaram a dormir, a casa abre no quarto.
        if (_estado.aDormir) _divisao = Divisao.quarto;
      });
    });
    SonsBichinhos.instancia.carregar();
    // De 5 em 5 segundos as barras mudam um bocadinho.
    _relogio = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _estado.atualizarTempo(),
    );
  }

  // Carrega já as caras, para mudarem sem piscar.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final quem in ['bloo', 'min']) {
      for (final r in encaixes[quem]!.keys) {
        precacheImage(AssetImage(imagemReacao(quem, r)), context);
      }
    }
  }

  @override
  void dispose() {
    _relogio?.cancel();
    for (final t in _apagarReacao.values) {
      t.cancel();
    }
    super.dispose();
  }

  // ---------- AJUDANTES ----------

  /// Mostra uma reação durante uns segundos e depois volta à
  /// cara normal.
  void _reagir(Bichinho b, Reacao r) {
    _apagarReacao[b.id]?.cancel();
    setState(() => _reacaoRapida[b.id] = r);
    _apagarReacao[b.id] = Timer(Duration(seconds: segundosReacao), () {
      if (mounted) setState(() => _reacaoRapida.remove(b.id));
    });
  }

  Reacao _reacaoDe(Bichinho b) {
    if (_estado.aDormir) return Reacao.sono;
    final rapida = _reacaoRapida[b.id];
    if (rapida != null) return rapida;
    // No banho: 7 e 14.
    if (_divisao == Divisao.banho) return Reacao.lavar;
    return reacaoDoMomento(
      barriga: b.barriga,
      felicidade: b.felicidade,
      energia: b.energia,
      limpeza: b.limpeza,
      aDormir: false,
    );
  }

  void _irPara(Divisao d) {
    // Ao sair do quarto, acordam.
    if (_divisao == Divisao.quarto && d != Divisao.quarto && _estado.aDormir) {
      _estado.mudarSono(false);
    }
    setState(() {
      _divisao = d;
      _roupaDaCor = null;
    });
  }

  // ---------- AÇÕES ----------

  // Tocar (um toque rápido): salta para trás, de olhos fechados.
  void _tocarBichinho(Bichinho b) {
    setState(() => _escolhido = b);
    if (_estado.aDormir) return; // a dormir: não se acorda
    SonsBichinhos.instancia.tocar(Efeito.toque);
    setState(() => _recuos[b.id] = _recuos[b.id]! + 1);
    _reagir(b, Reacao.banho);
  }

  // Alisar (passar o dedo por cima): carinho com coração.
  void _alisar(Bichinho b, double distancia) {
    if (_estado.aDormir) return;
    final antes = _alisado[b.id]!;
    final agora = antes + distancia;
    _alisado[b.id] = agora;
    // 📏 A cada 120 píxeis de "festinha" sai um coração e um som.
    if (agora ~/ 120 > antes ~/ 120) {
      _estado.carinho(b); // a felicidade só sobe de tantos em tantos segundos
      SonsBichinhos.instancia.tocar(
        Efeito.carinho,
        espera: const Duration(milliseconds: 700),
      );
      setState(() {
        _escolhido = b;
        _coracoes[b.id] = _coracoes[b.id]! + 1;
      });
    }
    if (_reacaoRapida[b.id] != Reacao.carinho) _reagir(b, Reacao.carinho);
    // Enquanto se faz festinhas, a cara do carinho não desaparece.
    _apagarReacao[b.id]?.cancel();
    _apagarReacao[b.id] = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _reacaoRapida.remove(b.id));
    });
  }

  void _darComida(Bichinho b, Comida c) {
    setState(() => _escolhido = b);
    if (b.barriga >= barrigaCheia) return; // cheio: a comida não se gasta
    if (_estado.alimentar(b, c)) {
      SonsBichinhos.instancia.tocar(Efeito.comer);
      setState(() => _saltos[b.id] = _saltos[b.id]! + 1);
      _reagir(b, Reacao.bem);
    }
  }

  void _esfregar(Bichinho b) {
    final antes = _espuma[b.id]!;
    if (antes >= esfregadelasBanho) return;
    SonsBichinhos.instancia.tocar(
      Efeito.sabao,
      espera: const Duration(milliseconds: 140),
    );
    setState(() {
      _espuma[b.id] = antes + 1;
      if (antes + 1 >= esfregadelasBanho ~/ 2) _ensaboado[b.id] = true;
    });
  }

  void _enxaguar(Bichinho b) {
    SonsBichinhos.instancia.tocar(
      Efeito.chuveiro,
      espera: const Duration(milliseconds: 650),
    );
    final antes = _espuma[b.id]!;
    if (antes <= 0) return;
    setState(() => _espuma[b.id] = max(0, antes - 2));
    if (_espuma[b.id] == 0 && _ensaboado[b.id]!) {
      _ensaboado[b.id] = false;
      _estado.tomarBanho(b);
      SonsBichinhos.instancia.tocar(Efeito.estrelas);
      setState(() => _saltos[b.id] = _saltos[b.id]! + 1);
      _reagir(b, Reacao.bem);
    }
  }

  void _vestir(Bichinho b, Roupa r) {
    final despir = b.vestido[r.sitio] == r.id;
    _estado.vestirOuDespir(b, r);
    SonsBichinhos.instancia.tocar(Efeito.vestir);
    setState(() {
      _roupaDaCor = despir ? null : r;
      if (!despir) _saltos[b.id] = _saltos[b.id]! + 1;
    });
  }

  void _vestirArrastado(Bichinho b, Roupa r) {
    if (!b.roupeiro.contains(r.id)) return; // a roupa é do outro
    if (b.vestido[r.sitio] == r.id) return; // já a tem vestida
    _vestir(b, r);
  }

  // ---------- O ECRÃ ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creme,
      body: SafeArea(
        child: !_pronto
            ? const Center(child: CircularProgressIndicator(color: lilas))
            : ListenableBuilder(
                listenable: _estado,
                builder: (context, _) => Column(
                  children: [
                    _cabecalho(),
                    _barras(),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: LayoutBuilder(
                            builder: (context, caixa) => _cena(caixa.biggest),
                          ),
                        ),
                      ),
                    ),
                    _botoesDivisoes(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _cabecalho() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 12, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: roxo, size: 30),
          ),
          for (final b in _estado.bichinhos) ...[
            _carinha(b),
            const SizedBox(width: 8),
          ],
          const Spacer(),
          _ContadorMoedas(moedas: _estado.moedas),
        ],
      ),
    );
  }

  // A carinha para escolher o bichinho (sem o nome escrito).
  Widget _carinha(Bichinho b) {
    final escolhido = b == _escolhido;
    return GestureDetector(
      onTap: () => setState(() {
        _escolhido = b;
        _roupaDaCor = null;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: escolhido ? lilas : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: escolhido ? roxo : Colors.transparent,
            width: 2,
          ),
        ),
        child: ImagemBichinho(b.id, Reacao.feliz, tamanho: 44),
      ),
    );
  }

  // As 4 barras do bichinho escolhido (cores em precos.dart).
  Widget _barras() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: Row(
        children: [
          for (final barra in Barra.values)
            _Barra(
              emoji: aspetoBarra[barra]!.$1,
              cor: aspetoBarra[barra]!.$2,
              valor: _estado.valorDe(_escolhido, barra),
            ),
        ],
      ),
    );
  }

  Widget _botoesDivisoes() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
      child: Row(
        children: [
          for (final (d, icone) in _divisoes)
            Expanded(
              child: GestureDetector(
                onTap: () => _irPara(d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: d == _divisao ? lilas : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    icone,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// O cenário da divisão escolhida, com os bichinhos lá dentro.
  Widget _cena(Size s) {
    final l = s.width, a = s.height;
    // 📏 Tamanho normal dos bichinhos.
    final t = min(l * 0.52, a * 0.56);

    // Põe um bichinho com o centro em "x" e o fundo da imagem em "baixo".
    Widget colocar(Bichinho b, double x, double baixo, double tamanho) =>
        Positioned(
          left: x - tamanho / 2,
          top: baixo - tamanho,
          child: _bichinhoNaCena(b, tamanho),
        );

    switch (_divisao) {
      case Divisao.sala:
        // 📏 Na sala ficam mais pequenos, para se verem os livros e o piano.
        final pequeno = t * 0.72;
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: SalaPainter())),
            // 📚 Livros -> jogos educativos
            Positioned(
              left: l * 0.05,
              top: a * 0.24,
              width: l * 0.24,
              height: a * 0.3,
              child: _tocavel(LivrosPainter(), _abrirJogosEducativos),
            ),
            // 🎹 Piano -> jogos de música
            Positioned(
              right: l * 0.04,
              top: a * 0.22,
              width: l * 0.32,
              height: a * 0.34,
              child: _tocavel(PianoPainter(), _abrirMusica),
            ),
            colocar(_estado.bloo, l * 0.34, a * 0.97, pequeno),
            colocar(_estado.min, l * 0.66, a * 0.97, pequeno),
          ],
        );
      case Divisao.cozinha:
        final baixo = a * alturaMesa + t * 0.3; // sentados à mesa
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: CozinhaPainter())),
            colocar(_estado.bloo, l * 0.3, baixo, t),
            colocar(_estado.min, l * 0.7, baixo, t),
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: MesaPainter())),
            ),
            Positioned(left: 0, right: 0, bottom: 0, child: _tabuleiroComida()),
          ],
        );
      case Divisao.banho:
        final baixo = a * alturaBanheira + t * 0.24; // dentro da banheira
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: BanhoPainter())),
            colocar(_estado.bloo, l * 0.31, baixo, t),
            colocar(_estado.min, l * 0.69, baixo, t),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: BanheiraPainter()),
              ),
            ),
            Positioned(left: 0, right: 0, bottom: 0, child: _tabuleiroBanho()),
          ],
        );
      case Divisao.quarto:
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: QuartoPainter(noite: _estado.aDormir),
              ),
            ),
            colocar(_estado.bloo, l * 0.3, a * 0.96, t),
            colocar(_estado.min, l * 0.7, a * 0.96, t),
            Positioned(top: 12, left: 12, child: _botaoLuz()),
          ],
        );
      case Divisao.roupeiro:
        final grande = min(l * 0.72, a * 0.66);
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: RoupeiroPainter())),
            colocar(_escolhido, l * 0.5, a * 0.84, grande),
            if (_roupaDaCor case final r?
                when _escolhido.vestido[r.sitio] == r.id)
              Positioned(right: 10, top: 0, bottom: 112, child: _cores(r)),
            Positioned(left: 0, right: 0, bottom: 0, child: _tabuleiroRoupas()),
          ],
        );
      case Divisao.loja:
        return Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: LojaPainter())),
            Positioned.fill(top: 56, child: LojaConteudo(paraQuem: _escolhido)),
          ],
        );
    }
  }

  /// Um desenho em que se pode tocar (encolhe um bocadinho ao tocar).
  Widget _tocavel(CustomPainter desenho, VoidCallback aoTocar) {
    return _Botao(
      aoTocar: aoTocar,
      child: CustomPaint(painter: desenho),
    );
  }

  void _abrirMusica() {
    SonsBichinhos.instancia.tocar(Efeito.estrelas);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PequenosMusicosPage()),
    );
  }

  // Os jogos educativos ainda não existem (o cartão "Hora de brincar"
  // do menu também diz que estão a caminho). Quando existirem,
  // troca a mensagem por um Navigator.push para o ecrã deles.
  void _abrirJogosEducativos() {
    SonsBichinhos.instancia.tocar(Efeito.estrelas);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('🧩 Os jogos educativos estão a caminho!'),
        ),
      );
  }

  /// Um bichinho no cenário: aceita comida, sabão, chuveiro e
  /// roupas arrastadas para cima dele, e carinhos.
  Widget _bichinhoNaCena(Bichinho b, double tamanho) {
    return DragTarget<Object>(
      onWillAcceptWithDetails: (d) =>
          d.data is Comida ||
          d.data is Roupa ||
          d.data == _sabao ||
          d.data == _chuveiro,
      onAcceptWithDetails: (d) {
        final coisa = d.data;
        if (coisa is Comida) _darComida(b, coisa);
        if (coisa is Roupa) _vestirArrastado(b, coisa);
      },
      onMove: (d) {
        if (d.data == _sabao) _esfregar(b);
        if (d.data == _chuveiro) _enxaguar(b);
      },
      builder: (context, aChegar, recusados) => GestureDetector(
        onTap: () => _tocarBichinho(b),
        // Passar o dedo por cima = festinhas.
        onPanUpdate: (d) => _alisar(b, d.delta.distance),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            _Salto(
              vezes: _saltos[b.id]!,
              child: _Recuo(
                vezes: _recuos[b.id]!,
                child: AnimatedScale(
                  // Fica um bocadinho maior quando a coisa está por cima.
                  scale: aChegar.isNotEmpty ? 1.06 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: BichinhoDesenho(
                    aspeto: aspetoDe(b.id),
                    reacao: _reacaoDe(b),
                    vestido: b.vestido,
                    cores: b.cores,
                    tamanho: tamanho,
                    sujo: b.limpeza < limiteSujo,
                    espuma: _espuma[b.id]! / esfregadelasBanho,
                  ),
                ),
              ),
            ),
            if (_coracoes[b.id]! > 0)
              _CoracaoAVoar(key: ValueKey(_coracoes[b.id])),
          ],
        ),
      ),
    );
  }

  // ---------- PEÇAS DE CADA DIVISÃO ----------

  // Faixa branca em baixo do cenário, com as coisas para arrastar.
  Widget _tabuleiro(List<Widget> filhos, {bool vazio = false}) {
    return Container(
      height: 96,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
      ),
      child: vazio
          // Nada para mostrar: um botão que leva à loja.
          ? Center(
              child: GestureDetector(
                onTap: () => _irPara(Divisao.loja),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: amarelo,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('➜ 🛒', style: TextStyle(fontSize: 34)),
                ),
              ),
            )
          : ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: filhos,
            ),
    );
  }

  Widget _tabuleiroComida() {
    final temComida = [
      for (final c in comidas)
        if ((_estado.despensa[c.id] ?? 0) > 0) c,
    ];
    return _tabuleiro(vazio: temComida.isEmpty, [
      for (final c in temComida)
        _Arrastavel(
          dados: c,
          feedback: Text(c.emoji, style: const TextStyle(fontSize: 60)),
          child: _Item(
            desenho: Text(c.emoji, style: const TextStyle(fontSize: 40)),
            numero: _estado.despensa[c.id],
          ),
        ),
    ]);
  }

  Widget _tabuleiroBanho() {
    return Container(
      height: 96,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Arrastavel(
            dados: _sabao,
            feedback: const SizedBox(
              width: 80,
              height: 56,
              child: CustomPaint(painter: _SabaoPainter()),
            ),
            child: const _Item(
              desenho: SizedBox(
                width: 58,
                height: 40,
                child: CustomPaint(painter: _SabaoPainter()),
              ),
            ),
          ),
          const SizedBox(width: 18),
          const _Arrastavel(
            dados: _chuveiro,
            // O chuveiro fica por cima do dedo e a água cai até ao dedo.
            deslocar: Offset(-44, -170),
            feedback: _ChuveiroComAgua(),
            child: _Item(
              desenho: SizedBox(
                width: 56,
                height: 56,
                child: CustomPaint(painter: _ChuveiroPainter(0, agua: false)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _botaoLuz() {
    final dormir = _estado.aDormir;
    return GestureDetector(
      onTap: () {
        SonsBichinhos.instancia.tocar(Efeito.luz);
        _estado.mudarSono(!dormir);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: dormir ? amarelo : roxo,
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8)],
        ),
        child: Center(
          child: Text(
            dormir ? '☀️' : '🌙',
            style: const TextStyle(fontSize: 36),
          ),
        ),
      ),
    );
  }

  Widget _tabuleiroRoupas() {
    final b = _escolhido;
    final minhas = [
      for (final r in roupas)
        if (b.roupeiro.contains(r.id)) r,
    ];
    return _tabuleiro(vazio: minhas.isEmpty, [
      for (final r in minhas)
        GestureDetector(
          onTap: () => _vestir(b, r),
          child: _Arrastavel(
            dados: r,
            feedback: DesenhoRoupa(
              roupa: r,
              cor: _estado.corDe(b, r),
              tamanho: 80,
            ),
            child: _Item(
              desenho: DesenhoRoupa(
                roupa: r,
                cor: _estado.corDe(b, r),
                tamanho: 62,
              ),
              escolhido: b.vestido[r.sitio] == r.id,
            ),
          ),
        ),
    ]);
  }

  // As bolinhas de cor da roupa que acabou de ser vestida.
  Widget _cores(Roupa r) {
    final b = _escolhido;
    final atual = b.cores[r.id] ?? 0;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < r.cores.length; i++)
              GestureDetector(
                onTap: () => _estado.mudarCor(b, r, i),
                child: Container(
                  width: 38,
                  height: 38,
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    color: r.cores[i],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i == atual ? roxo : const Color(0x22000000),
                      width: i == atual ? 4 : 2,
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

// ------------------------------------------
// PEÇAS PEQUENAS DO ECRÃ
// ------------------------------------------

/// As moedas que a criança tem (🪙 500).
class _ContadorMoedas extends StatelessWidget {
  final int moedas;
  const _ContadorMoedas({required this.moedas});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: amarelo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '🪙 $moedas',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: roxo,
        ),
      ),
    );
  }
}

/// Uma barra de 0 a 100 com um emoji à esquerda.
class _Barra extends StatelessWidget {
  final String emoji;
  final double valor;
  final Color cor;
  const _Barra({required this.emoji, required this.valor, required this.cor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 3),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: valor / 100),
                  duration: const Duration(milliseconds: 500),
                  builder: (context, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 12,
                    color: cor,
                    backgroundColor: Colors.white,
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

/// Uma caixinha do tabuleiro (comida, sabão, roupa, chuveiro).
class _Item extends StatelessWidget {
  final Widget desenho;
  final int? numero; // quantas há (comida)
  final bool escolhido; // roupa vestida
  const _Item({required this.desenho, this.numero, this.escolhido = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
      decoration: BoxDecoration(
        color: escolhido ? lilas.withValues(alpha: 0.35) : creme,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: escolhido ? lilas : Colors.transparent,
          width: 3,
        ),
      ),
      child: Stack(
        children: [
          Center(child: desenho),
          if (numero != null)
            Positioned(
              right: 4,
              top: 2,
              child: Text(
                '$numero',
                style: const TextStyle(
                  color: roxo,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Uma coisa que se pode arrastar com o dedo até ao bichinho.
class _Arrastavel extends StatelessWidget {
  final Object dados; // a comida, a roupa, o sabão ou o chuveiro
  final Widget feedback; // o que aparece debaixo do dedo
  final Widget child;
  // Onde fica o desenho em relação ao dedo (por defeito, centrado).
  final Offset? deslocar;
  const _Arrastavel({
    required this.dados,
    required this.feedback,
    required this.child,
    this.deslocar,
  });

  @override
  Widget build(BuildContext context) {
    return Draggable<Object>(
      data: dados,
      // O ponto que conta é a ponta do dedo.
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        color: Colors.transparent,
        child: deslocar != null
            ? Transform.translate(offset: deslocar!, child: feedback)
            : FractionalTranslation(
                translation: const Offset(-0.5, -0.5),
                child: feedback,
              ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: child),
      child: child,
    );
  }
}

/// Faz o bichinho dar um saltinho sempre que "vezes" muda.
class _Salto extends StatelessWidget {
  final int vezes;
  final Widget child;
  const _Salto({required this.vezes, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(vezes),
      tween: Tween(begin: vezes == 0 ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (context, t, filho) {
        // Sobe e desce uma vez (como um arco).
        final altura = -24 * (1 - (2 * t - 1) * (2 * t - 1));
        return Transform.translate(offset: Offset(0, altura), child: filho);
      },
      child: child,
    );
  }
}

/// Quando se toca no bichinho: salta para trás (fica mais pequeno
/// e mais alto, como se fosse para o fundo) e volta.
class _Recuo extends StatelessWidget {
  final int vezes;
  final Widget child;
  const _Recuo({required this.vezes, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(vezes),
      tween: Tween(begin: vezes == 0 ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOut,
      builder: (context, t, filho) {
        final arco = sin(pi * t); // 0 -> 1 -> 0
        return Transform.translate(
          offset: Offset(0, -34 * arco),
          child: Transform.scale(scale: 1 - 0.2 * arco, child: filho),
        );
      },
      child: child,
    );
  }
}

/// Um coração que sobe e desaparece (o carinho).
class _CoracaoAVoar extends StatelessWidget {
  const _CoracaoAVoar({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        builder: (context, t, _) => Transform.translate(
          offset: Offset(0, -40 - 50 * t),
          child: Opacity(
            opacity: 1 - t,
            child: Transform.scale(
              scale: 0.8 + 0.6 * t,
              child: const Text('❤️', style: TextStyle(fontSize: 34)),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------
// O SABÃO E O CHUVEIRO
// ------------------------------------------

/// Um sabonete cor-de-rosa com bolhinhas.
/// 🎨 Cor do sabão: Color(0xFFFF9EC4)
class _SabaoPainter extends CustomPainter {
  const _SabaoPainter();

  @override
  void paint(Canvas c, Size s) {
    final l = s.width, a = s.height;
    final corpo = RRect.fromRectAndRadius(
      Rect.fromLTWH(l * 0.06, a * 0.3, l * 0.88, a * 0.62),
      Radius.circular(a * 0.28),
    );
    c.drawRRect(corpo, Paint()..color = const Color(0xFFFF9EC4));
    c.drawRRect(
      corpo,
      Paint()
        ..color = const Color(0xFFE0679B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(l * 0.2, a * 0.42, l * 0.35, a * 0.12),
        Radius.circular(a * 0.06),
      ),
      Paint()..color = const Color(0x99FFFFFF),
    );
    final bolha = Paint()..color = const Color(0xEEFFFFFF);
    final aro = Paint()
      ..color = const Color(0xFF9FD3F5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final (x, y, r) in [
      (0.3, 0.22, 0.12),
      (0.55, 0.12, 0.09),
      (0.75, 0.25, 0.11),
    ]) {
      c.drawCircle(Offset(l * x, a * y), a * r, bolha);
      c.drawCircle(Offset(l * x, a * y), a * r, aro);
    }
  }

  @override
  bool shouldRepaint(_SabaoPainter antigo) => false;
}

/// O chuveiro com a água sempre a cair (o que se vê ao arrastar).
class _ChuveiroComAgua extends StatefulWidget {
  const _ChuveiroComAgua();

  @override
  State<_ChuveiroComAgua> createState() => _ChuveiroComAguaState();
}

class _ChuveiroComAguaState extends State<_ChuveiroComAgua>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) => SizedBox(
        width: 88,
        height: 175,
        child: CustomPaint(painter: _ChuveiroPainter(_anim.value, agua: true)),
      ),
    );
  }
}

/// O chuveiro (cabeça redonda e cabo). Com "agua", desenha a água a
/// cair por baixo, até ao fundo do quadrado.
/// 🎨 Cor do chuveiro: Color(0xFFB8C2D1)
class _ChuveiroPainter extends CustomPainter {
  final double fase; // 0 a 1, faz as gotas descer
  final bool agua;
  const _ChuveiroPainter(this.fase, {required this.agua});

  @override
  void paint(Canvas c, Size s) {
    final l = s.width;
    final lado = agua ? l : s.height; // a cabeça ocupa a parte de cima
    final centro = Offset(l / 2, lado * 0.42);
    final r = lado * 0.3;
    // cabo
    c.drawLine(
      centro + Offset(r * 0.6, -r * 0.6),
      centro + Offset(r * 1.5, -r * 1.3),
      Paint()
        ..color = const Color(0xFF9AA3B2)
        ..strokeWidth = r * 0.45
        ..strokeCap = StrokeCap.round,
    );
    // cabeça
    c.drawCircle(centro, r, Paint()..color = const Color(0xFFB8C2D1));
    c.drawCircle(
      centro,
      r,
      Paint()
        ..color = const Color(0xFF7D8796)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    // buraquinhos
    final buraco = Paint()..color = const Color(0xFF6E7B8C);
    for (var i = -1; i <= 1; i++) {
      for (var j = -1; j <= 1; j++) {
        c.drawCircle(
          centro + Offset(i * r * 0.42, j * r * 0.42),
          r * 0.08,
          buraco,
        );
      }
    }
    if (!agua) return;
    // água a cair
    final gota = Paint()
      ..color = const Color(0xCC6EC6F0)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final inicio = centro.dy + r;
    final comprimento = s.height - inicio;
    for (var i = 0; i < 7; i++) {
      final x = centro.dx + (i - 3) * r * 0.28;
      for (var k = 0; k < 3; k++) {
        final y = inicio + ((fase + k / 3 + i * 0.13) % 1) * comprimento;
        c.drawLine(Offset(x, y), Offset(x, min(y + 14, s.height)), gota);
      }
    }
  }

  @override
  bool shouldRepaint(_ChuveiroPainter antigo) =>
      antigo.fase != fase || antigo.agua != agua;
}

/// Algo em que se toca: encolhe um bocadinho enquanto o dedo está em cima.
class _Botao extends StatefulWidget {
  final VoidCallback aoTocar;
  final Widget child;
  const _Botao({required this.aoTocar, required this.child});

  @override
  State<_Botao> createState() => _BotaoState();
}

class _BotaoState extends State<_Botao> {
  bool _carregado = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _carregado = true),
      onTapCancel: () => setState(() => _carregado = false),
      onTapUp: (_) => setState(() => _carregado = false),
      onTap: widget.aoTocar,
      child: AnimatedScale(
        scale: _carregado ? 0.92 : 1,
        duration: const Duration(milliseconds: 100),
        child: widget.child,
      ),
    );
  }
}
