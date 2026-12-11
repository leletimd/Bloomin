import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:path_provider/path_provider.dart';

import '../dados/palavras.dart';
import '../dados/palavras_imagenet.dart';
import 'reconhecedor_gemini.dart';

// ==========================================
// RECONHECEDOR DE OBJETOS (Google ML Kit)
// ==========================================
// Se a chave do Gemini estiver no ficheiro chave_gemini.json,
// usamos primeiro o GEMINI (IA do Google na internet, a mais
// precisa). Sem chave ou sem internet, usamos DOIS "cérebros"
// que estão dentro do telemóvel:
//
//   1. EfficientNet-Lite4: um modelo de IA maior, que
//      conhece 1000 categorias de objetos e animais.
//      Fica em assets/modelos/efficientnet_lite4.tflite.
//   2. Modelo base do ML Kit: conhece ~400 categorias
//      mais gerais. Só é usado se o primeiro não souber.
//
// Para uma criança que está a aprender, é melhor dizer
// "não sei" do que ensinar a palavra errada. Por isso
// só aceitamos respostas em que a IA tem bastante certeza.

// ONDE MEXER PARA A IA SER MAIS OU MENOS EXIGENTE:
//   - confidenceThreshold: 0.7 (modelo base)  -> 0.7 = 70% de certeza
//   - _certezaMinima = 0.25 (modelo grande)   -> 0.25 = 25% de certeza
//   Números MAIORES = a IA diz "não sei" mais vezes, mas erra menos.
//   Números MAIS PEQUENOS = adivinha mais vezes, mas erra mais.

class ReconhecedorObjetos {
  final ReconhecedorGemini _gemini = ReconhecedorGemini();

  // Modelo base do ML Kit: só respostas com 70% de certeza.
  final ImageLabeler _labelerBase = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.7),
  );

  // O modelo EfficientNet é criado só quando for preciso
  // (na primeira foto), porque tem de ser copiado primeiro.
  ImageLabeler? _labelerGrande;

  /// Certeza mínima (de 0 a 1) para aceitarmos uma
  /// resposta do modelo EfficientNet.
  static const double _certezaMinima = 0.25;

  /// Analisa a fotografia e devolve a palavra em português.
  /// Devolve null se não reconhecer nada com segurança.
  Future<Palavra?> reconhecer(String caminhoFoto) async {
    // 0. Se a chave do Gemini estiver configurada, usamos
    //    primeiro o Gemini (IA na internet, muito mais precisa).
    if (ReconhecedorGemini.temChave) {
      try {
        return await _gemini.reconhecer(caminhoFoto);
      } catch (erro) {
        // Sem internet ou outro problema: usamos as IAs
        // que estão dentro do telemóvel.
        debugPrint('Gemini falhou, a usar o telemóvel: $erro');
      }
    }

    // Preparamos a foto no formato que o ML Kit entende.
    final imagem = InputImage.fromFilePath(caminhoFoto);

    // 1. Tentamos primeiro o modelo grande (EfficientNet).
    //    Se ele souber, devolvemos logo a palavra.
    // 2. Se não souber, tentamos o modelo base do ML Kit.
    final palavra = await _reconhecerComModeloGrande(imagem);
    if (palavra != null) return palavra;

    return _reconhecerComModeloBase(imagem);
  }

  // ------------------------------------------
  // 1. MODELO GRANDE (EfficientNet, 1000 categorias)
  // ------------------------------------------
  Future<Palavra?> _reconhecerComModeloGrande(InputImage imagem) async {
    _labelerGrande ??= ImageLabeler(
      options: LocalLabelerOptions(
        modelPath: await _copiarModelo(
          'assets/modelos/efficientnet_lite4.tflite',
        ),
        confidenceThreshold: 0.05,
        maxCount: 5, // as 5 respostas mais prováveis
      ),
    );

    final etiquetas = await _labelerGrande!.processImage(imagem);

    // Mostra no terminal o que a IA "pensou" (útil para testar).
    for (final e in etiquetas) {
      debugPrint(
        '[Bloomin IA] ${e.label}: '
        '${(e.confidence * 100).toStringAsFixed(0)}%',
      );
    }

    // Várias categorias podem dar a mesma palavra
    // (ex.: "folding chair" 30% + "rocking chair" 20%).
    // Somamos a certeza de cada palavra portuguesa:
    // CADEIRA fica com 50%.
    final Map<String, double> somaPorPalavra = {};
    final Map<String, Palavra> palavras = {};
    for (final e in etiquetas) {
      final p = palavraImageNet(e.index, e.label);
      if (p == null) continue;
      somaPorPalavra[p.nome] = (somaPorPalavra[p.nome] ?? 0) + e.confidence;
      palavras[p.nome] ??= p;
    }

    // Escolhemos a palavra com mais certeza.
    String? melhor;
    double melhorCerteza = 0;
    somaPorPalavra.forEach((nome, certeza) {
      if (certeza > melhorCerteza) {
        melhor = nome;
        melhorCerteza = certeza;
      }
    });

    if (melhor == null || melhorCerteza < _certezaMinima) return null;
    return palavras[melhor];
  }

  // ------------------------------------------
  // 2. MODELO BASE DO ML KIT (reserva)
  // ------------------------------------------
  Future<Palavra?> _reconhecerComModeloBase(InputImage imagem) async {
    // Pedimos ao ML Kit as "etiquetas" (nomes em inglês) da foto
    // e ordenamo-las da mais certa para a menos certa.
    final etiquetas = await _labelerBase.processImage(imagem);
    etiquetas.sort((a, b) => b.confidence.compareTo(a.confidence));

    // Só olhamos para as 3 respostas mais certas.
    for (final etiqueta in etiquetas.take(3)) {
      final palavra = dicionarioPalavras[etiqueta.label];
      if (palavra != null) return palavra;
    }
    return null;
  }

  /// O ML Kit só consegue abrir o modelo a partir de um
  /// ficheiro normal do telemóvel. Os "assets" ficam dentro
  /// da app, por isso copiamos o modelo para uma pasta da
  /// app (só na primeira vez).
  Future<String> _copiarModelo(String asset) async {
    final pasta = await getApplicationSupportDirectory();
    final ficheiro = File('${pasta.path}/${asset.split('/').last}');
    if (!await ficheiro.exists()) {
      final dados = await rootBundle.load(asset);
      await ficheiro.writeAsBytes(
        dados.buffer.asUint8List(dados.offsetInBytes, dados.lengthInBytes),
      );
    }
    return ficheiro.path;
  }

  /// Liberta a memória usada pelo ML Kit quando
  /// saímos do ecrã.
  void fechar() {
    _labelerBase.close();
    _labelerGrande?.close();
  }
}
