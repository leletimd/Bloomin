// ==========================================
// MAIN.DART: O FICHEIRO PRINCIPAL DA BLOOMIN
// ==========================================
// É aqui que a app começa. Este ficheiro tem:
//   1. BloominApp         -> a "caixa" da app inteira (nome e cor de fundo)
//   2. TelaInicial        -> o ecrã com a imagem de entrada e o botão ▶
//   3. HomePage           -> o menu com as atividades
//   4. CartaoAtividade    -> cada cartão colorido do menu
// A área dos pais (PIN e ambiente protegido) está em lib/telas/pais/.
//
// DICAS RÁPIDAS PARA PRINCIPIANTES:
//   - As cores (rosa, lilas, roxo, ...) estão em lib/tema/cores.dart.
//     Se mudares uma cor lá, muda em todos os ecrãs ao mesmo tempo.
//   - "fontSize" = tamanho da letra.
//   - "width" / "height" = largura / altura (em pixels).
//   - "SizedBox(height: 20)" = um espaço vazio entre duas coisas.
//   - "padding" = espaço por DENTRO de uma caixa, à volta do conteúdo.
//   - "borderRadius" = quão redondos são os cantos (0 = cantos retos).
//   - O texto que aparece no ecrã está sempre entre 'plicas'.
//     Podes mudar essas frases à vontade.

import 'package:flutter/material.dart';

// "import" traz código de outros ficheiros para podermos usá-lo aqui.
import 'tema/cores.dart'; // as cores da app
import 'telas/camara_page.dart'; // ecrã "Pequenos descobridores"
import 'telas/pintura/mundo_cores_page.dart'; // ecrã "Mundo das cores"
import 'telas/musica/pequenos_musicos_page.dart'; // ecrã "Pequenos músicos"
import 'telas/bichinhos/cuidar_page.dart'; // jogo de cuidar do Bloo e da Min
import 'telas/bichinhos/bichinho_desenho.dart'; // imagens do Bloo e da Min
import 'telas/pais/area_pais_page.dart'; // área dos pais (com PIN)
import 'servicos/controlo_parental.dart'; // PIN e ambiente protegido

// A função main() é a primeira coisa a correr quando a app abre.
// Primeiro lê o PIN e se o ambiente protegido está ligado (se
// estiver, a Bloomin fica logo fixada no ecrã). Depois mostra a app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ControloParental.instancia.carregar();
  ControloParental.instancia.comecarAVigiar();
  runApp(const BloominApp());
}

// ==========================================
// APLICAÇÃO PRINCIPAL
// ==========================================
// StatelessWidget = um pedaço de ecrã que NÃO muda sozinho
// (não guarda informação que vá mudando enquanto a app corre).

class BloominApp extends StatelessWidget {
  const BloominApp({super.key});

  // O método build() "desenha" o que aparece no ecrã.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // false = esconde a faixa vermelha "DEBUG" no canto do ecrã.
      debugShowCheckedModeBanner: false,
      // Nome da app (aparece, por exemplo, na lista de apps abertas).
      title: 'Bloomin',
      theme: ThemeData(
        useMaterial3: true,
        // COR DE FUNDO de todos os ecrãs. Troca "creme" por outra cor
        // de lib/tema/cores.dart para mudar o fundo da app toda.
        scaffoldBackgroundColor: creme,
      ),
      // O primeiro ecrã que aparece quando a app abre.
      home: const TelaInicial(),
    );
  }
}

// ==========================================
// TELA INICIAL
// ==========================================
// O ecrã de entrada: uma imagem a ocupar tudo, o botão de
// configurações (⚙️) em cima e o botão redondo ▶ em baixo.

class TelaInicial extends StatelessWidget {
  const TelaInicial({super.key});

  @override
  Widget build(BuildContext context) {
    // PopScope = controla o botão "voltar" do telemóvel. Com o
    // ambiente protegido ligado, voltar atrás aqui NÃO fecha a app.
    return PopScope(
      canPop: !ControloParental.instancia.ambienteProtegido,
      // Scaffold = a "folha" base de um ecrã.
      child: Scaffold(
        // Stack = empilha coisas umas por cima das outras
        // (a imagem fica atrás e os botões ficam por cima).
        body: Stack(
          children: [
            // IMAGEM DE FUNDO
            // Para trocar a imagem, coloca outra na pasta assets/images/
            // e muda o nome do ficheiro aqui em baixo.
            Positioned.fill(
              child: Image.asset(
                'assets/images/entrada.png',
                // BoxFit.cover = a imagem estica para encher o ecrã todo.
                fit: BoxFit.cover,
                // Se a imagem não for encontrada, mostra este aviso
                // num fundo lilás em vez de dar erro.
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: lilas,
                    alignment: Alignment.center,
                    child: const Text(
                      'Coloca a imagem entrada.png na pasta assets/images!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                },
              ),
            ),

            // BOTÃO DE CONFIGURAÇÕES (a roda dentada ⚙️)
            // "top" e "right" = distância ao topo e à direita do ecrã.
            // Aumenta os números para afastar o botão dos cantos.
            Positioned(
              top: 35,
              right: 20,
              // SafeArea = não deixa o botão ficar por baixo da barra
              // do telemóvel (onde estão as horas e a bateria).
              child: SafeArea(
                child: Container(
                  decoration: BoxDecoration(
                    // Círculo branco atrás do ícone.
                    // alpha vai de 0 (invisível) a 1 (branco sólido).
                    color: Colors.white.withValues(alpha: 0.85),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.settings_rounded, // o desenho do ícone
                      color: roxo, // cor do ícone
                      size: 28, // tamanho do ícone
                    ),
                    // onPressed = o que acontece quando se toca no botão.
                    // Navigator.push abre um ecrã novo por cima deste.
                    onPressed: () {
                      abrirAreaPais(context); // pede o PIN primeiro
                    },
                  ),
                ),
              ),
            ),

            // BOTÃO REDONDO PARA ENTRAR (▶)
            // "bottom: 45" = distância ao fundo do ecrã.
            // Aumenta para subir o botão, diminui para o descer.
            Positioned(
              bottom: 45,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Center(
                  // TAMANHO DO BOTÃO: muda width e height (usa o mesmo
                  // número nos dois para continuar redondo).
                  child: SizedBox(
                    width: 82,
                    height: 82,
                    child: ElevatedButton(
                      // Ao tocar, abre o menu principal (HomePage).
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomePage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: lilas, // cor de dentro do botão
                        foregroundColor: Colors.white, // cor do ícone ▶
                        elevation: 8, // tamanho da sombra (0 = sem sombra)
                        padding: EdgeInsets.zero,
                        // Forma redonda com uma borda branca à volta.
                        shape: const CircleBorder(
                          side: BorderSide(
                            color: Colors.white, // cor da borda
                            width: 4, // grossura da borda
                          ),
                        ),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 48, // tamanho do ícone ▶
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

// ==========================================
// MENU PRINCIPAL
// ==========================================
// O ecrã que aparece depois de tocar no botão ▶.
// De cima para baixo tem: o nome "bloomin" e a roda dentada,
// a saudação, o cartão do Bloo e do Min, os cartões das
// atividades e o botão "Voltar ao início".

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Mostra uma mensagem curta numa barra em baixo do ecrã.
  // "floating" = a barra fica a flutuar, com cantos redondos.
  void mostrarMensagem(BuildContext context, String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: roxo,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CABEÇALHO: o nome "bloomin" à esquerda e ⚙️ à direita
              Row(
                children: [
                  const Text(
                    'bloomin',
                    style: TextStyle(
                      fontSize: 32, // tamanho do nome
                      // w900 = letra muito grossa (vai de w100 a w900).
                      fontWeight: FontWeight.w900,
                      color: roxo,
                    ),
                  ),

                  // Spacer = espaço que "empurra" a roda dentada
                  // para o lado direito.
                  const Spacer(),

                  IconButton(
                    onPressed: () {
                      abrirAreaPais(context); // pede o PIN primeiro
                    },
                    icon: const Icon(
                      Icons.settings_rounded,
                      color: roxo,
                      size: 27,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // SAUDAÇÃO (podes mudar as duas frases)
              const Text(
                'Olá, pequeno explorador! 🌼',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),

              const SizedBox(height: 7),

              const Text(
                'O que vamos descobrir hoje?',
                style: TextStyle(fontSize: 15, color: roxo),
              ),

              const SizedBox(height: 22),

              // CARTÃO DO BLOO E DO MIN
              // Ao tocar no cartão abre o jogo de cuidar deles
              // (lib/telas/bichinhos/).
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CuidarPage()),
                  );
                },
                child: Container(
                  width: double.infinity, // ocupa a largura toda
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    // Fundo em degradê: começa em rosa (esquerda) e
                    // acaba em lilás (direita). Podes trocar as cores
                    // ou pôr mais do que duas: [rosa, amarelo, lilas].
                    gradient: const LinearGradient(colors: [rosa, lilas]),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Column(
                    children: [
                      // O Bloo e a Min, felizes. tamanho = tamanho das imagens.
                      // Para mudar a cara, troca Reacao.feliz por outra
                      // (lista em lib/telas/bichinhos/bichinho_desenho.dart).
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ImagemBichinho('bloo', Reacao.feliz, tamanho: 110),
                          ImagemBichinho('min', Reacao.feliz, tamanho: 110),
                        ],
                      ),

                      SizedBox(height: 10),

                      Text(
                        'O Bloo e o Min estão prontos!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: roxo,
                        ),
                      ),

                      SizedBox(height: 6),

                      Text(
                        'Toca aqui para cuidar deles! 💛',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: roxo),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Vamos brincar? 🎈',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),

              const SizedBox(height: 17),

              // ---- CARTÕES DAS ATIVIDADES ----
              // Cada CartaoAtividade é um cartão colorido do menu.
              // Para mudar um cartão, muda o titulo, a descricao,
              // o emoji ou a cor (cores em lib/tema/cores.dart).
              // Para ACRESCENTAR uma atividade nova, copia um bloco
              // CartaoAtividade(...) inteiro e cola-o por baixo.
              // "aoClicar" diz que ecrã abre quando se toca no cartão.

              // Abre o ecrã da câmara (lib/telas/camara_page.dart).
              CartaoAtividade(
                titulo: 'Pequenos descobridores',
                descricao: 'Descobre o mundo com a câmara!',
                emoji: '📸',
                cor: verde,
                aoClicar: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CamaraPage()),
                  );
                },
              ),

              // Abre o ecrã de pintura (lib/telas/pintura/).
              CartaoAtividade(
                titulo: 'Mundo das cores',
                descricao: 'Pinta, desenha e cria!',
                emoji: '🎨',
                cor: amarelo,
                aoClicar: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MundoCoresPage(),
                    ),
                  );
                },
              ),

              // Abre o ecrã de música (lib/telas/musica/).
              CartaoAtividade(
                titulo: 'Pequenos músicos',
                descricao: 'Descobre sons e instrumentos!',
                emoji: '🎵',
                cor: lilas,
                aoClicar: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PequenosMusicosPage(),
                    ),
                  );
                },
              ),

              // Ainda não tem ecrã: só mostra uma mensagem.
              CartaoAtividade(
                titulo: 'Hora de brincar',
                descricao: 'Aprende com jogos divertidos!',
                emoji: '🧩',
                cor: rosa,
                aoClicar: () {
                  mostrarMensagem(context, 'Os jogos estão a caminho!');
                },
              ),

              const SizedBox(height: 25),

              // BOTÃO "Voltar ao início"
              // Navigator.pop fecha este ecrã e volta ao anterior.
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Voltar ao início'),
                  style: TextButton.styleFrom(foregroundColor: roxo),
                ),
              ),

              const SizedBox(height: 15),

              const Center(
                child: Text(
                  'Aprender, crescer e florescer 🌷',
                  style: TextStyle(color: roxo, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// CARTÕES DAS ATIVIDADES
// ==========================================
// "Molde" de cada cartão colorido do menu principal.
// Se mudares tamanhos, bordas ou cantos AQUI, mudam em
// todos os cartões de uma vez. Para mudar só um cartão
// (texto, emoji, cor), vai à HomePage lá em cima.

class CartaoAtividade extends StatelessWidget {
  final String titulo; // texto em negrito
  final String descricao; // texto pequeno por baixo
  final String emoji; // o emoji dentro do quadradinho branco
  final Color cor; // a cor de fundo do cartão
  final VoidCallback aoClicar; // o que acontece ao tocar

  const CartaoAtividade({
    super.key,
    required this.titulo,
    required this.descricao,
    required this.emoji,
    required this.cor,
    required this.aoClicar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: aoClicar,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18), // espaço dentro do cartão
          decoration: BoxDecoration(
            color: cor, // a cor que foi escolhida na HomePage
            borderRadius: BorderRadius.circular(25), // cantos redondos
            // Borda branca à volta do cartão.
            border: Border.all(
              color: Colors.white,
              width: 2, // grossura da borda
            ),
          ),
          child: Row(
            children: [
              // QUADRADINHO BRANCO COM O EMOJI
              Container(
                width: 58, // largura do quadradinho
                height: 58, // altura do quadradinho
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  // Branco meio transparente (0.65 = 65% opaco).
                  color: Colors.white.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 32), // tamanho do emoji
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: texto,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      descricao,
                      style: const TextStyle(fontSize: 12, color: texto),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: roxo,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
