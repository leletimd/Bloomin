
import 'package:flutter/material.dart';

void main() {
  runApp(const BloominApp());
}

// ==========================================
// CORES DA BLOOMIN
// ==========================================

const Color rosa = Color(0xFFF5C5D1);
const Color lilas = Color(0xFFC49BE8);
const Color verde = Color(0xFFBFE3C9);
const Color amarelo = Color(0xFFFFE4A5);
const Color creme = Color(0xFFFFF5E7);
const Color roxo = Color(0xFF715B85);
const Color texto = Color(0xFF594D65);

// ==========================================
// APLICAÇÃO PRINCIPAL
// ==========================================

class BloominApp extends StatelessWidget {
  const BloominApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bloomin',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: creme,
        fontFamily: 'Arial',
      ),
      home: const TelaInicial(),
    );
  }
}

// ==========================================
// TELA INICIAL
// ==========================================

class TelaInicial extends StatelessWidget {
  const TelaInicial({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          // IMAGEM DE FUNDO
          Positioned.fill(
            child: Image.asset(
              'assets/images/entrada.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: lilas,
                  alignment: Alignment.center,
                  child: const Text(
                    'Coloca a imagem entrada.png na pasta assets/images!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white),
                  ),
                );
              },
            ),
          ),

          // BOTÃO DE CONFIGURAÇÕES
          Positioned(
            top: 35,
            right: 20,
            child: SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.settings_rounded,
                    color: roxo,
                    size: 28,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const ConfiguracoesPage(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // BOTÃO REDONDO PARA ENTRAR
          Positioned(
            bottom: 45,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Center(
                child: SizedBox(
                  width: 82,
                  height: 82,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const HomePage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: lilas,
                      foregroundColor: Colors.white,
                      elevation: 8,
                      padding: EdgeInsets.zero,
                      shape: const CircleBorder(
                        side: BorderSide(
                          color: Colors.white,
                          width: 4,
                        ),
                      ),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// CONFIGURAÇÕES DOS PAIS
// ==========================================

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({super.key});

  @override
  State<ConfiguracoesPage> createState() =>
      _ConfiguracoesPageState();
}

class _ConfiguracoesPageState
    extends State<ConfiguracoesPage> {

  final TextEditingController pinController =
      TextEditingController();

  final TextEditingController confirmarController =
      TextEditingController();

  @override
  void dispose() {
    pinController.dispose();
    confirmarController.dispose();
    super.dispose();
  }

  void guardarPin() {
    String pin = pinController.text;
    String confirmar = confirmarController.text;

    if (pin.length < 4) {
      mostrarAviso('O PIN precisa de pelo menos 4 números.');
      return;
    }

    if (pin != confirmar) {
      mostrarAviso('Os códigos não são iguais!');
      return;
    }

    mostrarAviso('PIN definido nesta demonstração! 💗');

    pinController.clear();
    confirmarController.clear();
  }

  void mostrarAviso(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: roxo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: creme,
        foregroundColor: roxo,
        title: const Text(
          'Configurações',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Center(
              child: Icon(
                Icons.lock_rounded,
                size: 65,
                color: lilas,
              ),
            ),

            const SizedBox(height: 15),

            const Center(
              child: Text(
                'Área dos pais',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: roxo,
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Center(
              child: Text(
                'Aqui podes gerir a segurança\ne as definições da Bloomin.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: texto,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // CARTÃO DO PIN
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Row(
                    children: [
                      Icon(
                        Icons.password_rounded,
                        color: roxo,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Criar código parental',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: roxo,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Define um código para proteger '
                    'as configurações da aplicação.',
                    style: TextStyle(color: texto),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: pinController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: 'Novo PIN',
                      hintText: 'Introduz 4 a 6 números',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: lilas,
                      ),
                      filled: true,
                      fillColor: creme,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: confirmarController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: 'Confirmar PIN',
                      prefixIcon: const Icon(
                        Icons.lock_reset,
                        color: lilas,
                      ),
                      filled: true,
                      fillColor: creme,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: guardarPin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: lilas,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Guardar código',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // OUTRAS DEFINIÇÕES
            OpcaoConfiguracao(
              icone: Icons.shield_rounded,
              titulo: 'Segurança',
              descricao: 'Proteção do ambiente infantil',
              aoClicar: () {
                mostrarAviso('Esta função será desenvolvida!');
              },
            ),

            OpcaoConfiguracao(
              icone: Icons.timer_rounded,
              titulo: 'Tempo de utilização',
              descricao: 'Limites de tempo de utilização',
              aoClicar: () {
                mostrarAviso('Esta função será desenvolvida!');
              },
            ),

            OpcaoConfiguracao(
              icone: Icons.child_care_rounded,
              titulo: 'Perfil da criança',
              descricao: 'Informações e preferências',
              aoClicar: () {
                mostrarAviso('Esta função será desenvolvida!');
              },
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'Bloomin • Área exclusiva dos pais',
                style: TextStyle(
                  fontSize: 12,
                  color: roxo,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// CARTÕES DAS CONFIGURAÇÕES
// ==========================================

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

              Icon(
                icone,
                color: lilas,
                size: 30,
              ),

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
                      style: const TextStyle(
                        fontSize: 12,
                        color: roxo,
                      ),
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

// ==========================================
// MENU PRINCIPAL
// ==========================================

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void mostrarMensagem(
    BuildContext context,
    String mensagem,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: roxo,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // CABEÇALHO
              Row(
                children: [
                  const Text(
                    'bloomin',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: roxo,
                    ),
                  ),

                  const Spacer(),

                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const ConfiguracoesPage(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.settings_rounded,
                      color: roxo,
                      size: 27,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              const Text(
                'Olá, pequeno explorador! 🌼',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),

              const SizedBox(height: 7),

              const Text(
                'O que vamos descobrir hoje?',
                style: TextStyle(
                  fontSize: 15,
                  color: roxo,
                ),
              ),

              const SizedBox(height: 22),

              // BLOO E MIN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [rosa, lilas],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Column(
                  children: [
                    Text(
                      '🐹  🐹',
                      style: TextStyle(fontSize: 65),
                    ),

                    SizedBox(height: 10),

                    Text(
                      'O Bloo e o Min estão prontos!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: roxo,
                      ),
                    ),

                    SizedBox(height: 6),

                    Text(
                      'Escolhe uma aventura para começar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: roxo),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Vamos brincar? 🎈',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: texto,
                ),
              ),

              const SizedBox(height: 17),

              CartaoAtividade(
                titulo: 'Pequenos descobridores',
                descricao: 'Descobre o mundo com a câmara!',
                emoji: '📸',
                cor: verde,
                aoClicar: () {
                  mostrarMensagem(
                    context,
                    'A aventura da câmara está a caminho!',
                  );
                },
              ),

              CartaoAtividade(
                titulo: 'Mundo das cores',
                descricao: 'Pinta, desenha e cria!',
                emoji: '🎨',
                cor: amarelo,
                aoClicar: () {
                  mostrarMensagem(
                    context,
                    'Vamos preparar os desenhos!',
                  );
                },
              ),

              CartaoAtividade(
                titulo: 'Pequenos músicos',
                descricao: 'Descobre sons e instrumentos!',
                emoji: '🎵',
                cor: lilas,
                aoClicar: () {
                  mostrarMensagem(
                    context,
                    'A música vai começar!',
                  );
                },
              ),

              CartaoAtividade(
                titulo: 'Hora de brincar',
                descricao: 'Aprende com jogos divertidos!',
                emoji: '🧩',
                cor: rosa,
                aoClicar: () {
                  mostrarMensagem(
                    context,
                    'Os jogos estão a caminho!',
                  );
                },
              ),

              const SizedBox(height: 25),

              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Voltar ao início'),
                  style: TextButton.styleFrom(
                    foregroundColor: roxo,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Center(
                child: Text(
                  'Aprender, crescer e florescer 🌷',
                  style: TextStyle(
                    color: roxo,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// CARTÕES DAS ATIVIDADES
// ==========================================

class CartaoAtividade extends StatelessWidget {
  final String titulo;
  final String descricao;
  final String emoji;
  final Color cor;
  final VoidCallback aoClicar;

  const CartaoAtividade({
    super.key,
    required this.titulo,
    required this.descricao,
    required this.emoji,
    required this.cor,
    required this.aoClicar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: aoClicar,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: Colors.white,
              width: 2,
            ),
          ),
          child: Row(
            children: [

              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 32),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: texto,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      descricao,
                      style: const TextStyle(
                        fontSize: 12,
                        color: texto,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: roxo,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
