// ==========================================
// ÁREA DOS PAIS
// ==========================================
// Só se entra aqui com o PIN. Na primeira vez, a app pede para
// criar o PIN (duas vezes, para confirmar).
//
// Aqui os pais podem:
//   - ligar/desligar o AMBIENTE PROTEGIDO (a Bloomin fica fixada
//     no ecrã e a criança não consegue sair da app);
//   - mudar o PIN.
//
// Para abrir a área dos pais a partir de qualquer ecrã:
//   abrirAreaPais(context);

import 'package:flutter/material.dart';

import '../../servicos/controlo_parental.dart';
import '../../tema/cores.dart';
import 'pin_page.dart';

/// Pede o PIN (ou cria-o, se ainda não existir) e abre a área dos pais.
Future<void> abrirAreaPais(BuildContext context) async {
  final controlo = ControloParental.instancia;
  await controlo.carregar();
  if (!context.mounted) return;

  final modo = controlo.temPin ? ModoPin.entrar : ModoPin.criar;
  final ok = await pedirPin(context, modo: modo);
  if (!ok || !context.mounted) return;

  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AreaPaisPage()),
  );
}

class AreaPaisPage extends StatefulWidget {
  const AreaPaisPage({super.key});

  @override
  State<AreaPaisPage> createState() => _AreaPaisPageState();
}

class _AreaPaisPageState extends State<AreaPaisPage> {
  final controlo = ControloParental.instancia;

  void mostrarAviso(String mensagem) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensagem), backgroundColor: roxo));
  }

  Future<void> mudarProtecao(bool ligar) async {
    await controlo.mudarAmbienteProtegido(ligar);
    if (mounted) setState(() {});
  }

  Future<void> mudarPin() async {
    final ok = await pedirPin(context, modo: ModoPin.criar);
    if (ok) mostrarAviso('PIN novo guardado ✅');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: creme,
        foregroundColor: roxo,
        title: const Text(
          'Área dos pais',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.lock_open_rounded, size: 60, color: lilas),
            const SizedBox(height: 25),

            // CARTÃO DO AMBIENTE PROTEGIDO (com o interruptor)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        controlo.ambienteProtegido
                            ? Icons.shield_rounded
                            : Icons.shield_outlined,
                        color: lilas,
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'Ambiente protegido',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: texto,
                          ),
                        ),
                      ),
                      Switch(
                        value: controlo.ambienteProtegido,
                        activeTrackColor: lilas,
                        onChanged: mudarProtecao,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // 🔤 Explicação para os pais (podes mudar o texto).
                  const Text(
                    'A Bloomin fica presa no ecrã: a criança não consegue '
                    'ir para outras apps. Para sair, volta aqui com o PIN '
                    'e desliga.\n\n'
                    'Na primeira vez o telemóvel pergunta "Fixar app?": '
                    'toca em "Fixar".',
                    style: TextStyle(fontSize: 13, color: roxo),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            OpcaoConfiguracao(
              icone: Icons.password_rounded,
              titulo: 'Mudar PIN',
              descricao: 'Escolher um código novo',
              aoClicar: mudarPin,
            ),

            // Ainda por fazer (ficam para a próxima versão).
            OpcaoConfiguracao(
              icone: Icons.timer_rounded,
              titulo: 'Tempo de utilização',
              descricao: 'Em breve',
              aoClicar: () => mostrarAviso('Esta função será desenvolvida!'),
            ),
            OpcaoConfiguracao(
              icone: Icons.child_care_rounded,
              titulo: 'Perfil da criança',
              descricao: 'Em breve',
              aoClicar: () => mostrarAviso('Esta função será desenvolvida!'),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// CARTÕES DA ÁREA DOS PAIS
// ==========================================
// "Molde" de um cartão branco: ícone, título, descrição e seta.

class OpcaoConfiguracao extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String descricao;
  final VoidCallback aoClicar;

  const OpcaoConfiguracao({
    super.key,
    required this.icone,
    required this.titulo,
    required this.descricao,
    required this.aoClicar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: aoClicar,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(icone, color: lilas, size: 30),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: texto,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descricao,
                      style: const TextStyle(fontSize: 12, color: roxo),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: lilas,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
