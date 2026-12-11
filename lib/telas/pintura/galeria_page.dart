import 'dart:io';

import 'package:flutter/material.dart';

import '../../tema/cores.dart';
import 'desenhos.dart';
import 'galeria_armazenamento.dart';
import 'molduras.dart';
import 'pintar_page.dart';

// ==========================================
// A MINHA GALERIA
// ==========================================
// - Tocar num desenho: abre em grande.
// - Botão "Escolher" (ou tocar e segurar): escolher
//   vários desenhos e apagá-los de uma vez.
//
// Este ficheiro tem 2 ecrãs:
//   1. GaleriaPage     -> a grelha com todas as pinturas
//   2. VerDesenhoPage  -> uma pintura em grande, com os botões
//                         "Continuar a pintar" e "Apagar"
//
// ONDE MUDAR AS COISAS:
//   - Título "A minha galeria"         -> _cabecalho()
//   - Tamanho das miniaturas           -> _conteudo() (maxCrossAxisExtent)
//   - Mensagem da galeria vazia        -> _GaleriaVazia
//   - Janela "tens a certeza?"         -> confirmarApagar()
//   - Cores dos botões verde/vermelho  -> VerDesenhoPage, no fim

class GaleriaPage extends StatefulWidget {
  const GaleriaPage({super.key});

  @override
  State<GaleriaPage> createState() => _GaleriaPageState();
}

class _GaleriaPageState extends State<GaleriaPage> {
  // A lista de pinturas guardadas. "Future" = vai chegar daqui a
  // pouco (ler os ficheiros demora um bocadinho).
  late Future<List<File>> _desenhos = GaleriaArmazenamento.listar();

  // true quando o modo "escolher vários" está ligado.
  bool _aEscolher = false;
  // Os desenhos marcados (guardamos o caminho de cada ficheiro).
  final Set<String> _escolhidos = {};

  // Volta a ler a galeria e desliga o modo "escolher".
  void _recarregar() {
    setState(() {
      _desenhos = GaleriaArmazenamento.listar();
      _aEscolher = false;
      _escolhidos.clear();
    });
  }

  // Abre uma pintura em grande. Se lá dentro ela for apagada
  // ou alterada ("mudou"), voltamos a ler a galeria.
  Future<void> _abrir(File ficheiro) async {
    final mudou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => VerDesenhoPage(ficheiro: ficheiro),
      ),
    );
    if (mudou == true) _recarregar();
  }

  // Ao tocar numa pintura: se não estamos a escolher, abre-a;
  // se estamos, marca-a (ou desmarca-a se já estava marcada).
  void _tocar(File ficheiro) {
    if (!_aEscolher) {
      _abrir(ficheiro);
      return;
    }
    setState(() {
      if (!_escolhidos.remove(ficheiro.path)) _escolhidos.add(ficheiro.path);
    });
  }

  // Ao tocar e segurar numa pintura: liga o modo "escolher"
  // e marca logo essa pintura.
  void _comecarAEscolher(File ficheiro) {
    setState(() {
      _aEscolher = true;
      _escolhidos.add(ficheiro.path);
    });
  }

  // Apaga todas as pinturas marcadas (depois de perguntar).
  Future<void> _apagarEscolhidos() async {
    final quantos = _escolhidos.length;
    if (quantos == 0) return;
    // A pergunta muda conforme é 1 desenho ou vários.
    final confirmar = await confirmarApagar(
      context,
      quantos == 1 ? 'Apagar 1 desenho?' : 'Apagar $quantos desenhos?',
    );
    if (!confirmar) return;
    for (final caminho in _escolhidos) {
      await GaleriaArmazenamento.apagar(File(caminho));
    }
    _recarregar();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Com o modo "escolher" ligado, o botão voltar só o desliga.
      canPop: !_aEscolher,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) {
          setState(() {
            _aEscolher = false;
            _escolhidos.clear();
          });
        }
      },
      child: Scaffold(
        body: SafeArea(
          // FutureBuilder = espera que a lista de pinturas chegue
          // e depois desenha o ecrã com ela.
          child: FutureBuilder<List<File>>(
            future: _desenhos,
            builder: (context, estado) {
              final lista = estado.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _cabecalho(lista ?? const []),
                  Expanded(child: _conteudo(lista)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // A barra de cima. Muda conforme o modo:
  //  - normal:    ← "A minha galeria 🖼️"            [Escolher]
  //  - escolher:  ✕ "2 escolhidos"          [Todos] [🗑️]
  Widget _cabecalho(List<File> lista) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            // ✕ no modo escolher, seta ← no modo normal.
            icon: Icon(
              _aEscolher ? Icons.close_rounded : Icons.arrow_back_rounded,
              color: roxo,
              size: 28,
            ),
          ),
          Expanded(
            // O título. No modo escolher mostra quantos estão
            // marcados (e põe o "s" do plural só se for mais de 1).
            child: Text(
              _aEscolher
                  ? '${_escolhidos.length} escolhido${_escolhidos.length == 1 ? '' : 's'}'
                  : 'A minha galeria 🖼️',
              // Se o texto não couber, acaba com "..."
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22, // tamanho do título
                fontWeight: FontWeight.bold,
                color: texto,
              ),
            ),
          ),
          // Botões que só aparecem no modo escolher:
          // "Todos"/"Nenhum" e o caixote do lixo.
          if (_aEscolher) ...[
            TextButton(
              onPressed: () => setState(() {
                if (_escolhidos.length == lista.length) {
                  _escolhidos.clear();
                } else {
                  _escolhidos.addAll(lista.map((f) => f.path));
                }
              }),
              child: Text(
                _escolhidos.length == lista.length ? 'Nenhum' : 'Todos',
                style: const TextStyle(
                  color: roxo,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton.filled(
              onPressed: _escolhidos.isEmpty ? null : _apagarEscolhidos,
              tooltip: 'Apagar',
              style: IconButton.styleFrom(
                // Vermelho suave do botão de apagar.
                backgroundColor: const Color(0xFFE5737A),
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.delete_rounded),
            ),
            // No modo normal, se houver pinturas, mostra "Escolher".
          ] else if (lista.isNotEmpty)
            TextButton.icon(
              onPressed: () => setState(() => _aEscolher = true),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text(
                'Escolher',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(foregroundColor: roxo),
            ),
        ],
      ),
    );
  }

  // A parte de baixo do ecrã: a grelha de pinturas.
  Widget _conteudo(List<File>? lista) {
    // Ainda a ler as pinturas: mostra a rodinha.
    if (lista == null) {
      return const Center(child: CircularProgressIndicator(color: roxo));
    }
    // Não há pinturas: mostra a mensagem de galeria vazia.
    if (lista.isEmpty) return const _GaleriaVazia();

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        // Largura MÁXIMA de cada miniatura. Mais pequeno = mais
        // miniaturas por linha.
        maxCrossAxisExtent: 230,
        mainAxisSpacing: 16, // espaço entre linhas
        crossAxisSpacing: 16, // espaço entre colunas
        childAspectRatio: 0.78, // largura / altura de cada miniatura
      ),
      itemCount: lista.length,
      itemBuilder: (context, i) {
        final ficheiro = lista[i];
        final escolhido = _escolhidos.contains(ficheiro.path);
        return GestureDetector(
          onTap: () => _tocar(ficheiro), // tocar
          onLongPress: () => _comecarAEscolher(ficheiro), // tocar e segurar
          // Uma pintura marcada encolhe um bocadinho (90%).
          child: AnimatedScale(
            duration: const Duration(milliseconds: 150),
            scale: escolhido ? 0.9 : 1,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.file(
                    ficheiro,
                    fit: BoxFit.contain,
                    // Carrega a imagem mais pequena, para a galeria
                    // ser rápida mesmo com muitas pinturas.
                    cacheWidth: 500,
                  ),
                ),
                // No modo escolher, mostra um círculo no canto:
                // ✓ roxo se marcada, ○ lilás se não.
                if (_aEscolher)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        escolhido
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: escolhido ? roxo : lilas,
                        size: 32,
                      ),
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

/// Pergunta "tens a certeza?" antes de apagar.
/// Devolve true se tocarem em "Sim, apagar" e false se não.
/// Os textos da janela (e as cores) podem ser mudados aqui.
Future<bool> confirmarApagar(BuildContext context, String titulo) async {
  // showDialog = abre uma janelinha no meio do ecrã.
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: creme,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      title: Text(
        titulo,
        style: const TextStyle(color: roxo, fontWeight: FontWeight.bold),
      ),
      content: const Text(
        'Depois não dá para recuperar.',
        style: TextStyle(color: texto),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Não', style: TextStyle(color: roxo)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'Sim, apagar',
            style: TextStyle(color: Color(0xFFD9534F)), // vermelho
          ),
        ),
      ],
    ),
  );
  // Se fecharem a janela sem escolher, conta como "Não".
  return resposta ?? false;
}

// A mensagem que aparece quando ainda não há pinturas.
// Podes mudar o emoji, as frases e os tamanhos.
class _GaleriaVazia extends StatelessWidget {
  const _GaleriaVazia();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🎨', style: TextStyle(fontSize: 70)),
            SizedBox(height: 14),
            Text(
              'A galeria ainda está vazia!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: roxo,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Pinta um desenho, carrega em OK\ne ele aparece aqui.',
              textAlign: TextAlign.center,
              style: TextStyle(color: texto),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// VER UM DESENHO EM GRANDE
// ==========================================
// Mostra uma pintura da galeria a ocupar o ecrã, com dois
// botões em baixo: "Continuar a pintar" e "Apagar".

class VerDesenhoPage extends StatefulWidget {
  final File ficheiro; // a pintura que vamos mostrar

  const VerDesenhoPage({super.key, required this.ficheiro});

  @override
  State<VerDesenhoPage> createState() => _VerDesenhoPageState();
}

class _VerDesenhoPageState extends State<VerDesenhoPage> {
  // Os riscos guardados desta pintura (para dar para continuar).
  late final Future<Map<String, dynamic>?> _dados =
      GaleriaArmazenamento.lerDados(widget.ficheiro);

  // Pergunta, apaga e volta para a galeria.
  Future<void> _apagar() async {
    if (!await confirmarApagar(context, 'Apagar este desenho?')) return;
    await GaleriaArmazenamento.apagar(widget.ficheiro);
    if (mounted) Navigator.pop(context, true);
  }

  /// Volta a abrir a pintura com todos os riscos,
  /// para continuar a pintar ou apagar partes.
  Future<void> _continuar(Map<String, dynamic> dados) async {
    // Lemos dos dados guardados: qual era o desenho, os riscos
    // e a moldura, e abrimos o ecrã de pintar com eles.
    final nome = dados['desenho'] as String?;
    final desenho = nome == null
        ? null
        : desenhos.where((d) => d.nome == nome).firstOrNull;
    final tracos = [
      for (final t in dados['tracos'] as List)
        Traco.deJson(t as Map<String, dynamic>),
    ];
    final moldura = TipoMoldura.values
        .where((m) => m.name == dados['moldura'])
        .firstOrNull;

    final guardou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => PintarPage(
          desenho: desenho,
          tracosIniciais: tracos,
          ficheiroOriginal: widget.ficheiro,
          molduraInicial: moldura,
        ),
      ),
    );
    if (guardou == true && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: roxo,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: Image.file(widget.ficheiro, fit: BoxFit.contain),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: FutureBuilder<Map<String, dynamic>?>(
                future: _dados,
                builder: (context, estado) {
                  final dados = estado.data;
                  return Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          // As pinturas mais antigas não guardaram os
                          // riscos, por isso não dá para as alterar.
                          onPressed: dados == null
                              ? null
                              : () => _continuar(dados),
                          icon: const Icon(Icons.brush_rounded),
                          label: const Text(
                            'Continuar a pintar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            // Verde do botão "Continuar a pintar".
                            backgroundColor: const Color(0xFF5DBB7A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed: _apagar,
                        icon: const Icon(Icons.delete_rounded),
                        label: const Text(
                          'Apagar',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                        style: FilledButton.styleFrom(
                          // Vermelho suave do botão "Apagar".
                          backgroundColor: const Color(0xFFE5737A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
