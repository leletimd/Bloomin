import 'package:flutter/material.dart';

import '../../componentes/celebracao.dart';
import '../../servicos/sons_musica.dart';
import '../../tema/cores.dart';
import '../bichinhos/bichinho_desenho.dart';
import '../bichinhos/estado_bichinhos.dart';
import '../bichinhos/precos.dart';
import 'componentes_musica.dart';

// ==========================================
// PIANO
// ==========================================
// Este ecrã mostra um piano com:
//  - 8 teclas brancas (Dó, Ré, Mi, Fá, Sol, Lá, Si, Dó);
//  - 5 teclas pretas (os "sustenidos", entre as brancas).
// Cada tecla branca tem a sua cor.
//
// Há também o modo "aprender música": a criança escolhe uma
// música lá em cima e uma estrelinha ⭐ mostra qual é a próxima
// tecla a tocar. Quando acaba, aparece "Muito bem! 🎉".
//
// 📌 COMO MUDAR AS COISAS MAIS COMUNS:
//  - Cores das teclas brancas  → lista _coresBrancas (mais abaixo)
//  - Cor das teclas pretas     → classe _TeclaPreta (procura "roxo")
//  - Nomes das notas           → lista _nomesBrancas
//  - Músicas do modo aprender  → lista _musicas
//  - Frases do ecrã            → procura o texto entre aspas,
//                                ex.: 'Carrega nas teclas...'

// ------------------------------------------
// AS NOTAS
// ------------------------------------------
// Os computadores dão um número a cada nota (chama-se "número MIDI").
// O Dó do meio do piano é o 60. Cada tecla a seguir (branca ou
// preta) soma 1. Para ser mais fácil escrever as músicas, demos
// um nome a cada número:
const nDo = 60; // Dó
const nDoS = 61; // Dó# (tecla preta)
const nRe = 62; // Ré
const nReS = 63; // Ré# (tecla preta)
const nMi = 64; // Mi
const nFa = 65; // Fá
const nFaS = 66; // Fá# (tecla preta)
const nSol = 67; // Sol
const nSolS = 68; // Sol# (tecla preta)
const nLa = 69; // Lá
const nSiB = 70; // Si bemol (tecla preta, a última)
const nSi = 71; // Si
const nDoAgudo = 72; // Dó agudo (a última tecla branca)

// As teclas brancas, da esquerda para a direita.
const _teclasBrancas = [nDo, nRe, nMi, nFa, nSol, nLa, nSi, nDoAgudo];

// 🔤 O que está escrito em cada tecla branca (mesma ordem).
const _nomesBrancas = ['Dó', 'Ré', 'Mi', 'Fá', 'Sol', 'Lá', 'Si', 'Dó'];

// 🎨 A cor de cada tecla branca (mesma ordem).
// As cores escrevem-se assim: Color(0xFF + código da cor).
// Por exemplo, FF9AA2 é um vermelho suave. Podes procurar
// "color picker" na internet para descobrir outros códigos.
const _coresBrancas = [
  Color(0xFFFF9AA2), // Dó  - vermelho suave
  Color(0xFFFFC48C), // Ré  - laranja
  Color(0xFFFFE4A5), // Mi  - amarelo
  Color(0xFFB5EAD7), // Fá  - verde
  Color(0xFF9AD0F5), // Sol - azul
  Color(0xFFB8B5FF), // Lá  - anil
  Color(0xFFE0B0FF), // Si  - violeta
  Color(0xFFFF9AA2), // Dó agudo - vermelho outra vez
];

// As teclas pretas: cada nota e o número da tecla branca que
// fica à esquerda dela (0 = Dó, 1 = Ré, 3 = Fá, 4 = Sol, 5 = Lá).
// Isto serve para saber onde desenhar cada tecla preta.
const _teclasPretas = {nDoS: 0, nReS: 1, nFaS: 3, nSolS: 4, nSiB: 5};

// ------------------------------------------
// AS MÚSICAS DO MODO APRENDER
// ------------------------------------------
// Uma música é só um nome e uma lista de notas, pela ordem.
class _Musica {
  final String nome;
  final List<int> notas;
  const _Musica(this.nome, this.notas);
}

// 🎵 PARA ACRESCENTAR UMA MÚSICA: copia um dos blocos _Musica(...)
// abaixo, muda o nome e escreve as notas pela ordem.
// Só podes usar as notas que existem neste piano (nDo até nDoAgudo).
// Cada linha é uma "frase" da música, para ser mais fácil de ler.
const _musicas = [
  _Musica('⭐ Brilha, brilha, estrelinha', [
    nDo, nDo, nSol, nSol, nLa, nLa, nSol, //
    nFa, nFa, nMi, nMi, nRe, nRe, nDo,
    nSol, nSol, nFa, nFa, nMi, nMi, nRe,
    nSol, nSol, nFa, nFa, nMi, nMi, nRe,
    nDo, nDo, nSol, nSol, nLa, nLa, nSol,
    nFa, nFa, nMi, nMi, nRe, nRe, nDo,
  ]),
  _Musica('🎂 Parabéns a você', [
    nDo, nDo, nRe, nDo, nFa, nMi, //
    nDo, nDo, nRe, nDo, nSol, nFa,
    nDo, nDo, nDoAgudo, nLa, nFa, nMi, nRe,
    nSiB, nSiB, nLa, nFa, nSol, nFa,
  ]),
  _Musica('🐑 A Maria tinha um cordeirinho', [
    nMi, nRe, nDo, nRe, nMi, nMi, nMi, //
    nRe, nRe, nRe, nMi, nSol, nSol,
    nMi, nRe, nDo, nRe, nMi, nMi, nMi,
    nMi, nRe, nRe, nMi, nRe, nDo,
  ]),
  _Musica('🐮 O velho MacDonald', [
    nFa, nFa, nFa, nDo, nRe, nRe, nDo, //
    nLa, nLa, nSol, nSol, nFa,
    nDo, nFa, nFa, nFa, nDo, nRe, nRe, nDo,
    nLa, nLa, nSol, nSol, nFa,
  ]),
  _Musica('🎻 Hino da Alegria', [
    nMi, nMi, nFa, nSol, nSol, nFa, nMi, nRe, //
    nDo, nDo, nRe, nMi, nMi, nRe, nRe,
    nMi, nMi, nFa, nSol, nSol, nFa, nMi, nRe,
    nDo, nDo, nRe, nMi, nRe, nDo, nDo,
  ]),
  _Musica('🔔 Jingle Bells', [
    nMi, nMi, nMi, nMi, nMi, nMi, //
    nMi, nSol, nDo, nRe, nMi,
    nFa, nFa, nFa, nFa, nFa, nMi, nMi, nMi, nMi,
    nRe, nRe, nMi, nRe, nSol,
    nMi, nMi, nMi, nMi, nMi, nMi,
    nMi, nSol, nDo, nRe, nMi,
    nFa, nFa, nFa, nFa, nFa, nMi, nMi, nMi,
    nSol, nSol, nFa, nRe, nDo,
  ]),
];

class PianoPage extends StatefulWidget {
  const PianoPage({super.key});

  @override
  State<PianoPage> createState() => _PianoPageState();
}

class _PianoPageState extends State<PianoPage> {
  final Map<int, Som> _sons = {};
  bool _pronto = false;

  // Teclas que estão a ser carregadas neste momento (para as pintar).
  final Map<int, int> _dedosPorTecla = {};

  // Modo aprender: que música e em que nota vamos.
  _Musica? _musica; // null = "Tocar livre" (sem música escolhida)
  int _passo = 0; // em que nota da música vamos (0 = a primeira)

  // initState corre UMA vez, quando o ecrã abre.
  @override
  void initState() {
    super.initState();
    _prepararSons();
    // Lê já as moedas do Bloo e da Min, para saber no fim se
    // hoje ainda se ganham moedas com as músicas.
    EstadoBichinhos.instancia.carregar();
  }

  // Cria o som de cada tecla (ver lib/servicos/sons_musica.dart).
  // Enquanto isto não acaba, aparece "A afinar o instrumento...".
  Future<void> _prepararSons() async {
    final notas = {..._teclasBrancas, ..._teclasPretas.keys};
    await Future.wait(
      notas.map((nota) async {
        _sons[nota] = await Som.carregar(
          'piano_$nota',
          () => Sintetizador.piano(frequenciaDaNota(nota)),
        );
      }),
    );
    if (mounted) setState(() => _pronto = true);
  }

  // dispose corre quando se sai do ecrã: desligamos os sons
  // para não gastarem memória do telemóvel.
  @override
  void dispose() {
    for (final som in _sons.values) {
      som.libertar();
    }
    super.dispose();
  }

  // A nota que a estrelinha deve mostrar (ou null se não há música).
  int? get _notaEsperada => _musica == null ? null : _musica!.notas[_passo];

  // Corre quando um dedo TOCA numa tecla.
  void _carregar(int nota) {
    _sons[nota]?.tocar();
    setState(() {
      _dedosPorTecla[nota] = (_dedosPorTecla[nota] ?? 0) + 1;
      if (_musica != null && nota == _notaEsperada) {
        _passo++;
        if (_passo >= _musica!.notas.length) {
          _passo = 0;
          _parabens();
        }
      }
    });
  }

  // Corre quando o dedo SAI da tecla (a tecla volta a ficar branca).
  void _largar(int nota) {
    setState(() {
      final dedos = (_dedosPorTecla[nota] ?? 1) - 1;
      if (dedos <= 0) {
        _dedosPorTecla.remove(nota);
      } else {
        _dedosPorTecla[nota] = dedos;
      }
    });
  }

  // 🔤 A janela que aparece quando a criança acaba a música.
  // Podes mudar as frases 'Muito bem! 🎉', 'Tocaste a música toda!...'
  // e 'Outra vez!' aqui em baixo.
  // Também mostra as estrelinhas e confetes 🎉 e dá moedas ao
  // Bloo e à Min (valores em lib/telas/bichinhos/precos.dart).
  void _parabens() {
    final estado = EstadoBichinhos.instancia;
    // Vê ANTES de ganhar se hoje ainda dá moedas (limite "porDia").
    final vaiGanhar = estado.podeGanharHoje(recompensaMusica);
    estado.ganhar(recompensaMusica);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: creme,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text(
          'Muito bem! 🎉',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w900, color: roxo),
        ),
        content: const Text(
          'Tocaste a música toda!\nÉs um pequeno músico! 🎹',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: texto),
        ),
        actions: [
          Center(
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: lilas),
              onPressed: () => Navigator.pop(context),
              child: const Text('Outra vez!'),
            ),
          ),
        ],
      ),
    );
    // Depois da janela, para os confetes ficarem por cima dela.
    mostrarCelebracao(
      context,
      mensagem: vaiGanhar ? '+${recompensaMusica.moedas} 🪙' : null,
      // O Bloo ou a Min em festa (lib/telas/bichinhos/bichinho_desenho.dart).
      imagem: imagemDeUmBichinho(Reacao.festa),
    );
  }

  // Corre quando se carrega num dos botões de música lá em cima.
  void _escolherMusica(_Musica? musica) {
    setState(() {
      _musica = musica;
      _passo = 0;
    });
  }

  // build desenha o ecrã. O Flutter chama-o outra vez sempre que
  // fazemos setState(...), por isso o ecrã está sempre atualizado.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creme, // 🎨 cor do fundo do ecrã
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🔤 Título lá em cima.
            const BarraInstrumento(titulo: 'Piano 🎹'),

            // A fila de botões das músicas (dá para arrastar para o lado).
            SizedBox(
              height: 52, // 📏 altura da fila de botões
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                children: [
                  BotaoPilula(
                    texto: '🎶 Tocar livre',
                    cor: rosa, // 🎨 cor do botão "Tocar livre"
                    escolhido: _musica == null,
                    aoClicar: () => _escolherMusica(null),
                  ),
                  for (final musica in _musicas) ...[
                    const SizedBox(width: 8),
                    BotaoPilula(
                      texto: musica.nome,
                      cor: amarelo, // 🎨 cor dos botões das músicas
                      escolhido: _musica == musica,
                      aoClicar: () => _escolherMusica(musica),
                    ),
                  ],
                ],
              ),
            ),
            // 🔤 A frase por cima do piano. A primeira aparece no
            // "Tocar livre"; a segunda quando há música escolhida.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                _musica == null
                    ? 'Carrega nas teclas para fazer música!'
                    : 'Segue a estrelinha ⭐  (${_passo + 1} de '
                          '${_musica!.notas.length})',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16, // 📏 tamanho da letra da frase
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),
            ),
            // O piano ocupa todo o espaço que sobra (Expanded).
            Expanded(
              child: _pronto
                  ? Padding(
                      // 📏 Espaço à volta do piano: esquerda, cima,
                      // direita, baixo.
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                      child: _teclado(),
                    )
                  : const ACarregarSons(),
            ),
          ],
        ),
      ),
    );
  }

  // Desenha o teclado. O LayoutBuilder diz-nos quanto espaço há,
  // para as teclas se ajustarem ao telemóvel (ao alto ou deitado).
  Widget _teclado() {
    return LayoutBuilder(
      builder: (context, limites) {
        final larguraBranca = limites.maxWidth / _teclasBrancas.length;
        // 📏 Tamanho das teclas pretas: 0.62 = 62% da largura de uma
        // branca; 0.58 = 58% da altura do piano.
        final larguraPreta = larguraBranca * 0.62;
        final alturaPreta = limites.maxHeight * 0.58;

        return Stack(
          children: [
            // Teclas brancas, lado a lado.
            Row(
              children: [
                for (var i = 0; i < _teclasBrancas.length; i++)
                  Expanded(
                    child: _TeclaBranca(
                      nome: _nomesBrancas[i],
                      cor: _coresBrancas[i],
                      carregada: _dedosPorTecla.containsKey(_teclasBrancas[i]),
                      estrela: _notaEsperada == _teclasBrancas[i],
                      aoCarregar: () => _carregar(_teclasBrancas[i]),
                      aoLargar: () => _largar(_teclasBrancas[i]),
                    ),
                  ),
              ],
            ),
            // Teclas pretas, por cima, entre as brancas.
            for (final entrada in _teclasPretas.entries)
              Positioned(
                left: (entrada.value + 1) * larguraBranca - larguraPreta / 2,
                top: 0,
                width: larguraPreta,
                height: alturaPreta,
                child: _TeclaPreta(
                  carregada: _dedosPorTecla.containsKey(entrada.key),
                  estrela: _notaEsperada == entrada.key,
                  aoCarregar: () => _carregar(entrada.key),
                  aoLargar: () => _largar(entrada.key),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ------------------------------------------
// As teclas
// ------------------------------------------
// Usamos "Listener" em vez de um botão normal: assim o som toca
// no instante em que o dedo toca no ecrã, e vários dedos ao mesmo
// tempo também funcionam (acordes!).

class _TeclaBranca extends StatelessWidget {
  final String nome;
  final Color cor;
  final bool carregada;
  final bool estrela;
  final VoidCallback aoCarregar;
  final VoidCallback aoLargar;

  const _TeclaBranca({
    required this.nome,
    required this.cor,
    required this.carregada,
    required this.estrela,
    required this.aoCarregar,
    required this.aoLargar,
  });

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => aoCarregar(), // dedo tocou
      onPointerUp: (_) => aoLargar(), // dedo saiu
      onPointerCancel: (_) => aoLargar(),
      // AnimatedContainer muda de cor suavemente (em 80 milissegundos).
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        margin: const EdgeInsets.symmetric(
          horizontal: 2,
        ), // 📏 espaço entre teclas
        decoration: BoxDecoration(
          // 🎨 Branca quando está solta, da sua cor quando carregada.
          color: carregada ? cor : Colors.white,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(18), // 📏 arredondado em baixo
          ),
          // 🎨 A borda fica amarela e mais grossa na tecla da estrelinha.
          border: Border.all(
            color: estrela ? const Color(0xFFFFC107) : cor,
            width: estrela ? 5 : 3,
          ),
          boxShadow: [
            BoxShadow(
              color: roxo.withValues(alpha: carregada ? 0.05 : 0.18),
              offset: Offset(0, carregada ? 1 : 5),
              blurRadius: 4,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (estrela) const _EstrelaSaltitona(),
            // A bolinha com o nome da nota (Dó, Ré...).
            Padding(
              padding: const EdgeInsets.only(bottom: 12, top: 6),
              child: CircleAvatar(
                radius: 18, // 📏 tamanho da bolinha
                backgroundColor: carregada ? Colors.white : cor,
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Text(
                      nome,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: texto,
                      ),
                    ),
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

class _TeclaPreta extends StatelessWidget {
  final bool carregada;
  final bool estrela;
  final VoidCallback aoCarregar;
  final VoidCallback aoLargar;

  const _TeclaPreta({
    required this.carregada,
    required this.estrela,
    required this.aoCarregar,
    required this.aoLargar,
  });

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => aoCarregar(),
      onPointerUp: (_) => aoLargar(),
      onPointerCancel: (_) => aoLargar(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        decoration: BoxDecoration(
          // 🎨 Cor da tecla preta: roxo normal, lilás quando carregada.
          color: carregada ? lilas : roxo,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(12),
          ),
          border: estrela
              ? Border.all(color: const Color(0xFFFFC107), width: 4)
              : null,
        ),
        alignment: Alignment.bottomCenter,
        padding: const EdgeInsets.only(bottom: 8),
        child: estrela ? const _EstrelaSaltitona() : null,
      ),
    );
  }
}

/// Uma estrela que sobe e desce para chamar a atenção.
class _EstrelaSaltitona extends StatefulWidget {
  const _EstrelaSaltitona();

  @override
  State<_EstrelaSaltitona> createState() => _EstrelaSaltitonaState();
}

class _EstrelaSaltitonaState extends State<_EstrelaSaltitona>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controlador = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controlador,
      // Sobe até 6 pontos e desce outra vez, sem parar.
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -6 * _controlador.value),
        child: child,
      ),
      // 📏 Tamanho da estrela (podes trocar o ⭐ por outro emoji).
      child: const Text('⭐', style: TextStyle(fontSize: 24)),
    );
  }
}
