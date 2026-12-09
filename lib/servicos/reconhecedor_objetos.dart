import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

import '../dados/palavras.dart';

// ==========================================
// RECONHECEDOR DE OBJETOS (Google ML Kit)
// ==========================================
// Esta classe recebe o caminho de uma fotografia e
// pergunta ao Google ML Kit o que está na imagem.
//
// O ML Kit funciona DENTRO do telemóvel (offline):
// a fotografia nunca é enviada para a internet,
// o que é importante numa app para crianças.

class ReconhecedorObjetos {
  // confidenceThreshold = 0.5 significa que só
  // aceitamos respostas em que o ML Kit tem pelo
  // menos 50% de certeza.
  final ImageLabeler _labeler = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.5),
  );

  /// Analisa a fotografia e devolve a palavra em português.
  /// Devolve null se não reconhecer nada que conheçamos.
  Future<Palavra?> reconhecer(String caminhoFoto) async {
    final imagem = InputImage.fromFilePath(caminhoFoto);

    // O ML Kit devolve uma lista de "etiquetas" (labels),
    // por exemplo: Chair (92%), Room (71%), Wood (55%).
    final List<ImageLabel> etiquetas = await _labeler.processImage(imagem);

    // Ordenamos da mais certa para a menos certa.
    etiquetas.sort((a, b) => b.confidence.compareTo(a.confidence));

    // Escolhemos a primeira etiqueta que existe no
    // nosso dicionário em português.
    for (final etiqueta in etiquetas) {
      final palavra = dicionarioPalavras[etiqueta.label];
      if (palavra != null) {
        return palavra;
      }
    }

    return null;
  }

  /// Liberta a memória usada pelo ML Kit quando
  /// saímos do ecrã.
  void fechar() {
    _labeler.close();
  }
}
