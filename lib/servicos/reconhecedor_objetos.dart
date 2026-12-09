import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

import '../dados/palavras.dart';
import 'reconhecedor_gemini.dart';

// ==========================================
// RECONHECEDOR DE OBJETOS
// ==========================================
// Esta classe decide QUAL inteligência artificial usar:
//
//   1. GEMINI (internet) - o mais inteligente.
//      Só é usado se a chave estiver configurada.
//   2. GOOGLE ML KIT (dentro do telemóvel) - funciona
//      sem internet, mas conhece menos objetos.
//      É usado quando não há chave ou não há internet.
//
// O ecrã da câmara não precisa de saber qual foi usado:
// chama sempre reconhecer() e recebe uma Palavra.

class ReconhecedorObjetos {
  final ReconhecedorGemini _gemini = ReconhecedorGemini();

  // confidenceThreshold = 0.7 significa que o ML Kit só
  // nos dá respostas em que tem pelo menos 70% de certeza.
  // (Antes estava 0.5 e aparecia muita palavra errada.)
  final ImageLabeler _labeler = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.7),
  );

  /// Analisa a fotografia e devolve a palavra em português.
  /// Devolve null se não reconhecer nada com segurança.
  Future<Palavra?> reconhecer(String caminhoFoto) async {
    if (ReconhecedorGemini.temChave) {
      try {
        return await _gemini.reconhecer(caminhoFoto);
      } catch (erro) {
        // Sem internet ou outro problema: usamos o ML Kit.
        debugPrint('Gemini falhou, a usar o ML Kit: $erro');
      }
    }
    return _reconhecerComMlKit(caminhoFoto);
  }

  Future<Palavra?> _reconhecerComMlKit(String caminhoFoto) async {
    final imagem = InputImage.fromFilePath(caminhoFoto);

    // O ML Kit devolve uma lista de "etiquetas" (labels),
    // por exemplo: Chair (92%), Room (81%), Wood (75%).
    final List<ImageLabel> etiquetas = await _labeler.processImage(imagem);

    // Ordenamos da mais certa para a menos certa.
    etiquetas.sort((a, b) => b.confidence.compareTo(a.confidence));

    // Só olhamos para as 3 etiquetas mais certas. Antes
    // procurávamos na lista toda e às vezes aparecia uma
    // palavra que não tinha nada a ver com a foto.
    for (final etiqueta in etiquetas.take(3)) {
      final palavra = dicionarioPalavras[etiqueta.label];
      if (palavra != null) {
        return palavra;
      }
    }

    // Para uma criança que está a aprender, é melhor dizer
    // "não sei" do que ensinar a palavra errada.
    return null;
  }

  /// Liberta a memória usada pelo ML Kit quando
  /// saímos do ecrã.
  void fechar() {
    _labeler.close();
  }
}
