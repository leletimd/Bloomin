// ==========================================
// CONTROLO PARENTAL: O PIN E O AMBIENTE PROTEGIDO
// ==========================================
// Este ficheiro guarda:
//   - o PIN dos pais (4 números);
//   - se o "ambiente protegido" está ligado.
//
// AMBIENTE PROTEGIDO = a Bloomin fica fixada no ecrã (o Android chama
// a isto "fixar app"). A criança não consegue ir para o ecrã inicial
// do telemóvel nem abrir outras apps. Para sair, os pais entram na
// área dos pais com o PIN e desligam a proteção.
//
// A parte que fala com o Android está em
// android/app/src/main/kotlin/com/example/bloomin/MainActivity.kt
//
// Tudo é guardado no ficheiro pais.json, dentro da pasta da app.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

class ControloParental extends ChangeNotifier with WidgetsBindingObserver {
  // Há só UM controlo parental na app inteira.
  static final ControloParental instancia = ControloParental._();
  ControloParental._();

  // 📏 Quantos números tem o PIN.
  static const int tamanhoPin = 4;

  // 📏 Depois de quantos erros seguidos o teclado fica bloqueado,
  // e durante quantos segundos.
  static const int errosMaximos = 5;
  static const int segundosBloqueado = 30;

  // O canal para falar com o Android (MainActivity.kt).
  static const MethodChannel _canal = MethodChannel('bloomin/protecao');

  String? _pin; // null = ainda não há PIN
  bool ambienteProtegido = false;

  int _erros = 0;
  DateTime? bloqueadoAte; // até quando o teclado está bloqueado

  bool get temPin => _pin != null;

  // ---------- GUARDAR E LER ----------

  Future<void>? _carregamento;

  /// Lê o ficheiro pais.json (só da primeira vez).
  Future<void> carregar() => _carregamento ??= _ler();

  Future<File> _ficheiro() async {
    final pasta = await getApplicationDocumentsDirectory();
    return File('${pasta.path}/pais.json');
  }

  Future<void> _ler() async {
    try {
      final f = await _ficheiro();
      if (await f.exists()) {
        final j = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        _pin = j['pin'] as String?;
        ambienteProtegido = j['protegido'] as bool? ?? false;
      }
    } catch (_) {
      // Ficheiro estragado: começa do zero.
    }
    // Sem PIN não pode haver proteção (ninguém conseguia sair!).
    if (_pin == null) ambienteProtegido = false;
  }

  Future<void> _guardar() async {
    final f = await _ficheiro();
    await f.writeAsString(
      jsonEncode({'pin': _pin, 'protegido': ambienteProtegido}),
    );
  }

  // ---------- PIN ----------

  /// Os segundos que faltam para o teclado voltar a funcionar (0 = livre).
  int get segundosEmEspera {
    final ate = bloqueadoAte;
    if (ate == null) return 0;
    final falta = ate.difference(DateTime.now()).inSeconds;
    return falta > 0 ? falta + 1 : 0;
  }

  /// true se o PIN estiver certo.
  bool verificarPin(String tentativa) {
    if (segundosEmEspera > 0) return false;
    if (tentativa == _pin) {
      _erros = 0;
      return true;
    }
    _erros++;
    if (_erros >= errosMaximos) {
      _erros = 0;
      bloqueadoAte = DateTime.now().add(
        const Duration(seconds: segundosBloqueado),
      );
    }
    return false;
  }

  Future<void> definirPin(String novo) async {
    _pin = novo;
    await _guardar();
    notifyListeners();
  }

  // ---------- AMBIENTE PROTEGIDO ----------

  Future<void> mudarAmbienteProtegido(bool ligar) async {
    ambienteProtegido = ligar && temPin;
    await _guardar();
    notifyListeners();
    if (ambienteProtegido) {
      await fixarEcra();
    } else {
      await soltarEcra();
    }
  }

  /// Pede ao Android para fixar a Bloomin no ecrã.
  Future<void> fixarEcra() async {
    if (!Platform.isAndroid) return;
    try {
      await _canal.invokeMethod('fixar');
    } catch (e) {
      debugPrint('Não foi possível fixar o ecrã: $e');
    }
  }

  /// Pede ao Android para soltar o ecrã.
  Future<void> soltarEcra() async {
    if (!Platform.isAndroid) return;
    try {
      await _canal.invokeMethod('soltar');
    } catch (e) {
      debugPrint('Não foi possível soltar o ecrã: $e');
    }
  }

  // ---------- VIGIA ----------
  // Quando a app volta a aparecer no ecrã (por exemplo, se alguém
  // conseguiu soltá-la com os botões do telemóvel), volta a fixá-la.

  bool _aVigiar = false;

  void comecarAVigiar() {
    if (_aVigiar) return;
    _aVigiar = true;
    WidgetsBinding.instance.addObserver(this);
    if (ambienteProtegido) fixarEcra();
  }

  // true quando a app saiu mesmo do ecrã (não conta a janelinha
  // "Fixar app?", senão a pergunta aparecia sem parar).
  bool _saiuDoEcra = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _saiuDoEcra = true;
    } else if (state == AppLifecycleState.resumed) {
      if (_saiuDoEcra && ambienteProtegido) fixarEcra();
      _saiuDoEcra = false;
    }
  }
}
