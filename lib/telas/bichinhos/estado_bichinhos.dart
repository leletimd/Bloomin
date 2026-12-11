import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';

import 'precos.dart';

// ==========================================
// A "MEMÓRIA" DO BLOO E DA MIN
// ==========================================
// Este ficheiro guarda tudo o que o jogo precisa de lembrar,
// mesmo depois de fechar a app:
//   - as 4 barras de cada bichinho: barriga (fome), felicidade,
//     limpeza e energia;
//   - se estão a dormir (luz do quarto apagada);
//   - as moedas;
//   - as comidas da despensa;
//   - o guarda-roupa de CADA bichinho e o que tem vestido.
//
// Fica tudo num ficheiro "bichinhos.json" dentro da app.
//
// Para dar moedas noutro ecrã (por exemplo num jogo novo):
//   EstadoBichinhos.instancia.ganhar(recompensaPintura);
// (as recompensas estão em precos.dart)
//
// Este ficheiro não tem nada visual. Os números para mudar
// (preços, velocidades, ...) estão todos em precos.dart.

/// Um bichinho: o Bloo ou a Min.
class Bichinho {
  final String id; // 'bloo' ou 'min'
  double barriga = barrasIniciais; // 0 = cheio de fome, 100 = barriga cheia
  double felicidade = barrasIniciais; // 0 = triste, 100 = muito feliz
  double limpeza = barrasIniciais; // 0 = muito sujo, 100 = limpinho
  double energia = barrasIniciais; // 0 = cheio de sono, 100 = cheio de energia
  final Set<String> roupeiro = {}; // as roupas que ESTE bichinho tem
  final Map<Sitio, String> vestido = {}; // sítio -> id da roupa
  final Map<String, int> cores = {}; // id da roupa -> cor escolhida (n.º)
  DateTime? ultimoCarinho;

  Bichinho(this.id);

  Map<String, dynamic> paraJson() => {
    'barriga': barriga,
    'felicidade': felicidade,
    'limpeza': limpeza,
    'energia': energia,
    'roupeiro': roupeiro.toList(),
    'vestido': {for (final e in vestido.entries) e.key.name: e.value},
    'cores': cores,
  };

  void lerJson(Map<String, dynamic> j) {
    double ler(String nome, double atual) =>
        (j[nome] as num?)?.toDouble() ?? atual;
    barriga = ler('barriga', barriga);
    felicidade = ler('felicidade', felicidade);
    limpeza = ler('limpeza', limpeza);
    energia = ler('energia', energia);
    roupeiro
      ..clear()
      ..addAll((j['roupeiro'] as List? ?? []).cast<String>());
    vestido.clear();
    final v = j['vestido'] as Map<String, dynamic>? ?? {};
    for (final e in v.entries) {
      final sitio = Sitio.values.where((s) => s.name == e.key);
      if (sitio.isNotEmpty && roupaPorId(e.value as String) != null) {
        vestido[sitio.first] = e.value as String;
      }
    }
    cores
      ..clear()
      ..addAll(
        (j['cores'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        ),
      );
  }
}

/// O que acontece quando se tenta comprar alguma coisa.
enum ResultadoCompra { comprado, semMoedas, jaTem }

class EstadoBichinhos extends ChangeNotifier {
  // Há só UMA memória na app inteira, partilhada por todos os ecrãs.
  static final EstadoBichinhos instancia = EstadoBichinhos._();
  EstadoBichinhos._();

  final Bichinho bloo = Bichinho('bloo');
  final Bichinho min = Bichinho('min');
  List<Bichinho> get bichinhos => [bloo, min];

  int moedas = moedasIniciais;
  final Map<String, int> despensa = {...despensaInicial}; // id -> quantas
  bool aDormir = false; // true = a luz do quarto está apagada
  DateTime _ultimaAtualizacao = DateTime.now();

  // Prémios já dados hoje: atividade -> (dia, quantas vezes).
  final Map<String, (String, int)> _premiosHoje = {};
  static String _hoje() {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  Future<void>? _carregamento;

  /// Lê a memória do telemóvel (só da primeira vez).
  Future<void> carregar() => _carregamento ??= _ler();

  Future<File> _ficheiro() async {
    final pasta = await getApplicationDocumentsDirectory();
    return File('${pasta.path}/bichinhos.json');
  }

  Future<void> _ler() async {
    try {
      final f = await _ficheiro();
      if (await f.exists()) {
        final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        moedas = (j['moedas'] as num?)?.toInt() ?? moedas;
        despensa
          ..clear()
          ..addAll(
            (j['despensa'] as Map<String, dynamic>? ?? {}).map(
              (k, v) => MapEntry(k, (v as num).toInt()),
            ),
          );
        bloo.lerJson(j['bloo'] as Map<String, dynamic>? ?? {});
        min.lerJson(j['min'] as Map<String, dynamic>? ?? {});
        // Na versão antiga as roupas eram dos dois: passam para os dois.
        for (final r in (j['roupas'] as List? ?? []).cast<String>()) {
          bloo.roupeiro.add(r);
          min.roupeiro.add(r);
        }
        aDormir = j['aDormir'] as bool? ?? false;
        _premiosHoje.clear();
        final premios = j['premios'] as Map<String, dynamic>? ?? {};
        for (final e in premios.entries) {
          final p = e.value as Map<String, dynamic>;
          _premiosHoje[e.key] = (
            p['dia'] as String? ?? '',
            (p['vezes'] as num?)?.toInt() ?? 0,
          );
        }
        final quando = DateTime.tryParse(j['atualizado'] as String? ?? '');
        if (quando != null) _ultimaAtualizacao = quando;
      }
    } catch (e) {
      // Se não der para ler (ficheiro estragado, testes, ...),
      // começa com os valores iniciais.
      debugPrint('Não deu para ler os bichinhos: $e');
    }
    // 🧪 Modo de teste (ver moedasParaTestar em precos.dart).
    final teste = moedasParaTestar;
    if (teste != null && moedas < teste) moedas = teste;
    atualizarTempo();
    notifyListeners();
  }

  Future<void> _gravar() async {
    try {
      final f = await _ficheiro();
      await f.writeAsString(
        jsonEncode({
          'moedas': moedas,
          'despensa': despensa,
          'bloo': bloo.paraJson(),
          'min': min.paraJson(),
          'aDormir': aDormir,
          'atualizado': _ultimaAtualizacao.toIso8601String(),
          'premios': {
            for (final e in _premiosHoje.entries)
              e.key: {'dia': e.value.$1, 'vezes': e.value.$2},
          },
        }),
      );
    } catch (e) {
      debugPrint('Não deu para gravar os bichinhos: $e');
    }
  }

  // Põe os números entre 0 e 100.
  static double _limitar(double v) => v.clamp(0, 100).toDouble();

  /// Faz as barras mudar conforme o tempo que passou desde
  /// a última vez (velocidades em precos.dart).
  void atualizarTempo() {
    final agora = DateTime.now();
    final horas = agora.difference(_ultimaAtualizacao).inSeconds / 3600;
    if (horas <= 0) return;
    for (final b in bichinhos) {
      b.barriga = _limitar(b.barriga - fomePorHora * horas);
      b.felicidade = _limitar(b.felicidade - tristezaPorHora * horas);
      b.limpeza = _limitar(b.limpeza - sujidadePorHora * horas);
      // A dormir a energia sobe; acordados, desce devagarinho.
      b.energia = _limitar(
        aDormir
            ? b.energia + energiaPorHoraADormir * horas
            : b.energia - cansacoPorHora * horas,
      );
    }
    _ultimaAtualizacao = agora;
    notifyListeners();
    _gravar();
  }

  void _mudou() {
    notifyListeners();
    _gravar();
  }

  /// Pode esta atividade ainda dar prémio hoje? (limite "porDia"
  /// em precos.dart). Não precisa de esperar pela leitura do
  /// ficheiro, por isso dá para usar logo para escolher a frase.
  bool podeGanharHoje(Recompensa r) {
    if (r.porDia <= 0) return true;
    final registo = _premiosHoje[r.id];
    if (registo == null || registo.$1 != _hoje()) return true;
    return registo.$2 < r.porDia;
  }

  /// Dá as moedas e a felicidade de uma atividade acabada.
  /// Devolve false se hoje já se chegou ao limite dessa atividade.
  Future<bool> ganhar(Recompensa r) async {
    await carregar();
    if (!podeGanharHoje(r)) return false;
    final registo = _premiosHoje[r.id];
    final vezes = registo != null && registo.$1 == _hoje() ? registo.$2 : 0;
    _premiosHoje[r.id] = (_hoje(), vezes + 1);
    atualizarTempo();
    moedas += r.moedas;
    for (final b in bichinhos) {
      b.felicidade = _limitar(b.felicidade + r.felicidade);
    }
    _mudou();
    return true;
  }

  ResultadoCompra comprarComida(Comida c) {
    if (moedas < c.preco) return ResultadoCompra.semMoedas;
    moedas -= c.preco;
    despensa[c.id] = (despensa[c.id] ?? 0) + 1;
    _mudou();
    return ResultadoCompra.comprado;
  }

  /// Compra uma roupa para o guarda-roupa de UM bichinho.
  ResultadoCompra comprarRoupa(Bichinho b, Roupa r) {
    if (b.roupeiro.contains(r.id)) return ResultadoCompra.jaTem;
    if (moedas < r.preco) return ResultadoCompra.semMoedas;
    moedas -= r.preco;
    b.roupeiro.add(r.id);
    _mudou();
    return ResultadoCompra.comprado;
  }

  /// Dá uma comida da despensa ao bichinho. Devolve false se
  /// já não houver dessa comida.
  bool alimentar(Bichinho b, Comida c) {
    final tem = despensa[c.id] ?? 0;
    if (tem <= 0) return false;
    if (tem == 1) {
      despensa.remove(c.id);
    } else {
      despensa[c.id] = tem - 1;
    }
    b.barriga = _limitar(b.barriga + c.barriga);
    b.felicidade = _limitar(b.felicidade + c.felicidade);
    _mudou();
    return true;
  }

  /// Veste uma roupa (ou despe, se já a tinha vestida).
  void vestirOuDespir(Bichinho b, Roupa r) {
    if (b.vestido[r.sitio] == r.id) {
      b.vestido.remove(r.sitio);
    } else {
      b.vestido[r.sitio] = r.id;
    }
    _mudou();
  }

  /// A cor escolhida de uma roupa deste bichinho.
  Color corDe(Bichinho b, Roupa r) {
    final n = b.cores[r.id] ?? 0;
    return r.cores[n.clamp(0, r.cores.length - 1)];
  }

  /// Muda a cor de uma roupa (é de graça).
  void mudarCor(Bichinho b, Roupa r, int n) {
    b.cores[r.id] = n;
    _mudou();
  }

  /// Compra uma poção e enche logo essa barra do bichinho até 100.
  ResultadoCompra comprarPocao(Bichinho b, Pocao p) {
    if (moedas < p.preco) return ResultadoCompra.semMoedas;
    moedas -= p.preco;
    switch (p.barra) {
      case Barra.barriga:
        b.barriga = 100;
      case Barra.felicidade:
        b.felicidade = 100;
      case Barra.limpeza:
        b.limpeza = 100;
      case Barra.energia:
        b.energia = 100;
    }
    _mudou();
    return ResultadoCompra.comprado;
  }

  /// O valor de uma barra (0 a 100).
  double valorDe(Bichinho b, Barra barra) => switch (barra) {
    Barra.barriga => b.barriga,
    Barra.felicidade => b.felicidade,
    Barra.limpeza => b.limpeza,
    Barra.energia => b.energia,
  };

  /// Banho acabado: limpeza no máximo e um bocadinho de felicidade.
  void tomarBanho(Bichinho b) {
    b.limpeza = 100;
    b.felicidade = _limitar(b.felicidade + felicidadeBanho);
    _mudou();
  }

  /// Apaga (true) ou acende (false) a luz do quarto.
  void mudarSono(bool dormir) {
    atualizarTempo(); // conta o tempo até agora com o estado antigo
    aDormir = dormir;
    _mudou();
  }

  /// Carinho: só conta de tantos em tantos segundos.
  /// Devolve true se a felicidade subiu.
  bool carinho(Bichinho b) {
    final agora = DateTime.now();
    final ultimo = b.ultimoCarinho;
    if (ultimo != null && agora.difference(ultimo).inSeconds < esperaCarinho) {
      return false;
    }
    b.ultimoCarinho = agora;
    b.felicidade = _limitar(b.felicidade + felicidadeCarinho);
    _mudou();
    return true;
  }
}
