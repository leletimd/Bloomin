import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';

import '../dados/palavras.dart';
import '../servicos/reconhecedor_objetos.dart';
import '../tema/cores.dart';
import 'bichinhos/bichinho_desenho.dart';

// ==========================================
// ECRÃ "PEQUENOS DESCOBRIDORES" (CÂMARA)
// ==========================================
// A criança tira uma fotografia, o ML Kit reconhece o
// objeto e a app mostra:
//   1. O nome do objeto (ex.: CADEIRA)
//   2. A separação silábica (CA - DEI - RA)
//   3. Um botão para ouvir a palavra
//   4. Um incentivo para repetir
//   5. Uma mensagem de parabéns no fim
//
// ONDE MUDAR AS COISAS NESTE FICHEIRO:
//   - Velocidade e tom da voz      -> _prepararVoz()
//   - Frases de cada fase          -> _ecraInicio(), _ecraAPensar(),
//                                     _ecraResultado(), _ecraNaoConhece(),
//                                     _ecraParabens()
//   - Cores das bolinhas das sílabas -> coresSilabas
//   - Aspeto dos botões e cartões  -> "PEÇAS REUTILIZÁVEIS", no fim
//   - Que palavras a IA reconhece  -> lib/dados/ e lib/servicos/
//   - Cara do Bloo e da Min nos cartões -> "reacao: Reacao.xxx"
//                                     em cada _balaoMascotes(...)

/// As "fases" do ecrã. O ecrã muda conforme a fase.
enum FaseCamara {
  inicio, // ainda não há fotografia
  aPensar, // o ML Kit está a analisar
  resultado, // reconheceu o objeto
  naoConhece, // não reconheceu
  parabens, // a criança repetiu a palavra
}

class CamaraPage extends StatefulWidget {
  const CamaraPage({super.key});

  @override
  State<CamaraPage> createState() => _CamaraPageState();
}

class _CamaraPageState extends State<CamaraPage> {
  // As "ferramentas" que este ecrã usa:
  final ImagePicker _picker = ImagePicker(); // abre a câmara/galeria
  final ReconhecedorObjetos _reconhecedor = ReconhecedorObjetos(); // a IA
  final FlutterTts _voz = FlutterTts(); // a voz que lê as palavras

  // O que o ecrã "lembra" enquanto está aberto:
  FaseCamara fase = FaseCamara.inicio; // em que fase estamos
  File? foto; // a foto tirada (o "?" quer dizer que pode não haver)
  Palavra? palavra; // a palavra reconhecida (ou nenhuma)

  // Cores usadas, à vez, para as sílabas.
  // A 1.ª sílaba fica rosa, a 2.ª amarela, etc. e depois repete.
  // Podes trocar a ordem ou pôr mais cores de lib/tema/cores.dart.
  final List<Color> coresSilabas = const [rosa, amarelo, verde, lilas];

  // initState() corre UMA vez, quando o ecrã abre.
  @override
  void initState() {
    super.initState();
    _prepararVoz();
  }

  // dispose() corre quando se sai do ecrã: desliga a IA e a voz.
  @override
  void dispose() {
    _reconhecedor.fechar();
    _voz.stop();
    super.dispose();
  }

  // ------------------------------------------
  // VOZ (Text-to-Speech)
  // ------------------------------------------
  Future<void> _prepararVoz() async {
    // Português de Portugal. Se o telemóvel não tiver
    // essa voz, usa a voz portuguesa que existir.
    final temPortugal = await _voz.isLanguageAvailable('pt-PT');
    await _voz.setLanguage(temPortugal == true ? 'pt-PT' : 'pt-BR');
    // VELOCIDADE: 0.5 é o normal. Mais pequeno = mais devagar.
    await _voz.setSpeechRate(0.4); // mais devagar, para crianças
    // TOM: 1.0 é o normal. Maior = voz mais aguda.
    await _voz.setPitch(1.1); // voz um bocadinho mais alegre
    // Espera que acabe de falar antes de dizer a próxima coisa.
    await _voz.awaitSpeakCompletion(true);
  }

  // Lê a palavra em voz alta (corre ao tocar em "Ouvir"
  // e também logo que a palavra aparece).
  Future<void> _ouvirPalavra() async {
    if (palavra == null) return;
    await _voz.stop();
    // Primeiro diz a palavra inteira...
    await _voz.speak(palavra!.nome.toLowerCase());
    // ...depois cada sílaba, devagar.
    for (final silaba in palavra!.silabas) {
      await _voz.speak(silaba.toLowerCase());
    }
  }

  // ------------------------------------------
  // TIRAR FOTOGRAFIA E RECONHECER
  // ------------------------------------------
  // "origem" diz de onde vem a foto: ImageSource.camera (câmara)
  // ou ImageSource.gallery (fotos já guardadas no telemóvel).
  Future<void> _tirarFoto(ImageSource origem) async {
    final XFile? ficheiro = await _picker.pickImage(
      source: origem,
      maxWidth: 1280, // fotos mais pequenas = análise mais rápida
      imageQuality: 85,
    );

    // A criança fechou a câmara sem tirar foto.
    if (ficheiro == null) return;

    // setState() avisa o Flutter de que algo mudou e que tem
    // de voltar a desenhar o ecrã. Aqui passamos à fase "a pensar".
    setState(() {
      foto = File(ficheiro.path);
      palavra = null;
      fase = FaseCamara.aPensar;
    });

    // try/catch = "tenta fazer isto; se der erro, faz o do catch".
    try {
      final resultado = await _reconhecedor.reconhecer(ficheiro.path);
      if (!mounted) return;
      setState(() {
        palavra = resultado;
        fase = resultado == null ? FaseCamara.naoConhece : FaseCamara.resultado;
      });
      if (resultado != null) {
        _ouvirPalavra();
      }
    } catch (erro) {
      // Se algo correr mal, mostramos a mensagem de
      // "não conheço" em vez de a app falhar.
      debugPrint('Erro no reconhecimento: $erro');
      if (!mounted) return;
      setState(() => fase = FaseCamara.naoConhece);
    }
  }

  // Corre ao tocar em "Já disse!": passa para os parabéns
  // e a voz diz a frase entre plicas (podes mudá-la).
  void _comemorar() {
    setState(() => fase = FaseCamara.parabens);
    _voz.speak('Muito bem!');
  }

  // Volta tudo ao início (sem foto e sem palavra).
  void _recomecar() {
    _voz.stop();
    setState(() {
      fase = FaseCamara.inicio;
      foto = null;
      palavra = null;
    });
  }

  // ------------------------------------------
  // INTERFACE
  // ------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: creme,
        foregroundColor: roxo,
        centerTitle: true,
        title: const Text(
          'Pequenos descobridores', // título no topo do ecrã
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          // AnimatedSwitcher = quando a fase muda, o conteúdo
          // novo aparece com uma animação suave (desvanece).
          child: AnimatedSwitcher(
            // Duração da animação (1000 milissegundos = 1 segundo).
            duration: const Duration(milliseconds: 350),
            child: _conteudo(),
          ),
        ),
      ),
    );
  }

  /// Escolhe o que mostrar conforme a fase atual.
  Widget _conteudo() {
    switch (fase) {
      case FaseCamara.inicio:
        return _ecraInicio();
      case FaseCamara.aPensar:
        return _ecraAPensar();
      case FaseCamara.resultado:
        return _ecraResultado();
      case FaseCamara.naoConhece:
        return _ecraNaoConhece();
      case FaseCamara.parabens:
        return _ecraParabens();
    }
  }

  // FASE 1: convite para tirar uma foto
  Widget _ecraInicio() {
    return Column(
      // A "key" ajuda a animação a perceber que o ecrã mudou.
      // Não é preciso mexer.
      key: const ValueKey('inicio'),
      children: [
        // Cartão com as mascotes. Podes mudar o emoji, o título,
        // o texto ("\n" = mudar de linha) e as cores do degradê.
        _balaoMascotes(
          emoji: '🐹📸🐹',
          reacao: Reacao.feliz,
          titulo: 'Vamos descobrir!',
          texto: 'Tira uma foto a uma coisa\nque esteja perto de ti.',
          cores: const [verde, amarelo],
        ),
        const SizedBox(height: 40),
        _botaoCamara(),
        const SizedBox(height: 14),
        const Text(
          'Toca na câmara',
          style: TextStyle(color: roxo, fontSize: 16),
        ),
        const SizedBox(height: 30),
        _botaoGaleria(),
      ],
    );
  }

  // FASE 2: o ML Kit está a pensar
  Widget _ecraAPensar() {
    return Column(
      key: const ValueKey('aPensar'),
      children: [
        _molduraFoto(),
        const SizedBox(height: 30),
        // A rodinha que gira enquanto a IA pensa.
        // strokeWidth = grossura da linha da rodinha.
        const CircularProgressIndicator(color: lilas, strokeWidth: 6),
        const SizedBox(height: 18),
        const Text(
          'O Bloo e a Min estão a pensar... 🤔',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: roxo,
          ),
        ),
      ],
    );
  }

  // FASE 3: mostra a palavra e as sílabas
  Widget _ecraResultado() {
    // "palavra!" = temos a certeza de que há palavra nesta fase.
    final p = palavra!;
    return Column(
      key: const ValueKey('resultado'),
      children: [
        // A foto, com 200 de altura (muda o número para a aumentar).
        _molduraFoto(altura: 200),
        const SizedBox(height: 20),
        // O emoji da palavra. fontSize = tamanho.
        Text(p.emoji, style: const TextStyle(fontSize: 50)),
        const SizedBox(height: 6),
        // Nome do objeto
        // FittedBox = se a palavra for muito comprida, encolhe
        // a letra para caber no ecrã.
        FittedBox(
          child: Text(
            p.nome,
            style: const TextStyle(
              fontSize: 44, // tamanho da palavra
              fontWeight: FontWeight.w900,
              color: roxo,
              letterSpacing: 2, // espaço entre as letras
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Sílabas, cada uma numa "bolinha" colorida
        // Wrap = põe as bolinhas lado a lado e, se não couberem,
        // passa para a linha de baixo.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8, // espaço entre bolinhas, na mesma linha
          runSpacing: 8, // espaço entre linhas de bolinhas
          children: [
            // Cria uma bolinha para cada sílaba (i = 0, 1, 2, ...).
            for (int i = 0; i < p.silabas.length; i++)
              Container(
                // Espaço dentro da bolinha (dos lados e em cima/baixo).
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  // Escolhe a cor da lista coresSilabas. O "%" faz
                  // voltar ao início da lista quando as cores acabam.
                  color: coresSilabas[i % coresSilabas.length],
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Text(
                  p.silabas[i],
                  style: const TextStyle(
                    fontSize: 26, // tamanho da letra das sílabas
                    fontWeight: FontWeight.bold,
                    color: texto,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        // Botão "Ouvir": muda o texto, a cor ou o ícone aqui.
        _botaoGrande(
          icone: Icons.volume_up_rounded,
          texto: 'Ouvir',
          cor: lilas,
          aoClicar: _ouvirPalavra,
        ),
        const SizedBox(height: 22),
        const Text(
          'Agora repete comigo! 🗣️',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: texto,
          ),
        ),
        const SizedBox(height: 14),
        // Botão "Já disse!": leva aos parabéns.
        // corTexto = cor do texto e do ícone (aqui roxo, porque
        // branco em cima de rosa clarinho lia-se mal).
        _botaoGrande(
          icone: Icons.celebration_rounded,
          texto: 'Já disse!',
          cor: rosa,
          corTexto: roxo,
          aoClicar: _comemorar,
        ),
      ],
    );
  }

  // FASE 3b: não reconheceu
  Widget _ecraNaoConhece() {
    return Column(
      key: const ValueKey('naoConhece'),
      children: [
        _molduraFoto(altura: 220),
        const SizedBox(height: 24),
        _balaoMascotes(
          emoji: '🐹❓🐹',
          reacao: Reacao.confuso,
          titulo: 'Hmm... que será isto?',
          texto:
              'O Bloo e a Min ainda não conhecem.\n'
              'Vamos tentar outra coisa?',
          cores: const [amarelo, rosa],
        ),
        const SizedBox(height: 28),
        _botaoGrande(
          icone: Icons.camera_alt_rounded,
          texto: 'Tentar outra vez',
          cor: lilas,
          aoClicar: () => _tirarFoto(ImageSource.camera),
        ),
      ],
    );
  }

  // FASE 4: parabéns!
  Widget _ecraParabens() {
    return Column(
      key: const ValueKey('parabens'),
      children: [
        const SizedBox(height: 10),
        // Emojis grandes da celebração.
        const Text('🌟🐹🌟', style: TextStyle(fontSize: 70)),
        const SizedBox(height: 12),
        const Text(
          'Muito bem!',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            color: roxo,
          ),
        ),
        const SizedBox(height: 8),
        // ${...} mete a palavra aprendida dentro da frase.
        Text(
          'Aprendeste a palavra\n${palavra?.nome ?? ''}! 💗',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, color: texto),
        ),
        const SizedBox(height: 30),
        _balaoMascotes(
          emoji: '🐹💬',
          reacao: Reacao.estrelas,
          titulo: 'O Bloo está orgulhoso!',
          texto: 'Que mais vamos descobrir?',
          cores: const [rosa, lilas],
        ),
        const SizedBox(height: 30),
        _botaoGrande(
          icone: Icons.camera_alt_rounded,
          texto: 'Fotografar outra coisa',
          cor: lilas,
          aoClicar: () {
            _recomecar();
            _tirarFoto(ImageSource.camera);
          },
        ),
      ],
    );
  }

  // ------------------------------------------
  // PEÇAS REUTILIZÁVEIS DO ECRÃ
  // ------------------------------------------

  // Estas funções desenham peças usadas várias vezes.
  // Mudar um tamanho ou cor AQUI muda em todas as fases.

  /// Cartão colorido com as mascotes e uma mensagem.
  Widget _balaoMascotes({
    required String emoji,
    Reacao? reacao, // se houver, mostra o Bloo e a Min em vez do emoji
    required String titulo,
    required String texto,
    required List<Color> cores,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: cores),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Column(
        children: [
          if (reacao != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ImagemBichinho('bloo', reacao, tamanho: 90), // 📏 tamanho
                ImagemBichinho('min', reacao, tamanho: 90),
              ],
            )
          else
            Text(
              emoji,
              style: const TextStyle(fontSize: 50),
            ), // tamanho dos emojis
          const SizedBox(height: 8),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21, // tamanho do título
              fontWeight: FontWeight.bold,
              color: roxo,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: roxo),
          ),
        ],
      ),
    );
  }

  /// A fotografia tirada, com cantos redondos.
  /// Se não se disser a altura, usa 260.
  Widget _molduraFoto({double altura = 260}) {
    // Se ainda não há foto, não desenha nada.
    if (foto == null) return const SizedBox.shrink();
    return Container(
      height: altura,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 5), // moldura branca
        // Sombra lilás por baixo da foto.
        boxShadow: [
          BoxShadow(
            color: lilas.withValues(alpha: 0.4),
            blurRadius: 14, // quão esbatida é a sombra
            offset: const Offset(0, 6), // 6 pixels para baixo
          ),
        ],
      ),
      // ClipRRect = corta a foto para ficar com cantos redondos.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Image.file(foto!, fit: BoxFit.cover),
      ),
    );
  }

  /// O botão redondo grande da câmara.
  /// Para o mudar de tamanho, usa o mesmo número em width e height.
  Widget _botaoCamara() {
    return SizedBox(
      width: 130,
      height: 130,
      child: ElevatedButton(
        onPressed: () => _tirarFoto(ImageSource.camera),
        style: ElevatedButton.styleFrom(
          backgroundColor: lilas,
          foregroundColor: Colors.white,
          elevation: 8,
          padding: EdgeInsets.zero,
          shape: const CircleBorder(
            side: BorderSide(color: Colors.white, width: 6),
          ),
        ),
        child: const Icon(Icons.camera_alt_rounded, size: 60),
      ),
    );
  }

  /// Botão pequeno para escolher uma foto da galeria
  /// (útil para testar e para a apresentação da PAP).
  Widget _botaoGaleria() {
    return TextButton.icon(
      onPressed: () => _tirarFoto(ImageSource.gallery),
      icon: const Icon(Icons.photo_library_rounded),
      label: const Text('Escolher da galeria'),
      style: TextButton.styleFrom(foregroundColor: roxo),
    );
  }

  /// Botão largo e arredondado, no estilo Bloomin.
  /// Usado em "Ouvir", "Já disse!", "Tentar outra vez", etc.
  Widget _botaoGrande({
    required IconData icone,
    required String texto,
    required Color cor,
    required VoidCallback aoClicar,
    Color corTexto = Colors.white, // se não se disser, o texto fica branco
  }) {
    return SizedBox(
      width: double.infinity, // largura toda
      height: 58, // altura dos botões grandes
      child: ElevatedButton.icon(
        onPressed: aoClicar,
        icon: Icon(icone, size: 28), // tamanho do ícone
        label: Text(
          texto,
          // tamanho da letra dos botões grandes
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: cor,
          foregroundColor: corTexto,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Colors.white, width: 3),
          ),
        ),
      ),
    );
  }
}
