import 'dart:math';

import 'package:flutter/foundation.dart';

import 'sons_musica.dart';

// ==========================================
// SONS DA CASA DO BLOO E DA MIN
// ==========================================
// Tal como os instrumentos (sons_musica.dart), estes sons são
// CRIADOS com matemática, sem ficheiros descarregados.
//
// Os efeitos:
//   toque    -> "tapa" quando se bate no bichinho e ele salta para trás
//   carinho  -> sininhos suaves ao alisar o bichinho
//   comer    -> mastigar (crunch, crunch, crunch)
//   sabao    -> bolhinha a rebentar (ao esfregar o sabão)
//   chuveiro -> água a cair
//   vestir   -> "fuuu" de roupa
//   moeda    -> "tlim tlim" ao comprar
//   pocao    -> "glu glu" e brilho
//   luz      -> "clique" do interruptor
//   estrelas -> brilho quando acaba o banho
//
// ONDE MUDAR AS COISAS:
//   - O som de cada efeito -> a função com o nome dele (_tapa, _mastigar, ...)
//   - Volume               -> "volume:" em _normalizar (0.7 = 70%)
//   ⚠️ Depois de mudar uma receita, troca 'casa_v2' por 'casa_v3'
//   (lá em baixo), para o telemóvel criar os sons de novo.

enum Efeito {
  toque,
  carinho,
  comer,
  sabao,
  chuveiro,
  vestir,
  moeda,
  pocao,
  luz,
  estrelas,
}

class SonsBichinhos {
  SonsBichinhos._();
  static final SonsBichinhos instancia = SonsBichinhos._();

  final Map<Efeito, Som> _sons = {};
  final Map<Efeito, DateTime> _ultimaVez = {};
  Future<void>? _carregamento;

  /// Prepara todos os sons (só da primeira vez).
  Future<void> carregar() => _carregamento ??= _criar();

  Future<void> _criar() async {
    final receitas = <Efeito, Float64List Function()>{
      Efeito.toque: _tapa,
      Efeito.carinho: _sininhos,
      Efeito.comer: _mastigar,
      Efeito.sabao: _bolha,
      Efeito.chuveiro: _agua,
      Efeito.vestir: _fuu,
      Efeito.moeda: _moeda,
      Efeito.pocao: _gluGlu,
      Efeito.luz: _clique,
      Efeito.estrelas: _brilho,
    };
    for (final e in receitas.entries) {
      try {
        _sons[e.key] = await Som.carregar('casa_v2_${e.key.name}', e.value);
      } catch (erro) {
        // Sem som (por exemplo no navegador ou nos testes): não faz mal.
        debugPrint('Sem o som ${e.key.name}: $erro');
      }
    }
  }

  /// Toca um efeito. "espera" evita que o mesmo som se repita
  /// depressa demais (ex.: ao arrastar o chuveiro sem parar).
  void tocar(Efeito e, {Duration espera = Duration.zero}) {
    final agora = DateTime.now();
    final antes = _ultimaVez[e];
    if (antes != null && agora.difference(antes) < espera) return;
    _ultimaVez[e] = agora;
    _sons[e]?.tocar();
  }
}

// ------------------------------------------
// AS RECEITAS DOS SONS
// ------------------------------------------
const int _taxa = taxaAmostragem;

Float64List _vazio(double segundos) =>
    Float64List((_taxa * segundos).round());

/// Ajusta o volume e suaviza o início e o fim (para não "estalar").
Float64List _normalizar(Float64List a, {double volume = 0.7}) {
  var maximo = 0.0;
  for (final v in a) {
    maximo = max(maximo, v.abs());
  }
  final ganho = maximo == 0 ? 0.0 : volume / maximo;
  final suave = min(a.length ~/ 4, (_taxa * 0.01).round());
  for (var i = 0; i < a.length; i++) {
    a[i] *= ganho;
    if (i < suave) a[i] *= i / suave;
    final falta = a.length - i;
    if (falta < suave) a[i] *= falta / suave;
  }
  return a;
}

/// Uma nota curta com sino (para sininhos, moedas, brilhos).
void _sino(Float64List a, double inicio, double freq, double duracao) {
  final i0 = (inicio * _taxa).round();
  final n = (duracao * _taxa).round();
  for (var i = 0; i < n && i0 + i < a.length; i++) {
    final t = i / _taxa;
    a[i0 + i] +=
        (sin(2 * pi * freq * t) + 0.3 * sin(2 * pi * freq * 2.01 * t)) *
        exp(-t * 9);
  }
}

// Tapa: um estalo muito curto (ruído que acaba logo) com um
// "pum" grave por baixo, como uma palmada.
Float64List _tapa() {
  final a = _vazio(0.18);
  final sorte = Random(11);
  var anterior = 0.0;
  for (var i = 0; i < a.length; i++) {
    final t = i / _taxa;
    final ruido = sorte.nextDouble() * 2 - 1;
    anterior = anterior * 0.35 + ruido * 0.65; // ruído "brilhante"
    final estalo = anterior * exp(-t * 55);
    final pum = sin(2 * pi * (180 - 300 * t) * t) * exp(-t * 30);
    a[i] = estalo + 0.5 * pum;
  }
  return _normalizar(a, volume: 0.8);
}

Float64List _sininhos() {
  final a = _vazio(0.6);
  // Dó, Mi, Sol agudos, um a seguir ao outro
  _sino(a, 0.0, 1046.5, 0.45);
  _sino(a, 0.08, 1318.5, 0.45);
  _sino(a, 0.16, 1568.0, 0.44);
  return _normalizar(a, volume: 0.45);
}

// Mastigar: 4 "crunches" (ruído abafado a pulsar) seguidos.
Float64List _mastigar() {
  final a = _vazio(0.9);
  final sorte = Random(7);
  var anterior = 0.0;
  for (var i = 0; i < a.length; i++) {
    final t = i / _taxa;
    final k = t % 0.22; // uma dentada a cada 0,22 s
    if (k > 0.12) continue;
    anterior = anterior * 0.55 + (sorte.nextDouble() * 2 - 1) * 0.45;
    // estalinhos dentro de cada dentada (crocante)
    final croc = sorte.nextDouble() < 0.02 ? 2.0 : 1.0;
    a[i] = anterior * croc * exp(-k * 28) * (k < 0.005 ? k / 0.005 : 1);
  }
  return _normalizar(a, volume: 0.6);
}

// Bolhinha: um "plop" que sobe muito depressa.
Float64List _bolha() {
  final a = _vazio(0.08);
  var fase = 0.0;
  for (var i = 0; i < a.length; i++) {
    final t = i / _taxa;
    fase += 2 * pi * (500 + 9000 * t) / _taxa;
    a[i] = sin(fase) * exp(-t * 40);
  }
  return _normalizar(a, volume: 0.45);
}

// Água: ruído "macio" (filtrado) que se repete.
Float64List _agua() {
  final a = _vazio(0.7);
  final sorte = Random(3);
  var anterior = 0.0;
  for (var i = 0; i < a.length; i++) {
    final ruido = sorte.nextDouble() * 2 - 1;
    anterior = anterior * 0.75 + ruido * 0.25; // tira os agudos
    // gotinhas aqui e ali
    final t = i / _taxa;
    final gota = sorte.nextDouble() < 0.0006 ? 1.0 : 0.0;
    a[i] = anterior + gota * sin(2 * pi * 1800 * t);
  }
  return _normalizar(a, volume: 0.35);
}

// "Fuuu": ruído que cresce e desaparece.
Float64List _fuu() {
  final a = _vazio(0.3);
  final sorte = Random(5);
  var anterior = 0.0;
  for (var i = 0; i < a.length; i++) {
    final t = i / _taxa;
    anterior = anterior * 0.6 + (sorte.nextDouble() * 2 - 1) * 0.4;
    a[i] = anterior * sin(pi * t / 0.3);
  }
  return _normalizar(a, volume: 0.4);
}

Float64List _moeda() {
  final a = _vazio(0.5);
  _sino(a, 0.0, 987.8, 0.12); // Si
  _sino(a, 0.09, 1318.5, 0.4); // Mi
  return _normalizar(a, volume: 0.5);
}

Float64List _gluGlu() {
  final a = _vazio(0.7);
  for (var g = 0; g < 3; g++) {
    final i0 = (g * 0.12 * _taxa).round();
    var fase = 0.0;
    for (var i = 0; i < 0.1 * _taxa && i0 + i < a.length; i++) {
      final t = i / _taxa;
      fase += 2 * pi * (200 + 900 * t) / _taxa;
      a[i0 + i] += sin(fase) * exp(-t * 25);
    }
  }
  _sino(a, 0.4, 1568.0, 0.3);
  _sino(a, 0.46, 2093.0, 0.24);
  return _normalizar(a, volume: 0.5);
}

Float64List _clique() {
  final a = _vazio(0.05);
  final sorte = Random(9);
  for (var i = 0; i < a.length; i++) {
    final t = i / _taxa;
    a[i] = (sorte.nextDouble() * 2 - 1) * exp(-t * 200) +
        0.6 * sin(2 * pi * 1500 * t) * exp(-t * 120);
  }
  return _normalizar(a, volume: 0.5);
}

Float64List _brilho() {
  final a = _vazio(0.8);
  const notas = [1318.5, 1568.0, 2093.0, 2637.0];
  for (var i = 0; i < notas.length; i++) {
    _sino(a, i * 0.07, notas[i], 0.5);
  }
  return _normalizar(a, volume: 0.45);
}
