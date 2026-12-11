# 🔒 Área dos pais e ambiente protegido

*Feito a 11/12/2026*

## Como funciona
- A **roda dentada ⚙️** (no ecrã de entrada e no menu) abre um **teclado com 4 bolinhas**.
- **Primeira vez:** os pais escolhem um PIN de 4 números e repetem-no para confirmar.
- **Depois:** é preciso o PIN para entrar. 5 erros seguidos bloqueiam o teclado durante 30 segundos (aparece uma ampulheta).
- Dentro da área dos pais:
  - **Ambiente protegido** (interruptor com escudo)
  - **Mudar PIN**
  - Tempo de utilização e Perfil da criança: ainda "Em breve"

## Ambiente protegido
Quando está ligado, a Bloomin fica **fixada no ecrã** (no Android chama-se *fixar app* / *screen pinning*, função `startLockTask`). A criança não consegue ir para o ecrã inicial nem abrir outras apps. O botão "voltar" no ecrã de entrada também já não fecha a app.

Para sair: ⚙️ → PIN → desligar o interruptor. A app solta o ecrã sozinha.

Se a app voltar ao ecrã depois de ter saído (por exemplo, alguém soltou com os botões do telemóvel), volta a pedir para fixar.

## Limite (explicar aos professores)
Há duas formas de prender uma app no Android:

| | Fixar app (o que usamos) | Modo quiosque a sério |
|---|---|---|
| Configuração | Nenhuma | O telemóvel tem de ser "device owner" (feito por cabo, num telemóvel sem contas Google) |
| Pergunta do sistema | O Android pergunta "Fixar app?" | Não pergunta nada |
| Sair sem o PIN da app | Possível com o gesto do sistema (deslizar para cima e segurar) | Impossível |

Para ficar mais seguro, os pais devem ligar no telemóvel: **Definições → Segurança → Fixação de apps → Pedir PIN antes de soltar**. Assim, mesmo o gesto do sistema pede o PIN do telemóvel.

No iOS a função equivalente é o **Acesso Guiado** (feito nas definições do iPhone, não pela app).

## Código
- `lib/servicos/controlo_parental.dart` → guarda o PIN e o interruptor (ficheiro `pais.json`), fala com o Android
- `lib/telas/pais/pin_page.dart` → o teclado do PIN
- `lib/telas/pais/area_pais_page.dart` → a área dos pais
- `android/app/src/main/kotlin/com/example/bloomin/MainActivity.kt` → `startLockTask` / `stopLockTask`

## Se os pais se esquecerem do PIN
Com o ambiente protegido desligado: Definições do telemóvel → Apps → Bloomin → Armazenamento → Limpar dados (atenção: apaga também as pinturas e as moedas).

Parte do [[Estado atual]] · [[Início]]
