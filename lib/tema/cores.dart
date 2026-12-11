import 'package:flutter/material.dart';

// ==========================================
// CORES DA BLOOMIN
// ==========================================
// As cores ficam num ficheiro próprio para que
// todos os ecrãs (main.dart, câmara, ...) possam
// usar as mesmas cores sem repetir código.
//
// COMO MUDAR UMA COR:
//   Cada cor está escrita assim: Color(0xFF F5C5D1)
//                                        ^^ ^^^^^^
//   - "0xFF" fica sempre igual (quer dizer "cor sólida").
//   - Os 6 caracteres a seguir são o código da cor (hexadecimal),
//     o mesmo que aparece em sites como https://htmlcolorcodes.com
//     (lá aparece como #F5C5D1; aqui tira-se o # e põe-se 0xFF).
//   Exemplo: para um rosa mais forte, troca 0xFFF5C5D1 por 0xFFFF8FAB.
//
// Ao mudar uma cor aqui, ela muda em TODOS os ecrãs da app.
// Para criar uma cor nova, copia uma linha e muda o nome e o código.

const Color rosa = Color(0xFFF5C5D1); // cartão "Hora de brincar", degradê
const Color lilas = Color(0xFFC49BE8); // botão ▶, ícones, botões principais
const Color verde = Color(0xFFBFE3C9); // cartão "Pequenos descobridores"
const Color amarelo = Color(0xFFFFE4A5); // cartão "Mundo das cores"
const Color creme = Color(0xFFFFF5E7); // cor de fundo dos ecrãs
const Color roxo = Color(0xFF715B85); // títulos, ícones e mensagens
const Color texto = Color(0xFF594D65); // cor do texto normal
