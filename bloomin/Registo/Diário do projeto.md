# 📓 Diário do projeto

O que fomos fazendo, do mais recente para o mais antigo.

## 10/12/2026 (mais tarde)
- Depois de a Letícia testar: óculos do Bloo agora são desenhados por cima (as imagens tinham falhas ou não tinham óculos); roupas **desenhadas no código** com **cores à escolha** e a encaixar em cada cara; caras mais calmas (só 6 caras normais e 3 rápidas); banheira e mesa mais pequenas e bichinhos maiores; banho só com sabão e **chuveiro de arrastar**; saiu a divisão dos Jogos; quase tudo sem texto (ícones); **poções** na loja que enchem uma barra ([[Hora de brincar]], [[Preços e moedas]])

## 10/12/2026 (noite)
- A casa do Bloo e da Min ficou parecida com os jogos de bichinhos virtuais: **6 divisões** com cenário desenhado (cozinha com mesa, banho com banheira e chuveiro, quarto com botão de apagar a luz, roupeiro, jogos e loja). A comida, o sabão e as roupas **arrastam-se** até eles. Cada um tem o **seu guarda-roupa** e as roupas encaixam na cabeça, olhos ou pescoço de cada um. Novas barras: **limpeza** e **energia** ([[Hora de brincar]])
- Emoções mais calmas: uma para fome (gritar), uma para triste (chorar), uma para os dois (tonto), sono (aborrecido); as reações rápidas duram 5 segundos
- 500 moedas para testar (modo de teste em `precos.dart`) ([[Preços e moedas]])
- Instalado no Pixel

## 10/12/2026
- A Letícia mandou a folha com as **16 reações** de cada bichinho. Recortámos as 32 imagens (fundo transparente) para `assets/images/bichinhos/` e o desenho feito com código foi trocado por elas. Agora a cara muda com as barras e com o que a criança faz (carinho, comer, vestir, dormir…), e aparecem também no menu, na câmara e nas estrelinhas ([[Hora de brincar]], [[Celebração]])
- O ficheiro do Gemini (`reconhecedor_gemini.dart`) tinha sido apagado mas a câmara ainda precisava dele e a app não compilava; foi reposto do GitHub
- Ligámos a pasta do jogo ao Obsidian e criámos este cofre como "cérebro" do projeto ([[Início]])
- Resumo do que já estava feito: câmara offline, pintura, música, celebração e o jogo do Bloo e da Min (ver [[Estado atual]])

## Antes
- Câmara: primeiro com ML Kit, depois Gemini, e por fim **EfficientNet no dispositivo** porque não foi possível criar a chave do Gemini ([[Decisões]])
- Pintura com 9 desenhos, folha em branco, lápis, borracha, 4 molduras e galeria ([[Mundo das cores]])
- Piano com 6 músicas, bateria e violão ([[Pequenos músicos]])
- Estrelinhas de celebração ([[Celebração]])
- Jogo de cuidar do Bloo e da Min, com comida, roupas, loja e moedas ([[Hora de brincar]])
- Código todo comentado e documento explicativo: https://claude.ai/artifact/Rg82wCsDExMaZhMSE9zaNu

Voltar ao [[Início]]

## 11/12/2026
- Nova folha de expressões recortada; cada estado tem a sua cara (ver Hora de brincar).
- Festinhas a alisar e toque que faz saltar para trás.
- Sons na casa (chuveiro, sabão, comer, toque, loja...).
- Recorte melhorado: os sapatos escuros já não desaparecem (pés inteiros).
- Banho com as caras 7 e 14; tapa ao bater; som de mastigar.
- Nova sala com livros (jogos educativos) e piano (música).
- Rascunho do **relatório da PAP (1.ª fase)** feito no modelo da escola, com diagramas e testes (6 testes automáticos a passar). Ver [[Relatório PAP]].
- Relatório refeito com base no pré-relatório (nome, objetivos, cronograma, riscos e soluções existentes) ([[Relatório PAP]]).
- **Área dos pais com PIN**: teclado de 4 bolinhas, criar e mudar o PIN, 5 erros = 30 s de espera. **Ambiente protegido**: a Bloomin fica fixada no ecrã (fixar app do Android) e só sai com o PIN ([[Área dos pais]])
- **Relatório v3**: refeito com o logótipo, o Bloo e a Min, capturas de ecrã reais de todos os ecrãs e a área dos pais/ambiente protegido como feitos (48 páginas). Preparadas as respostas do formulário da 1.ª avaliação intermédia, manuais em rascunho e evidências ([[Relatório PAP]])
