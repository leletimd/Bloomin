# 🐾 Hora de brincar (Bloo e Min)

Jogo de cuidar de dois bichinhos, o **Bloo** (óculos e fato azul) e a **Min** (laço amarelo e roupa cor-de-rosa), parecido com os jogos de bichinhos virtuais. Abre-se a tocar no cartão deles no menu.

**Quase sem palavras**: tudo funciona com desenhos e ícones, para crianças que ainda não leem.

## A casa
Em cima: as **carinhas** para escolher o Bloo ou a Min, as moedas e as **4 barras** do escolhido:
🍽️ barriga · 😊 felicidade · 🫧 limpeza · ⚡ energia (descem com o tempo, mesmo com a app fechada).

Em baixo há um botão (só ícone) para cada **divisão**, cada uma com o seu **cenário desenhado** (em `cenarios.dart`):
- 🍽️ **Cozinha** — os dois sentados a uma mesa pequena; **arrasta** a comida até eles
- 🛁 **Banho** — banheira pequena; **arrasta o sabão** por cima deles (faz espuma) e depois **arrasta o chuveiro** (deita água) para tirar a espuma → ficam limpinhos
- 🛏️ **Quarto** — botão 🌙 apaga a luz: adormecem e a energia sobe; ☀️ acorda. Ao sair do quarto acordam
- 👕 **Roupeiro** — o **guarda-roupa de cada um**; **arrasta** ou toca numa roupa para vestir; aparecem **bolinhas de cor** ao lado para escolher a cor
- 🛒 **Loja** — 🍎 comida, 👕 roupas e 🧪 **poções** (as roupas e as poções são para o bichinho escolhido lá em cima)

A divisão dos **Jogos** saiu da casa (as atividades continuam no menu principal).

Tocar num bichinho dá um carinho ❤️. Números do jogo: [[Preços e moedas]].

## As roupas
Já não são emojis: são **desenhadas no código** (`roupas_desenho.dart`), por isso podem ter **várias cores** e encaixam bem.
Cada imagem de reação tem 3 pontos medidos: **topo da cabeça** (chapéus), **olhos** (óculos) e **pescoço** (cachecol, laço, medalha), e a distância entre os olhos (a roupa cresce com a cabeça). Estão na lista `encaixes`.

**Óculos do Bloo**: nalgumas imagens da folha ele aparece sem óculos (ou com falhas no aro), por isso os óculos dele são **sempre desenhados por cima** (lista `lentesBloo`), em todo o lado (menu, câmara, casa).

## As caras (mais calmas)
A casa só usa estas caras, para não mudarem "à toa":
- normal → feliz
- com fome → preocupado
- triste → chorar
- com fome **e** triste → tonto
- com sono (energia baixa) → aborrecido
- a dormir → dormir

E só 3 coisas mudam a cara durante 4 segundos: **carinho** → coração, **comer** → estrelas, **banho** → estrelas.
As outras reações (festa, fixe, surpreso…) continuam nas celebrações e na câmara.

Código: `lib/telas/bichinhos/` (`cuidar_page.dart` é a casa)

Parte do [[Estado atual]] · [[Próximos passos]] · [[Início]]

## Caras e sons (11/12/2026)
Folha nova numerada (Min / Bloo):
- Tranquilos: 1 / 12 (cara normal)
- Com fome: 27 / 23
- Com sono ou a dormir: 10 / 21
- Não felizes: 30 / 20
- No banho: 7 / 14 (Min de olhos ><, Bloo com olhos em espiral)
- Normal / bem: 1 / 12. Olhos de estrela 5 / 16 só uns segundos ao comer e no fim do banho
- Alisar com o dedo (festinhas): 11 / 22 com corações
- Bater (toque rápido): saltam para trás com 29 / 25 e som de tapa

Sons criados com matemática em `lib/servicos/sons_bichinhos.dart`: toque (tapa), carinho, comer (mastigar), sabão, chuveiro, vestir, moeda, poção, luz, estrelas.

## Sala (11/12/2026)
A casa abre na sala (🛋️): sofá, janela e tapete. A pilha de livros abre os jogos educativos (por agora só diz que estão a caminho) e o piano abre os Pequenos músicos. Desenhos em `cenarios.dart` (SalaPainter, LivrosPainter, PianoPainter).
