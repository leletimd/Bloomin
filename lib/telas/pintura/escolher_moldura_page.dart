import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../componentes/celebracao.dart';
import '../../tema/cores.dart';
import '../bichinhos/bichinho_desenho.dart';
import '../bichinhos/estado_bichinhos.dart';
import '../bichinhos/precos.dart';
import 'galeria_armazenamento.dart';
import 'molduras.dart';

// ==========================================
// ESCOLHER A MOLDURA
// ==========================================
// Depois de carregar em OK, a criança escolhe uma
// das 4 molduras e guarda a pintura na galeria.
//
// ONDE MUDAR AS COISAS:
//   - Título "Escolhe uma moldura"     -> "cabecalho", no build()
//   - Tamanho da pintura no ecrã       -> "quadro" (width: 340)
//   - Botão "Guardar na galeria"       -> "botaoGuardar"
//   - Mensagem depois de guardar       -> _guardar() (o SnackBar)
//   - Estrelinhas e moedas ao guardar  -> _guardar() (mostrarCelebracao)
//   - Cartões pequenos das molduras    -> _opcao(), no fim
//   - O aspeto das molduras em si      -> molduras.dart

class EscolherMolduraPage extends StatefulWidget {
  /// A imagem da pintura que a criança fez.
  final ui.Image pintura;

  /// O desenho escolhido e os riscos, para dar para
  /// continuar a pintar mais tarde.
  final Map<String, dynamic> dados;

  /// Se a pintura veio da galeria, o ficheiro antigo
  /// (que é trocado pela versão nova) e a sua moldura.
  final File? ficheiroOriginal;
  final TipoMoldura? molduraInicial;

  const EscolherMolduraPage({
    super.key,
    required this.pintura,
    required this.dados,
    this.ficheiroOriginal,
    this.molduraInicial,
  });

  @override
  State<EscolherMolduraPage> createState() => _EscolherMolduraPageState();
}

class _EscolherMolduraPageState extends State<EscolherMolduraPage> {
  // Uma "etiqueta" que marca o quadro (pintura + moldura), para
  // depois conseguirmos tirar-lhe uma "fotografia" e guardá-la.
  final _chaveQuadro = GlobalKey();
  // A moldura escolhida. Se a pintura não tiver moldura antiga,
  // começa na de MADEIRA (troca por TipoMoldura.flores, etc.
  // para começar noutra).
  late TipoMoldura _escolhida = widget.molduraInicial ?? TipoMoldura.madeira;
  // true enquanto está a guardar (para não guardar duas vezes).
  bool _aGuardar = false;

  @override
  void dispose() {
    widget.pintura.dispose();
    super.dispose();
  }

  // A pintura em forma de "widget", pronta a pôr dentro da moldura.
  Widget get _imagem => RawImage(image: widget.pintura, fit: BoxFit.cover);

  // Corre ao tocar em "Guardar na galeria".
  Future<void> _guardar() async {
    if (_aGuardar) return;
    setState(() => _aGuardar = true);

    // 1. "Fotografa" o quadro (pintura + moldura) tal como está
    //    no ecrã. pixelRatio: 3 = imagem 3 vezes maior, com mais
    //    qualidade.
    final fronteira =
        _chaveQuadro.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final quadro = await fronteira.toImage(pixelRatio: 3);
    final png = await quadro.toByteData(format: ui.ImageByteFormat.png);
    quadro.dispose();

    // 2. Guarda a imagem e os dados (riscos + moldura) no telemóvel.
    final dados = {...widget.dados, 'moldura': _escolhida.name};
    await GaleriaArmazenamento.guardar(
      png!.buffer.asUint8List(),
      jsonEncode(dados),
    );
    // Se estava a alterar uma pintura antiga, a nova fica no lugar dela.
    if (widget.ficheiroOriginal != null) {
      await GaleriaArmazenamento.apagar(widget.ficheiroOriginal!);
    }

    // 3. Ganha moedas para o Bloo e a Min (valores e limite por
    //    dia em lib/telas/bichinhos/precos.dart). "ganhou" fica
    //    false se hoje já se ganhou com outra pintura.
    final ganhou = await EstadoBichinhos.instancia.ganhar(recompensaPintura);

    // 4. Estrelinhas e confetes 🎉 (com as moedas só se ganhou),
    //    a mensagem de sucesso (podes mudar a frase) e volta ao
    //    ecrã anterior.
    if (!mounted) return;
    mostrarCelebracao(
      context,
      mensagem: ganhou ? '+${recompensaPintura.moedas} 🪙' : null,
      // O Bloo ou a Min em festa (ou com o coração, se hoje já ganhou).
      imagem: imagemDeUmBichinho(ganhou ? Reacao.festa : Reacao.coracao),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Que obra de arte! Guardada na galeria 🎉'),
        backgroundColor: roxo,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    // true se o telemóvel estiver deitado (na horizontal).
    final deitado = MediaQuery.orientationOf(context) == Orientation.landscape;

    // Primeiro preparamos as 4 partes do ecrã (cabeçalho, quadro,
    // opções e botão) e no fim arrumamo-las conforme o telemóvel
    // está de pé ou deitado.

    // Seta para voltar + título
    final cabecalho = Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: roxo, size: 28),
          ),
          const Expanded(
            child: Text(
              'Escolhe uma moldura 🖼️',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: texto,
              ),
            ),
          ),
        ],
      ),
    );

    // Pintura com a moldura escolhida
    final quadro = Padding(
      padding: const EdgeInsets.all(14),
      child: Center(
        // scaleDown = se não couber, encolhe (mas nunca aumenta).
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 340, // largura da pintura com moldura
            // RepaintBoundary marca a parte que vai ser "fotografada".
            child: RepaintBoundary(
              key: _chaveQuadro,
              // Animação suave quando se troca de moldura.
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Moldura(
                  key: ValueKey(_escolhida),
                  tipo: _escolhida,
                  child: _imagem,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // As 4 molduras (um cartão pequeno para cada uma, lado a lado).
    final opcoes = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (final tipo in TipoMoldura.values) Expanded(child: _opcao(tipo)),
        ],
      ),
    );

    // Botão "Guardar na galeria"
    final botaoGuardar = Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          // Enquanto guarda, o botão fica desligado (null).
          onPressed: _aGuardar ? null : _guardar,
          icon: const Icon(Icons.favorite_rounded),
          label: Text(
            // Texto enquanto guarda : texto normal
            _aGuardar ? 'A guardar...' : 'Guardar na galeria',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: roxo, // cor do botão
            foregroundColor: Colors.white, // cor do texto e do ícone
            // vertical: 16 = altura do botão (espaço em cima e em baixo)
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: deitado
            // Telemóvel deitado: pintura à esquerda, molduras à direita.
            ? Row(
                children: [
                  Expanded(child: quadro),
                  SizedBox(
                    width: 380, // largura da coluna da direita
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          cabecalho,
                          const SizedBox(height: 12),
                          opcoes,
                          botaoGuardar,
                        ],
                      ),
                    ),
                  ),
                ],
              )
            // Telemóvel de pé: tudo de cima para baixo.
            : Column(
                children: [
                  cabecalho,
                  Expanded(child: quadro),
                  opcoes,
                  botaoGuardar,
                ],
              ),
      ),
    );
  }

  // Um cartão pequeno com uma moldura em miniatura e o nome.
  // Ao tocar, essa moldura passa a ser a escolhida.
  Widget _opcao(TipoMoldura tipo) {
    final escolhida = tipo == _escolhida;
    return GestureDetector(
      onTap: () => setState(() => _escolhida = tipo),
      // AnimatedContainer = muda de cor/borda com uma animação suave.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          // Cor de fundo: amarelo se estiver escolhida, branco se não.
          color: escolhida ? amarelo : Colors.white,
          borderRadius: BorderRadius.circular(18),
          // Borda: roxa e grossa se escolhida; lilás e fina se não.
          border: Border.all(
            color: escolhida ? roxo : lilas,
            width: escolhida ? 3 : 1.5,
          ),
        ),
        child: Column(
          children: [
            SizedBox(
              width: 64, // tamanho da miniatura da moldura
              child: Moldura(tipo: tipo, child: _imagem),
            ),
            const SizedBox(height: 5),
            Text(
              tipo.nome,
              style: TextStyle(
                fontSize: 12,
                color: texto,
                fontWeight: escolhida ? FontWeight.w900 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
