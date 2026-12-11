import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../dados/palavras.dart';

// ==========================================
// RECONHECEDOR COM GEMINI (IA do Google, na internet)
// ==========================================
// O Gemini é uma IA muito maior do que o ML Kit.
// Em vez de escolher entre ~400 nomes em inglês, ele
// "olha" para a fotografia e responde diretamente em
// português, já com a separação silábica e um emoji.
//
// Diferenças em relação ao ML Kit:
//   + reconhece muito mais objetos e erra menos
//   + responde já em português (não precisa do dicionário)
//   - precisa de internet
//   - precisa de uma chave (API key) gratuita do Google
//   - a fotografia é enviada para os servidores do Google
//
// A CHAVE NÃO ESTÁ ESCRITA NO CÓDIGO. Ela é lida do
// ficheiro chave_gemini.json (que não vai para o GitHub)
// quando a app é executada com:
//   flutter run --dart-define-from-file=chave_gemini.json

class ReconhecedorGemini {
  /// A chave vem do ficheiro chave_gemini.json.
  /// Se a app for executada sem esse ficheiro, fica vazia.
  static const String _chave = String.fromEnvironment('GEMINI_API_KEY');

  /// "gemini-flash-latest" aponta sempre para o modelo Flash
  /// mais recente, que é rápido e tem plano gratuito.
  static const String _modelo = 'gemini-flash-latest';

  /// Diz se a chave foi configurada.
  static bool get temChave => _chave.isNotEmpty;

  // As instruções que damos à IA. É como explicar a
  // tarefa a uma pessoa.
  static const String _instrucoes = '''
És o assistente de uma aplicação educativa para crianças pequenas em Portugal.
Olha para a fotografia e identifica o objeto principal (o que está mais no centro ou maior).
Responde com o nome simples desse objeto em português de Portugal, uma palavra que uma criança de 4 a 7 anos conheça (ex.: CADEIRA, CANETA, LIVRO, MESA, GATO).
Usa o singular e sem artigo. Separa a palavra em sílabas segundo as regras do português.
Escolhe um emoji que represente o objeto.
Se não tiveres a certeza do que é, se a imagem estiver muito desfocada, ou se o conteúdo não for adequado para crianças, devolve "palavra": null.
''';

  /// Envia a fotografia ao Gemini e devolve a palavra.
  /// Devolve null se o Gemini não souber o que é.
  /// Lança um erro se não houver internet ou a chave falhar.
  Future<Palavra?> reconhecer(String caminhoFoto) async {
    // 1. Ler a fotografia e transformá-la em texto (base64),
    //    porque o pedido à internet só aceita texto.
    final bytes = await File(caminhoFoto).readAsBytes();
    final fotoEmTexto = base64Encode(bytes);

    // 2. Montar o pedido. O "responseSchema" obriga o Gemini
    //    a responder sempre no mesmo formato (JSON).
    final pedido = {
      'contents': [
        {
          'parts': [
            {'text': _instrucoes},
            {
              'inline_data': {
                'mime_type': _tipoImagem(caminhoFoto),
                'data': fotoEmTexto,
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.1, // respostas mais "certinhas"
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'palavra': {'type': 'STRING', 'nullable': true},
            'silabas': {
              'type': 'ARRAY',
              'items': {'type': 'STRING'},
            },
            'emoji': {'type': 'STRING'},
          },
          'required': ['palavra', 'silabas', 'emoji'],
        },
      },
    };

    // 3. Enviar para o Google (espera no máximo 20 segundos).
    final resposta = await http
        .post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/'
            '$_modelo:generateContent',
          ),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _chave,
          },
          body: jsonEncode(pedido),
        )
        .timeout(const Duration(seconds: 20));

    if (resposta.statusCode != 200) {
      throw Exception(
        'Gemini respondeu ${resposta.statusCode}: ${resposta.body}',
      );
    }

    // 4. Ler a resposta. O texto do Gemini vem "embrulhado"
    //    dentro de candidates -> content -> parts -> text.
    final dados = jsonDecode(resposta.body);
    final textoResposta =
        dados['candidates'][0]['content']['parts'][0]['text'] as String;
    final json = jsonDecode(textoResposta);

    final nome = json['palavra'];
    if (nome == null || (nome as String).trim().isEmpty) {
      return null;
    }

    final silabas = (json['silabas'] as List)
        .map((s) => s.toString().toUpperCase())
        .toList();

    return Palavra(
      nome.toUpperCase(),
      silabas.isEmpty ? [nome.toUpperCase()] : silabas,
      (json['emoji'] as String?) ?? '✨',
    );
  }

  /// Descobre o tipo da imagem pela extensão do ficheiro.
  String _tipoImagem(String caminho) {
    final c = caminho.toLowerCase();
    if (c.endsWith('.png')) return 'image/png';
    if (c.endsWith('.webp')) return 'image/webp';
    if (c.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }
}
