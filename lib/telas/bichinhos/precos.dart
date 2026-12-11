// ==========================================
// PREÇOS E NÚMEROS DO JOGO DO BLOO E DA MIN
// ==========================================
// TODOS os números do jogo de cuidar estão AQUI, num só sítio:
// preços da loja, quanto alimenta cada comida, quantas moedas
// dá cada atividade e a que velocidade as barras descem.
//
// ⚠️ Os valores são PROVISÓRIOS: muda-os à vontade!
// Depois de mudar, grava o ficheiro e faz "hot reload" (r).
//
// As barras vão de 0 (vazia) a 100 (cheia).
//
// ONDE MUDAR AS COISAS:
//   - Moedas no início do jogo        -> moedasIniciais
//   - Moedas para testar à vontade      -> moedasParaTestar
//   - Velocidade a que as barras descem -> fomePorHora, tristezaPorHora,
//                                          sujidadePorHora, cansacoPorHora
//   - Dormir e banho                    -> energiaPorHoraADormir, banho...
//   - Quando aparecem as caras de fome/tristeza -> limiteFome, limiteTriste
//   - Moedas/felicidade das atividades  -> recompensaPintura, recompensaMusica
//   - Carinho (tocar no bichinho)       -> felicidadeCarinho, esperaCarinho
//   - Comidas da loja                   -> lista comidas
//   - Roupas da loja (e as cores)       -> lista roupas
//   - Poções que enchem uma barra       -> lista pocoes

import 'package:flutter/painting.dart';

// ---------- INÍCIO DO JOGO ----------
const int moedasIniciais = 20; // moedas que a criança tem ao começar
const double barrasIniciais = 80; // todas as barras ao começar (0 a 100)

// 🧪 MODO DE TESTE: sempre que a app abre, se houver menos moedas
// do que este número, as moedas passam a ser este número.
// Quando acabares de testar, troca 500 por null:
//   const int? moedasParaTestar = null;
// ignore: unnecessary_nullable_for_final_variable_declarations
const int? moedasParaTestar = 500;

// Comidas que já vêm na despensa ao começar: 'id da comida': quantidade
const Map<String, int> despensaInicial = {'sementes': 3};

// ---------- AS BARRAS DESCEM COM O TEMPO ----------
// Quantos pontos a barra perde por HORA (também com a app fechada).
// Exemplo: 8 por hora -> uma barra cheia (100) fica vazia em ~12 horas.
const double fomePorHora = 8; // 🍽️ barriga (barra da comida)
const double tristezaPorHora = 6; // 😊 felicidade
const double sujidadePorHora = 5; // 🫧 limpeza
const double cansacoPorHora = 5; // ⚡ energia (só quando estão acordados)

// ---------- AS CARAS DE FOME E TRISTEZA ----------
// Abaixo destes números o bichinho mostra a cara de fome, de
// triste, ou a cara das duas coisas juntas (ver reacaoDoMomento
// em bichinho_desenho.dart).
const double limiteFome = 30;
const double limiteTriste = 30;
const double limiteCansado = 20; // abaixo disto fica com sono
const double limiteSujo = 30; // abaixo disto aparecem manchinhas

// ---------- DORMIR ----------
// No quarto, ao apagar a luz, os dois dormem e a energia sobe
// estes pontos por HORA (também com a app fechada).
// 120 por hora = 2 pontos por minuto.
const double energiaPorHoraADormir = 120;

// ---------- BANHO ----------
// Quantas vezes é preciso esfregar o sabão no bichinho para ele
// ficar cheio de espuma (depois arrasta-se o chuveiro por cima).
const int esfregadelasBanho = 30;
const double felicidadeBanho = 5; // felicidade que o banho dá

// ---------- RECOMPENSAS DAS ATIVIDADES ----------
// Quando a criança acaba uma atividade, ganha moedas e os dois
// bichinhos ficam mais felizes.
//   porDia -> quantas vezes por dia dá prémio (0 = sempre).
//             Depois disso continua a haver estrelinhas, mas
//             sem moedas nem felicidade, até ao dia seguinte.
const Recompensa recompensaPintura = Recompensa(
  id: 'pintura',
  moedas: 5,
  felicidade: 10,
  porDia: 1, // só o primeiro quadro do dia
);
const Recompensa recompensaMusica = Recompensa(
  id: 'musica',
  moedas: 5,
  felicidade: 10,
  porDia: 0, // sem limite (muda se quiseres)
);

// ---------- CARINHO ----------
// Tocar no bichinho dá um bocadinho de felicidade, mas só de
// tantos em tantos segundos (para que não se encha a barra só
// com toques; assim vale a pena brincar nas atividades).
const double felicidadeCarinho = 3;
const int esperaCarinho = 30; // segundos entre carinhos que contam

// ---------- BARRIGA CHEIA ----------
// A partir deste número o bichinho já não quer comer (fica
// e a comida não se gasta).
const double barrigaCheia = 95;

// ---------- QUANTO TEMPO DURA UMA REAÇÃO ----------
// Segundos que a cara rápida (coração, estrelas, ...) fica antes
// de voltar à cara normal.
const int segundosReacao = 4;

// ---------- COMIDAS DA LOJA ----------
// Para ACRESCENTAR uma comida, copia uma linha e muda tudo.
// O "id" tem de ser diferente de todos os outros (sem espaços).
//   preco      -> quantas moedas custa
//   barriga    -> quanto enche a barra da comida
//   felicidade -> quanta felicidade dá (pode ser 0)
const List<Comida> comidas = [
  Comida(id: 'sementes', nome: 'Sementes', emoji: '🌻', preco: 2, barriga: 15),
  Comida(id: 'cenoura', nome: 'Cenoura', emoji: '🥕', preco: 3, barriga: 20),
  Comida(id: 'maca', nome: 'Maçã', emoji: '🍎', preco: 4, barriga: 25),
  Comida(id: 'brocolo', nome: 'Brócolo', emoji: '🥦', preco: 4, barriga: 25),
  Comida(id: 'milho', nome: 'Milho', emoji: '🌽', preco: 5, barriga: 30),
  Comida(
    id: 'queque',
    nome: 'Queque',
    emoji: '🧁',
    preco: 8,
    barriga: 20,
    felicidade: 15,
  ),
];

// ---------- ROUPAS DA LOJA ----------
// Cada bichinho tem o SEU guarda-roupa: na loja compra-se para o
// bichinho que está escolhido lá em cima (o Bloo ou a Min).
// As roupas são desenhadas no código (em roupas_desenho.dart),
// por isso encaixam na cabeça de cada um em todas as caras.
//   sitio -> onde se veste:
//     Sitio.cabeca  -> chapéus, laços, coroas, flores
//     Sitio.olhos   -> óculos
//     Sitio.pescoco -> cachecóis, medalhas, laços ao pescoço
//   cores -> as cores que a criança pode escolher no roupeiro
//            (a primeira é a cor com que vem da loja).
// Cada bichinho só pode ter UMA coisa em cada sítio.
// 🎨 Para mudar as cores, troca os números Color(0xFF......).
const List<Roupa> roupas = [
  Roupa(
    id: 'laco',
    nome: 'Laço',
    emoji: '🎀',
    preco: 10,
    sitio: Sitio.cabeca,
    cores: [_rosa, _vermelho, _azul, _roxo],
  ),
  Roupa(
    id: 'bone',
    nome: 'Boné',
    emoji: '🧢',
    preco: 12,
    sitio: Sitio.cabeca,
    cores: [_azul, _vermelho, _verde, _rosa],
  ),
  Roupa(
    id: 'flor',
    nome: 'Flor',
    emoji: '🌼',
    preco: 8,
    sitio: Sitio.cabeca,
    cores: [_rosa, _amarelo, _lilas, _branco],
  ),
  Roupa(
    id: 'cartola',
    nome: 'Cartola',
    emoji: '🎩',
    preco: 20,
    sitio: Sitio.cabeca,
    cores: [_preto, _roxo, _azul, _vermelho],
  ),
  Roupa(
    id: 'coroa',
    nome: 'Coroa',
    emoji: '👑',
    preco: 30,
    sitio: Sitio.cabeca,
    cores: [_dourado, _prateado, _rosa],
  ),
  Roupa(
    id: 'palha',
    nome: 'Chapéu de palha',
    emoji: '👒',
    preco: 15,
    sitio: Sitio.cabeca,
    cores: [_vermelho, _azul, _rosa, _verde], // a fita do chapéu
  ),
  Roupa(
    id: 'formatura',
    nome: 'Chapéu de formatura',
    emoji: '🎓',
    preco: 25,
    sitio: Sitio.cabeca,
    cores: [_preto, _azul, _vermelho, _roxo],
  ),
  Roupa(
    id: 'oculos',
    nome: 'Óculos de sol',
    emoji: '🕶️',
    preco: 15,
    sitio: Sitio.olhos,
    cores: [_preto, _rosa, _azul, _roxo],
  ),
  Roupa(
    id: 'mergulho',
    nome: 'Óculos de mergulho',
    emoji: '🥽',
    preco: 15,
    sitio: Sitio.olhos,
    cores: [_azul, _amarelo, _rosa, _verde],
  ),
  Roupa(
    id: 'cachecol',
    nome: 'Cachecol',
    emoji: '🧣',
    preco: 12,
    sitio: Sitio.pescoco,
    cores: [_vermelho, _verde, _azul, _roxo],
  ),
  Roupa(
    id: 'lacinho',
    nome: 'Laço ao pescoço',
    emoji: '🎀',
    preco: 10,
    sitio: Sitio.pescoco,
    cores: [_vermelho, _preto, _azul, _rosa],
  ),
  Roupa(
    id: 'medalha',
    nome: 'Medalha',
    emoji: '🏅',
    preco: 20,
    sitio: Sitio.pescoco,
    cores: [_dourado, _prateado, _bronze],
  ),
];

// As cores das roupas (usadas acima).
const _rosa = Color(0xFFFF7EB0);
const _vermelho = Color(0xFFE8443A);
const _azul = Color(0xFF3D8BFF);
const _roxo = Color(0xFF9B5DE5);
const _verde = Color(0xFF3DBE6B);
const _amarelo = Color(0xFFFFC93D);
const _lilas = Color(0xFFC9A7FF);
const _branco = Color(0xFFFFFFFF);
const _preto = Color(0xFF2F2A3A);
const _dourado = Color(0xFFFFC21A);
const _prateado = Color(0xFFC8CFD8);
const _bronze = Color(0xFFD08A4E);

// ---------- POÇÕES DA LOJA ----------
// Cada poção enche UMA barra até 100 (para o bichinho escolhido).
//   barra -> que barra enche   preco -> quantas moedas custa
const List<Pocao> pocoes = [
  Pocao(id: 'p_barriga', barra: Barra.barriga, preco: 25),
  Pocao(id: 'p_felicidade', barra: Barra.felicidade, preco: 25),
  Pocao(id: 'p_limpeza', barra: Barra.limpeza, preco: 25),
  Pocao(id: 'p_energia', barra: Barra.energia, preco: 25),
];

// 🎨 O emoji e a cor de cada barra (nas barras lá em cima e nas poções).
const Map<Barra, (String, Color)> aspetoBarra = {
  Barra.barriga: ('🍽️', Color(0xFFFFB86B)),
  Barra.felicidade: ('😊', Color(0xFFFF8FAB)),
  Barra.limpeza: ('🫧', Color(0xFF7CC8F2)),
  Barra.energia: ('⚡', Color(0xFFFFC93D)),
};

// ==========================================
// DAQUI PARA BAIXO NÃO É PRECISO MUDAR NADA
// ==========================================
// São só as "fichas" que descrevem uma comida, uma roupa
// e uma recompensa.

class Recompensa {
  final String id; // nome curto da atividade (para contar as vezes)
  final int moedas;
  final double felicidade;
  final int porDia; // 0 = sem limite
  const Recompensa({
    required this.id,
    required this.moedas,
    required this.felicidade,
    this.porDia = 0,
  });
}

class Comida {
  final String id;
  final String nome;
  final String emoji;
  final int preco;
  final double barriga;
  final double felicidade;
  const Comida({
    required this.id,
    required this.nome,
    required this.emoji,
    required this.preco,
    required this.barriga,
    this.felicidade = 0,
  });
}

enum Sitio { cabeca, olhos, pescoco }

class Roupa {
  final String id;
  final String nome;
  final String emoji;
  final int preco;
  final Sitio sitio;
  final List<Color> cores;
  const Roupa({
    required this.id,
    required this.nome,
    required this.emoji,
    required this.preco,
    required this.sitio,
    required this.cores,
  });
}

/// As 4 barras de cada bichinho.
enum Barra { barriga, felicidade, limpeza, energia }

class Pocao {
  final String id;
  final Barra barra;
  final int preco;
  const Pocao({required this.id, required this.barra, required this.preco});
}

Comida? comidaPorId(String id) {
  for (final c in comidas) {
    if (c.id == id) return c;
  }
  return null;
}

Roupa? roupaPorId(String id) {
  for (final r in roupas) {
    if (r.id == id) return r;
  }
  return null;
}
