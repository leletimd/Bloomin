# Formulário da 1.ª avaliação intermédia: respostas prontas

Copia cada resposta para o campo com o mesmo número. Revê tudo antes de enviar e muda o que quiseres.

---

## 1. O que já está feito face ao cronograma

No pré-projeto planeei: pesquisa (out.–nov.), levantamento de requisitos (nov.–dez.), modelação (dez.–jan.), implementação (dez.–fev.), testes (fev.–abr.), deploy e portefólio (mar.–abr.) e relatório (mar.–abr.).

A pesquisa e o levantamento de requisitos estão concluídos. A modelação está quase concluída: tenho diagrama de contexto, casos de uso, modelo de dados, arquitetura, mapa de navegação e guia de estilo. A implementação começou em novembro, antes do previsto, porque fazer os primeiros ecrãs ajudou-me a definir os requisitos e o design. Já funcionam no telemóvel Android:
- a câmara que reconhece objetos sem internet e diz o nome em sílabas e com voz;
- a pintura, com 9 desenhos, molduras e galeria;
- a casa do Bloo e da Min (cozinha, banho, quarto, roupeiro, loja e moedas);
- a área dos pais com PIN e o ambiente protegido, que fixa a app no ecrã.

Também já tenho 6 testes automáticos, que passam todos, e um rascunho do relatório.

Não há nada atrasado. Ainda faltam os jogos educativos, o tempo de utilização, o perfil da criança, os testes com crianças, o APK final e o portefólio, que estão planeados para as próximas fases.

## 2. Requisitos e modelação

**Requisitos funcionais:**
- Já implementados: reconhecer o objeto fotografado e dizer o nome em sílabas e voz; funcionar sem internet; pintar desenhos com lápis, borracha e cores; molduras e galeria; cuidar do Bloo e da Min; loja com moedas; ganhar moedas nas atividades; celebração; área dos pais com PIN; ambiente protegido no Android.
- Por fazer: jogos educativos (contar, letras, cores, formas, memória) e tempo de utilização.
- Parcial: ligação opcional ao Gemini (adiada).

**Requisitos não funcionais:** funcionar offline; ser usável por crianças que não leem (ícones, voz, botões grandes); não recolher dados pessoais (RGPD); a chave da API nunca ir para o código; segurança (PIN de 4 números, bloqueio de 30 s ao fim de 5 erros e app fixada no ecrã); funcionar em Android e iOS (Flutter); código comentado em português e fácil de alterar.

**Modelação feita:**
- diagrama de contexto;
- diagrama de casos de uso (criança e pais);
- modelo de dados (ficheiros JSON: bichinhos.json, pais.json e galeria);
- mapa de navegação;
- guia de estilo (cores, logótipo e expressões do Bloo e da Min).

No relatório da 1.ª fase está o mapa de navegação (capítulo 4); os outros diagramas vão nas evidências.

## 3. Documento do projeto / relatório
Carregar: **Relatorio_PAP_Bloomin_1fase.pdf**.

## 4. Evidências
Carregar: **Evidencias_Bloomin.zip**. Tem duas pastas:
- capturas: entrada e menu, câmara, pintura, casa e área dos pais, mais o logótipo e as expressões;
- diagramas: os 6 diagramas.

Se o formulário não aceitar ZIP, carrega as imagens soltas.

## 5. Repositório Git
⚠️ **Antes de enviar:** o repositório está privado e ainda falta enviar muito trabalho para lá (ver o fim deste ficheiro). Escolhe uma das opções:

- Se o tornares público:
  > https://github.com/leletimd/Bloomin (repositório público, ramo main)
- Se o deixares privado:
  > https://github.com/leletimd/Bloomin. O repositório é privado; adicionei o professor como colaborador com o utilizador/e-mail: **[escreve aqui o utilizador ou e-mail do professor]**

## 6. Como testar o projeto
O Bloomin é uma aplicação Android. Não tem versão online. Para testar, basta instalar o ficheiro APK que vai em anexo (campo 9) num telemóvel Android com câmara. Não precisa de internet.

Não há logins nem contas: a aplicação não pede nome, e-mail nem palavra-passe, e não guarda dados pessoais. O único código é o PIN da área dos pais, que é criado por quem testa na primeira vez (sugestão: 1234).

Não são precisos dados de exemplo. A casa do Bloo e da Min já começa com moedas e comida, e a galeria enche-se à medida que se pinta.

Para ver o ambiente protegido: roda dentada → criar PIN → ligar «Ambiente protegido» → aceitar «Fixar app». Para sair: roda dentada → PIN → desligar.

## 7. Instruções de acesso e utilização
**Requisitos:** telemóvel Android com câmara (testado num Google Pixel). Não precisa de internet.

**Instalar:**
1. Copiar o ficheiro Bloomin.apk para o telemóvel.
2. Tocar nele e permitir «Instalar apps desconhecidas».
3. Tocar em Instalar e depois em Abrir.

**Usar:**
1. Tocar no botão da imagem de entrada para abrir o menu.
2. **Pequenos descobridores:** tirar uma foto a um objeto (permitir a câmara) e ouvir o nome em sílabas.
3. **Mundo das cores:** escolher um desenho, pintar, tocar em OK e escolher a moldura. O quadro fica guardado na galeria.
4. **Hora de brincar:** usar os botões de baixo para mudar de divisão e arrastar comida, sabão ou roupas até ao Bloo ou à Min. As moedas compram coisas na loja.
5. **Área dos pais:** tocar na roda dentada, criar um PIN de 4 números e ligar o ambiente protegido.

**Para correr a partir do código:** instalar o Flutter 3.47 e o Android Studio. Depois, na pasta do projeto, correr `flutter pub get` e `flutter run` com o telemóvel ligado por USB. Os passos completos estão na Documentação técnica (campo 8).

## 8. Manuais
Carregar: **Manual_de_utilizacao_Bloomin.pdf** e **Documentacao_tecnica_Bloomin.pdf**. São rascunhos e ficam completos na fase final.

## 9. Cópia do projeto para testar
Carregar: **o APK**. Este tens de gerar no teu PC (ver abaixo).

---

## 10 a 23. Autoavaliação (MD703): só sugestões, quem escolhe és tu

| N.º | Pergunta | Sugestão | Porquê |
|---|---|---|---|
| 10 | Identifiquei com clareza o problema | Sempre | O problema está bem definido no pré-relatório |
| 11 | Tema relevante e coerente com o curso | Sempre | É uma app móvel com IA, dados e sistemas operativos |
| 12 | Pesquisei informação | Sempre | Documentação, apps existentes e lock task/Acesso Guiado |
| 13 | Organizei a informação | Sempre | Obsidian com estado, decisões, diário e próximos passos |
| 14 | Defini atividades/metodologias | Sempre | Metodologia incremental com cronograma |
| 15 | Atingi os objetivos | Às vezes | Muitos já estão feitos, mas faltam os jogos e os testes com crianças |
| 16 | Organizei as fases | Sempre | Ou «Às vezes», porque a implementação começou antes da modelação |
| 17 | Cumpri os prazos | Sempre | Estás adiantada em relação ao cronograma |
| 18 | Trabalhei com autonomia e iniciativa | Sempre | Criaste as personagens e testaste sozinha no telemóvel |
| 19 | Mobilizei saberes de várias áreas | Sempre | Programação, POO, Bases de Dados, Sistemas Operativos |
| 20 | Linguagem clara e precisa | Sempre | |
| 21 | Pedi ajuda aos orientadores | Responde tu | Só tu sabes quantas vezes falaste com o orientador |
| 22 | Ultrapassei as dificuldades | Sempre | Câmara e ambiente protegido resolvidos |
| 23 | Cumpri o Regulamento da PAP | Sempre | Se entregaste tudo a tempo |

Sê honesta: o professor compara isto com o que vê no relatório.

## 24. Dúvidas ou dificuldades
Até à 2.ª avaliação intermédia, espero ter mais dificuldades em:
- criar os jogos educativos (contar, letras, cores, formas e memória) de forma simples para crianças que ainda não leem;
- implementar o tempo de utilização, que tem de continuar a contar com a aplicação fechada;
- organizar os testes com crianças, com autorização dos encarregados de educação, e o questionário aos pais;
- testar em iOS, porque não tenho um iPhone nem um Mac.

Tenho também uma dúvida: se a fixação de app do Android chega como «ambiente protegido», ou se devo tentar o modo quiosque completo (device owner), que é mais difícil de configurar.

---

## O que tens de fazer antes de enviar

1. **Enviar o trabalho para o GitHub.** Há 4 commits que ainda não foram enviados e muitas pastas novas fora do Git, por exemplo: área dos pais, música, pintura, bichinhos, imagens do Bloo e da Min e testes. Na pasta `C:\PAP\bloomin`, corre:
   ```
   git add .
   git status
   git commit -m "Área dos pais, ambiente protegido, música, pintura, casa do Bloo e da Min"
   git push
   ```
   No `git status`, confirma que **chave_gemini.json NÃO aparece**. Já está no .gitignore, por isso não deve aparecer.
2. **Repositório:** no GitHub, abre Settings → General → Danger Zone → *Change visibility* → Public. Ou, em alternativa, Settings → Collaborators → *Add people* → utilizador do professor.
3. **Gerar o APK:** na mesma pasta, corre `flutter build apk --release`. O ficheiro fica em `build\app\outputs\flutter-apk\app-release.apk`. Muda-lhe o nome para `Bloomin.apk` e carrega-o no campo 9. **Não** uses `--dart-define-from-file=chave_gemini.json`: se usares, a tua chave fica dentro do APK.
4. **Apagar `test\widget_test.dart`**, que está vazio e faz o `flutter test` dar erro.
