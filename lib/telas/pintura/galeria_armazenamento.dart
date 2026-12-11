import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

// ==========================================
// GUARDAR OS DESENHOS NO TELEMÓVEL
// ==========================================
// Cada pintura é guardada em 2 ficheiros, na pasta
// "galeria" da app:
//  - desenho_XXXX.png  -> a imagem já com a moldura
//  - desenho_XXXX.json -> os riscos, o desenho e a moldura,
//                         para dar para continuar a pintar.
//
// O "XXXX" é um número feito a partir da data e hora,
// por isso cada desenho tem um nome diferente.
//
// "static" quer dizer que estas funções se usam diretamente,
// por exemplo: GaleriaArmazenamento.listar()
// "async"/"await" = a função demora um bocadinho (ler ou
// escrever ficheiros) e a app espera pelo resultado.
//
// Este ficheiro não tem nada visual: não há cores nem textos
// para mudar aqui.

class GaleriaArmazenamento {
  // Devolve a pasta "galeria" dentro da app (cria-a se não existir).
  static Future<Directory> _pasta() async {
    final documentos = await getApplicationDocumentsDirectory();
    final pasta = Directory('${documentos.path}/galeria');
    if (!await pasta.exists()) {
      await pasta.create(recursive: true);
    }
    return pasta;
  }

  // A partir do ficheiro .png, descobre o .json com o mesmo nome
  // (troca o fim ".png" por ".json").
  static File _ficheiroDados(File png) =>
      File(png.path.replaceFirst(RegExp(r'\.png$'), '.json'));

  /// Guarda uma pintura nova: a imagem (png) e os dados (json).
  static Future<File> guardar(Uint8List png, String dadosJson) async {
    final pasta = await _pasta();
    final nome = 'desenho_${DateTime.now().millisecondsSinceEpoch}';
    final imagem = File('${pasta.path}/$nome.png');
    await File('${pasta.path}/$nome.json').writeAsString(dadosJson);
    return imagem.writeAsBytes(png);
  }

  /// Os desenhos mais recentes aparecem primeiro.
  static Future<List<File>> listar() async {
    final pasta = await _pasta();
    final ficheiros = await pasta
        .list()
        .where((f) => f is File && f.path.endsWith('.png'))
        .cast<File>()
        .toList();
    // Ordena pelo nome ao contrário: como o nome tem a hora,
    // os mais novos ficam primeiro.
    ficheiros.sort((a, b) => b.path.compareTo(a.path));
    return ficheiros;
  }

  /// Os riscos guardados de uma pintura (ou null se a
  /// pintura é antiga e não tem esses dados).
  static Future<Map<String, dynamic>?> lerDados(File png) async {
    final dados = _ficheiroDados(png);
    if (!await dados.exists()) return null;
    return jsonDecode(await dados.readAsString()) as Map<String, dynamic>;
  }

  /// Apaga uma pintura (os dois ficheiros, o .png e o .json).
  static Future<void> apagar(File png) async {
    for (final f in [png, _ficheiroDados(png)]) {
      if (await f.exists()) await f.delete();
    }
  }
}
