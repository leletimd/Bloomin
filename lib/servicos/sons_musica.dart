import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

// ==========================================
// SONS DOS INSTRUMENTOS
// ==========================================
// Em vez de usar ficheiros de som descarregados da internet,
// a Bloomin CRIA os sons com matemática (síntese de som).
//
// Um som digital é só uma lista de números (amostras) entre -1 e 1.
// Tocamos 44 100 amostras por segundo. Por exemplo:
//  - uma onda seno a 440 vezes por segundo soa como a nota Lá;
//  - ruído aleatório que desaparece depressa soa como uma tarola.
//
// Os sons são gerados uma vez, guardados como ficheiros .wav
// no telemóvel e depois tocados com o pacote audioplayers.
//
// 📌 COMO MUDAR AS COISAS MAIS COMUNS:
//  - Volume de cada som   → procura "volume:" (0.85 = 85%)
//  - Duração de cada som  → procura "taxaAmostragem * 1.6" (1.6 s)
//  - Som mais "seco" ou com mais eco → os números "exp(-t * ...)":
//    número maior = o som acaba mais depressa.
//  ⚠️ Depois de mudar uma "receita", troca "sons_v1" por "sons_v2"
//  na classe Som (lá em baixo). Senão o telemóvel continua a usar
//  os ficheiros antigos que já tinha guardado.

const int taxaAmostragem = 44100;

/// Converte uma nota MIDI (60 = Dó central) na sua frequência em Hz.
double frequenciaDaNota(int notaMidi) {
  return 440.0 * pow(2, (notaMidi - 69) / 12);
}

// ------------------------------------------
// SÍNTESE: criar as amostras de cada som
// ------------------------------------------

class Sintetizador {
  /// PIANO: soma de várias ondas seno (a nota e os seus "harmónicos").
  /// O som começa forte e vai desaparecendo, como uma tecla de piano.
  static Float64List piano(double freq) {
    // ⏱ Duração: 1.6 segundos.
    final total = (taxaAmostragem * 1.6).round();
    final amostras = Float64List(total);
    // Força de cada harmónico (1x, 2x, 3x, 4x a frequência).
    const forcas = [1.0, 0.45, 0.22, 0.10];

    for (var i = 0; i < total; i++) {
      final t = i / taxaAmostragem;
      var valor = 0.0;
      for (var h = 0; h < forcas.length; h++) {
        final harmonico = h + 1;
        // Os harmónicos agudos desaparecem mais depressa.
        valor +=
            forcas[h] *
            sin(2 * pi * freq * harmonico * t) *
            exp(-t * (1.5 + harmonico * 1.3));
      }
      // Uma segunda onda ligeiramente desafinada dá um som mais "quente".
      valor += 0.25 * sin(2 * pi * freq * 1.003 * t) * exp(-t * 2.5);

      // Ataque: os primeiros 5 ms sobem devagar para não estalar.
      final ataque = min(1.0, t / 0.005);
      amostras[i] = valor * ataque;
    }
    return _acabar(amostras);
  }

  /// VIOLÃO: algoritmo de Karplus-Strong.
  /// Começamos com ruído (a corda a ser puxada) e repetimos esse
  /// ruído vezes sem conta, suavizando-o um bocadinho de cada vez.
  /// O resultado soa mesmo a uma corda a vibrar!
  static Float64List violao(double freq) {
    // ⏱ Duração: 2.2 segundos.
    final total = (taxaAmostragem * 2.2).round();
    final amostras = Float64List(total);
    final tamanho = (taxaAmostragem / freq).round();
    final aleatorio = Random(7);

    // A "corda": uma pequena memória cheia de ruído.
    final corda = Float64List(tamanho);
    for (var i = 0; i < tamanho; i++) {
      corda[i] = aleatorio.nextDouble() * 2 - 1;
    }
    // Suavizamos o ruído inicial para o som ficar mais doce.
    for (var passagem = 0; passagem < 2; passagem++) {
      for (var i = 0; i < tamanho; i++) {
        corda[i] = (corda[i] + corda[(i + 1) % tamanho]) / 2;
      }
    }

    var posicao = 0;
    for (var i = 0; i < total; i++) {
      final seguinte = (posicao + 1) % tamanho;
      amostras[i] = corda[posicao];
      // Média de duas amostras vizinhas x 0.996 = a corda perde energia.
      // (0.996 mais perto de 1 = a corda soa durante mais tempo.)
      corda[posicao] = (corda[posicao] + corda[seguinte]) * 0.5 * 0.996;
      posicao = seguinte;
    }
    return _acabar(amostras);
  }

  /// BATERIA: cada peça tem a sua "receita".
  static Float64List bateria(PecaBateria peca) {
    switch (peca) {
      case PecaBateria.bombo:
        // Onda grave que desce de 150 Hz para 50 Hz muito depressa.
        return _tambor(
          duracao: 0.6,
          freqInicio: 150,
          freqFim: 48,
          velocidadeQueda: 30,
          decaimento: 7,
        );
      case PecaBateria.tomAgudo:
        return _tambor(
          duracao: 0.5,
          freqInicio: 300,
          freqFim: 200,
          velocidadeQueda: 12,
          decaimento: 9,
        );
      case PecaBateria.tomGrave:
        return _tambor(
          duracao: 0.7,
          freqInicio: 170,
          freqFim: 105,
          velocidadeQueda: 10,
          decaimento: 7,
        );
      case PecaBateria.tarola:
        // Ruído (as molas da tarola) + um tom curto (a pele).
        final total = (taxaAmostragem * 0.35).round();
        final amostras = Float64List(total);
        final aleatorio = Random(3);
        for (var i = 0; i < total; i++) {
          final t = i / taxaAmostragem;
          final ruido = (aleatorio.nextDouble() * 2 - 1) * exp(-t * 16);
          final pele = sin(2 * pi * 185 * t) * exp(-t * 28);
          amostras[i] = ruido * 0.7 + pele * 0.6;
        }
        return _acabar(amostras);
      case PecaBateria.pratoChoque:
        return _prato(duracao: 0.18, decaimento: 35, semente: 5);
      case PecaBateria.prato:
        return _prato(duracao: 1.6, decaimento: 2.6, semente: 9);
    }
  }

  static Float64List _tambor({
    required double duracao,
    required double freqInicio,
    required double freqFim,
    required double velocidadeQueda,
    required double decaimento,
  }) {
    final total = (taxaAmostragem * duracao).round();
    final amostras = Float64List(total);
    var fase = 0.0;
    for (var i = 0; i < total; i++) {
      final t = i / taxaAmostragem;
      final freq = freqFim + (freqInicio - freqFim) * exp(-t * velocidadeQueda);
      fase += 2 * pi * freq / taxaAmostragem;
      amostras[i] = sin(fase) * exp(-t * decaimento);
    }
    return _acabar(amostras);
  }

  static Float64List _prato({
    required double duracao,
    required double decaimento,
    required int semente,
  }) {
    final total = (taxaAmostragem * duracao).round();
    final amostras = Float64List(total);
    final aleatorio = Random(semente);
    var anterior = 0.0;
    for (var i = 0; i < total; i++) {
      final t = i / taxaAmostragem;
      final ruido = aleatorio.nextDouble() * 2 - 1;
      // Subtrair a amostra anterior deixa passar só os sons agudos.
      final agudo = ruido - anterior;
      anterior = ruido;
      amostras[i] = agudo * exp(-t * decaimento);
    }
    // 🔊 Os pratos ficam a 55% do volume, para não ferirem os ouvidos.
    return _acabar(amostras, volume: 0.55);
  }

  /// Ajusta o volume e suaviza o fim para o som não "estalar".
  // 🔊 volume = 0.85 quer dizer 85% do volume máximo.
  static Float64List _acabar(Float64List amostras, {double volume = 0.85}) {
    var maximo = 0.0;
    for (final a in amostras) {
      maximo = max(maximo, a.abs());
    }
    final ganho = maximo == 0 ? 0.0 : volume / maximo;
    final fimSuave = min(amostras.length, (taxaAmostragem * 0.03).round());
    for (var i = 0; i < amostras.length; i++) {
      amostras[i] *= ganho;
      final queFalta = amostras.length - i;
      if (queFalta < fimSuave) amostras[i] *= queFalta / fimSuave;
    }
    return amostras;
  }

  /// Transforma as amostras num ficheiro WAV (16 bits, mono).
  static Uint8List criarWav(Float64List amostras) {
    final dados = ByteData(44 + amostras.length * 2);
    void texto(int pos, String s) {
      for (var i = 0; i < s.length; i++) {
        dados.setUint8(pos + i, s.codeUnitAt(i));
      }
    }

    texto(0, 'RIFF');
    dados.setUint32(4, 36 + amostras.length * 2, Endian.little);
    texto(8, 'WAVE');
    texto(12, 'fmt ');
    dados.setUint32(16, 16, Endian.little); // tamanho do bloco fmt
    dados.setUint16(20, 1, Endian.little); // PCM
    dados.setUint16(22, 1, Endian.little); // 1 canal (mono)
    dados.setUint32(24, taxaAmostragem, Endian.little);
    dados.setUint32(28, taxaAmostragem * 2, Endian.little);
    dados.setUint16(32, 2, Endian.little);
    dados.setUint16(34, 16, Endian.little); // 16 bits
    texto(36, 'data');
    dados.setUint32(40, amostras.length * 2, Endian.little);
    for (var i = 0; i < amostras.length; i++) {
      final valor = (amostras[i].clamp(-1.0, 1.0) * 32767).round();
      dados.setInt16(44 + i * 2, valor, Endian.little);
    }
    return dados.buffer.asUint8List();
  }
}

// As 6 peças da bateria (os nomes usados no código).
enum PecaBateria { bombo, tarola, pratoChoque, prato, tomAgudo, tomGrave }

// ------------------------------------------
// TOCAR: um "Som" pronto a tocar a qualquer momento
// ------------------------------------------

class Som {
  // Usamos 2 leitores por som. Assim, se a criança carregar
  // muito depressa, o som anterior não é cortado logo.
  final List<AudioPlayer> _leitores;
  int _proximo = 0;

  Som._(this._leitores);

  /// Cria (ou reaproveita) o ficheiro .wav e prepara os leitores.
  /// [nome] identifica o ficheiro; [gerar] só corre se ele ainda não existir.
  static Future<Som> carregar(String nome, Float64List Function() gerar) async {
    final pasta = await getApplicationSupportDirectory();
    // "v1" no nome: se mudarmos a receita dos sons, mudamos para v2.
    final ficheiro = File('${pasta.path}/sons_v1/$nome.wav');
    if (!await ficheiro.exists()) {
      await ficheiro.parent.create(recursive: true);
      await ficheiro.writeAsBytes(Sintetizador.criarWav(gerar()));
    }

    final leitores = <AudioPlayer>[];
    for (var i = 0; i < 2; i++) {
      final leitor = AudioPlayer();
      // lowLatency = modo rápido, próprio para sons curtos de jogos.
      await leitor.setPlayerMode(PlayerMode.lowLatency);
      await leitor.setReleaseMode(ReleaseMode.stop);
      await leitor.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers)
            .build(),
      );
      await leitor.setSourceDeviceFile(ficheiro.path);
      leitores.add(leitor);
    }
    return Som._(leitores);
  }

  Future<void> tocar() async {
    final leitor = _leitores[_proximo];
    _proximo = (_proximo + 1) % _leitores.length;
    // Parar primeiro faz o som recomeçar do início.
    await leitor.stop();
    await leitor.resume();
  }

  Future<void> libertar() async {
    for (final leitor in _leitores) {
      await leitor.dispose();
    }
  }
}
