// ==========================================
// ECRÃ DO PIN (TECLADO DOS PAIS)
// ==========================================
// Um teclado grande com os números 0 a 9 e 4 bolinhas em cima.
// Quase não tem texto: os ícones dizem o que fazer.
//
// Funciona de duas maneiras:
//   ModoPin.entrar -> pede o PIN e diz se está certo.
//   ModoPin.criar  -> pede um PIN novo DUAS vezes (para confirmar)
//                     e guarda-o.
//
// Para usar noutro ecrã:  bool ok = await pedirPin(context);

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../servicos/controlo_parental.dart';
import '../../tema/cores.dart';

enum ModoPin { entrar, criar }

/// Abre o teclado e devolve true se os pais acertarem no PIN
/// (ou, no modo criar, se o PIN novo ficar guardado).
Future<bool> pedirPin(
  BuildContext context, {
  ModoPin modo = ModoPin.entrar,
}) async {
  final ok = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => PinPage(modo: modo)),
  );
  return ok ?? false;
}

class PinPage extends StatefulWidget {
  final ModoPin modo;
  const PinPage({super.key, required this.modo});

  @override
  State<PinPage> createState() => _PinPageState();
}

class _PinPageState extends State<PinPage> with SingleTickerProviderStateMixin {
  final controlo = ControloParental.instancia;

  String digitado = ''; // os números já tocados
  String? primeiro; // no modo criar: o PIN da 1.ª vez
  bool errado = false; // pinta as bolinhas de vermelho

  // Animação de "abanar" quando o PIN está errado.
  late final AnimationController abanar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  // Relógio para a contagem quando o teclado está bloqueado.
  Timer? relogio;

  @override
  void initState() {
    super.initState();
    _vigiarBloqueio();
  }

  @override
  void dispose() {
    abanar.dispose();
    relogio?.cancel();
    super.dispose();
  }

  void _vigiarBloqueio() {
    relogio?.cancel();
    if (controlo.segundosEmEspera == 0) return;
    relogio = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (controlo.segundosEmEspera == 0) relogio?.cancel();
    });
  }

  void tocarNumero(int n) {
    if (controlo.segundosEmEspera > 0) return;
    if (digitado.length >= ControloParental.tamanhoPin) return;
    HapticFeedback.selectionClick();
    setState(() {
      errado = false;
      digitado += '$n';
    });
    if (digitado.length == ControloParental.tamanhoPin) {
      // Pequena pausa para se ver a 4.ª bolinha a encher.
      Future.delayed(const Duration(milliseconds: 150), _pinCompleto);
    }
  }

  void apagar() {
    if (digitado.isEmpty) return;
    setState(() => digitado = digitado.substring(0, digitado.length - 1));
  }

  Future<void> _pinCompleto() async {
    if (!mounted) return;

    if (widget.modo == ModoPin.entrar) {
      if (controlo.verificarPin(digitado)) {
        Navigator.pop(context, true);
      } else {
        _errou();
        _vigiarBloqueio();
      }
      return;
    }

    // MODO CRIAR
    if (primeiro == null) {
      // 1.ª vez: guarda e pede outra vez.
      setState(() {
        primeiro = digitado;
        digitado = '';
      });
    } else if (primeiro == digitado) {
      // 2.ª vez igual: guarda o PIN.
      await controlo.definirPin(digitado);
      if (mounted) Navigator.pop(context, true);
    } else {
      // Não são iguais: começa de novo.
      primeiro = null;
      _errou();
    }
  }

  void _errou() {
    HapticFeedback.heavyImpact();
    setState(() => errado = true);
    abanar.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => digitado = '');
    });
  }

  @override
  Widget build(BuildContext context) {
    final espera = controlo.segundosEmEspera;

    // 🔤 O ícone grande de cima muda conforme o passo.
    IconData iconeTopo;
    if (widget.modo == ModoPin.entrar) {
      iconeTopo = Icons.lock_rounded;
    } else if (primeiro == null) {
      iconeTopo = Icons.add_moderator_rounded; // criar
    } else {
      iconeTopo = Icons.replay_rounded; // repetir
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Botão ✕ para fechar sem entrar.
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context, false),
                icon: const Icon(Icons.close_rounded, color: roxo, size: 32),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 📏 Tamanho do ícone de cima.
                    Icon(iconeTopo, size: 64, color: lilas),
                    const SizedBox(height: 24),

                    // As bolinhas (abanam quando o PIN está errado).
                    AnimatedBuilder(
                      animation: abanar,
                      builder: (context, filho) {
                        final dx =
                            sin(abanar.value * pi * 6) *
                            14 *
                            (1 - abanar.value);
                        return Transform.translate(
                          offset: Offset(dx, 0),
                          child: filho,
                        );
                      },
                      child: _bolinhas(),
                    ),
                    const SizedBox(height: 28),

                    // Teclado bloqueado: mostra um relógio e os segundos.
                    if (espera > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 60),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.hourglass_top_rounded,
                              size: 48,
                              color: roxo,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$espera',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: roxo,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      _teclado(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bolinhas() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(ControloParental.tamanhoPin, (i) {
        final cheia = i < digitado.length;
        // 🎨 Cores das bolinhas: cheia, vazia e errada.
        final cor = errado ? Colors.redAccent : (cheia ? roxo : Colors.white);
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: cor,
            shape: BoxShape.circle,
            border: Border.all(
              color: errado ? Colors.redAccent : roxo,
              width: 2,
            ),
          ),
        );
      }),
    );
  }

  Widget _teclado() {
    // As linhas do teclado. null = espaço vazio, -1 = apagar.
    const linhas = [
      [1, 2, 3],
      [4, 5, 6],
      [7, 8, 9],
      [null, 0, -1],
    ];
    return Column(
      children: [
        for (final linha in linhas)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (final n in linha) _tecla(n)],
          ),
      ],
    );
  }

  Widget _tecla(int? n) {
    // 📏 Tamanho de cada tecla redonda.
    const tamanho = 76.0;
    Widget conteudo;
    VoidCallback? acao;
    if (n == null) {
      return const SizedBox(width: tamanho + 16, height: tamanho + 16);
    } else if (n == -1) {
      conteudo = const Icon(Icons.backspace_rounded, color: roxo, size: 28);
      acao = apagar;
    } else {
      conteudo = Text(
        '$n',
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: roxo,
        ),
      );
      acao = () => tocarNumero(n);
    }
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        // 🎨 Cor das teclas (a tecla de apagar não tem fundo).
        color: n == -1 ? Colors.transparent : Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: acao,
          child: SizedBox(
            width: tamanho,
            height: tamanho,
            child: Center(child: conteudo),
          ),
        ),
      ),
    );
  }
}
