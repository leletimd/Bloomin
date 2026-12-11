package com.example.bloomin

import android.app.ActivityManager
import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// ==========================================
// MAINACTIVITY: A PARTE ANDROID DA BLOOMIN
// ==========================================
// O Flutter não consegue "prender" o ecrã sozinho, por isso pede
// ao Android através de um canal (MethodChannel) chamado
// "bloomin/protecao". O lado Flutter está em
// lib/servicos/controlo_parental.dart.
//
//   fixar     -> startLockTask(): fixa a Bloomin no ecrã
//                (o Android mostra uma pergunta "Fixar app?").
//   soltar    -> stopLockTask(): solta o ecrã (depois do PIN).
//   estaFixada -> diz se a app está fixada neste momento.
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bloomin/protecao")
            .setMethodCallHandler { chamada, resposta ->
                try {
                    when (chamada.method) {
                        "fixar" -> {
                            if (!estaFixada()) startLockTask()
                            resposta.success(true)
                        }
                        "soltar" -> {
                            if (estaFixada()) stopLockTask()
                            resposta.success(true)
                        }
                        "estaFixada" -> resposta.success(estaFixada())
                        else -> resposta.notImplemented()
                    }
                } catch (e: Exception) {
                    resposta.error("PROTECAO", e.message, null)
                }
            }
    }

    // LOCK_TASK_MODE_NONE = não está fixada.
    private fun estaFixada(): Boolean {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        return am.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
    }
}
