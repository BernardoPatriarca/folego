# Fôlego — o Lastro do seu corpo

App Android pessoal para acompanhar a saúde física, irmão do **Lastro**.
O treino funciona como um extrato: de manhã você **planeja** as metas do dia,
depois **lança** o que fez e o esforço, registra o **cardio** com os números
do relógio e as **avaliações corporais**. O app mostra a **evolução**,
**recordes**, **sequência** e um **extrato semanal**.

## Baixar

APK mais recente para Android 7.0 ou mais novo. Todos instalam por cima da
versão que já está no celular, sem perder os dados.

- [folego-arm64-v8a.apk](https://github.com/BernardoPatriarca/folego/releases/latest/download/folego-arm64-v8a.apk): celulares dos últimos anos (64 bits). Na dúvida, baixe este.
- [folego-armeabi-v7a.apk](https://github.com/BernardoPatriarca/folego/releases/latest/download/folego-armeabi-v7a.apk): celulares antigos de 32 bits.
- [folego-x86_64.apk](https://github.com/BernardoPatriarca/folego/releases/latest/download/folego-x86_64.apk): emuladores.
- [folego.apk](https://github.com/BernardoPatriarca/folego/releases/latest/download/folego.apk): universal, funciona em qualquer um (arquivo maior).

Todas as versões: [Releases](https://github.com/BernardoPatriarca/folego/releases).

- 100% offline e local (SQLite). Sem backend, login, analytics nem permissão
  de internet no APK de release.
- Abre direto, sem PIN, e permite prints (pedidos do dono: `FLAG_SECURE`
  desligado).
- Instalação nova já abre com dados de exemplo de uma pessoa fictícia
  (perfil, uma avaliação física e a ficha semanal, em
  `lib/core/db/personal_seed.dart` e `lib/core/db/ficha_seed.dart`), prontos
  para capturas de tela. Esses dados só entram num banco novo: atualizar o APK
  por cima nunca troca os dados de quem já usa o app.
- **Ficha de treino semanal** (schema 3): treino de cada dia da semana com
  exercícios principais e substitutos em ordem de preferência, séries, faixa de
  reps e descanso, já com a ficha do dono (`lib/core/db/ficha_seed.dart`). A
  tela "Treino de hoje" lança carga e reps por série, mostra a última sessão
  como referência e sugere subir a carga quando todas as séries batem o teto.
  Os substitutos aparecem como botões ("Faça este ou: …") e a meta do dia é
  de 5 exercícios (schema 4 somou um 5º exercício aos dias de cardio + core).
- **Cronômetro**: o ✓ de uma série nova inicia o descanso da ficha (barra fixa
  no rodapé, ±15 s, Pular). Exercícios por tempo têm ▶ no campo Tempo
  (3-2-1, anel até o alvo). A tela do treino fica acesa e o fim do descanso
  chega por notificação mesmo em segundo plano. Ajustes em Mais › Cronômetro.
- **Trocar treino**: o botão ⇄ no card "Treino de hoje" (ou na tela do
  treino) faz numa data o treino de outro dia da semana, sem mudar a ficha, e
  pode marcar a troca inversa no outro dia da mesma semana. Fica em `config`
  (`troca_treino:AAAA-MM-DD`), então entra no backup.
- **Catálogo extra** (schema 5): 35 exercícios de máquina, polia, halteres e
  casa, fora da ficha, para adicionar no editor. O schema 5 também dobrou os
  descansos padrão (4 min no 1º exercício, 2,5 min nos demais, 2 min na
  flexão, 1,5 min no core), mantendo tempos ajustados à mão.
- **Extrato e Evolução** contam os treinos da ficha: dias de treino ×
  planejados, dias com a meta de 5, séries e tonelagem; gráfico de dias de
  treino por semana e calendário do mês.
- Os dados só saem do celular pelo backup JSON que você exporta.

## Visual: ar e brasa

Tema escuro, cores chapadas e muito respiro (o design completo está em
`design/`: guia da marca, mockups, tokens e o pedido de redesign).

- **Ar** (`#A9D2F5`, texto escuro por cima) é ação, progresso e seleção;
  **brasa** (`#F27C4A`) é esforço: sequência, recordes, descanso e esforço
  alto, no máximo um elemento grande por tela. Menta (`#6BD4A2`) = melhorou,
  areia (`#F2B65A`) = atenção, coral (`#F2706B`) = erro/remoção. Fundo
  `#0D0F12`, cards `#15181D` sem borda, campos `#1E2229`. Tudo em
  `FolegoColors` (`lib/app/theme.dart`); nada depende só de cor.
- **Fontes**: Barlow Semi Condensed nos títulos e em todos os números
  (algarismos tabulares) e Barlow no texto. Títulos em caixa normal; a única
  caixa alta é o rótulo do card "Treino de hoje".
- **Ícone**: um "f" cuja barra se estica como uma expiração e termina num
  ponto de brasa, em fundo `#0D0F12`. Fontes em `assets/branding/`
  (geradas de `design/app-icon/`); o fundo do ícone adaptativo e do splash
  fica no `pubspec.yaml`.
- **Pictogramas** dos exercícios na mesma paleta (músculo em ar, seta em
  brasa); `design/tools/recolorir_pictogramas.py` converte SVGs antigos.

## Comandos

```bash
flutter pub get
flutter analyze                 # zero erros e avisos
flutter test                    # domínio, repositórios e widgets
flutter run                     # emulador ou celular via USB
flutter build apk --release     # APK universal
flutter build apk --release --split-per-abi   # um APK por arquitetura

dart run flutter_launcher_icons          # regerar ícone (assets/branding/icon*.png)
dart run flutter_native_splash:create    # regerar splash (fundo #0D0F12)
```

O build de release, a chave de assinatura e a instalação no celular estão em
[LEIAME-RELEASE.md](LEIAME-RELEASE.md).

## Estrutura

```
lib/
  main.dart
  app/            tema, rotas (go_router), shell com abas
  core/           banco (schema, migrations, mappers), providers, formatação, widgets comuns
  features/
    today/        plano do dia + repositório de treinos/recordes
    plan/         ficha semanal: Treino de hoje, editor, séries e pictogramas
    logging/      aba Lançar
    cardio/       formulário, card do dia, repositório e CardioSource (v2: Health Connect)
    body/         avaliações, comparador, metas corporais
    progress/     gráficos, cards do mês, linha do tempo de recordes
    statement/    extrato semanal
    catalog/      exercícios e tipos de medida
    settings/     Mais, configurações, backup e importação CSV
  domain/         regras de negócio puras (sem Flutter), 100% testadas
assets/exercises/ pictogramas SVG (gerados por tool/exercise_svgs/build.py)
test/
  domain/         regra de ouro, cumprimento, recordes, sequência, extrato, corpo, CSV
  data/           repositórios com SQLite em memória (sqflite_common_ffi)
  widget/         fluxo de lançamento e telas em 320 dp com fonte 1,3x
```

Camadas: telas → providers (Riverpod) → repositórios → banco. Toda escrita
chama `ref.bumpData()`, e os providers de leitura observam essa "revisão",
então as telas se atualizam sozinhas.

## Decisões de implementação

- **Banco**: `sqflite` (a tabela da especificação). Schema versionado em
  `lib/core/db/schema.dart`; para mudar, adicione a migration da versão
  seguinte e suba `schemaVersion`. Datas em texto ISO `AAAA-MM-DD`.
- **Material**: o Flutter 3.50 separou o Material no pacote `material_ui`;
  o app importa `package:material_ui/material_ui.dart` (o antigo
  `flutter/material.dart` está obsoleto).
- **Regra de ouro**: o "melhor recente" olha só sessões **anteriores** ao dia
  da meta. O produto é arredondado a 6 casas antes do `ceil`, para
  `30 × 1,1` dar 33 (e não 34 por erro de ponto flutuante).
- **Lançar sem plano** cria a meta com alvo = realizado (100% de cumprimento).
- **Recordes**: comparados com todos os outros lançamentos do exercício.
  Corrigir um lançamento para baixo remove o recorde daquele lançamento.
- **Esforço** é opcional no lançamento (1–10 quando informado).
- **Totais do extrato** separados por unidade (repetições e segundos), já que
  somar os dois não faz sentido.
- **Cardio na Evolução**: minutos por semana; semanas sem cardio entram como 0.
- **Ficha × metas diárias**: a ficha usa a mesma tabela `exercicio`. Os
  exercícios novos da ficha entram com `ativo = 0` ("fora das metas diárias"),
  para não lotar a aba Lançar e a regra de ouro, que continuam como antes.
  Séries ficam em `serie`, ligadas a `treino_dia` (contam na sequência) e,
  com carga, viram recordes de carga, gráfico "carga máx." e tonelagem do mês
  na Evolução. Minutos e kcal dos dias de cardio vão para a tabela `cardio`.
- **Progressão**: se a última sessão do exercício bateu `reps_max` em todas
  as séries planejadas, sugere a menor carga usada + o incremento do item
  (2,5 kg; 5 kg em agachamento, leg press, terra romeno e hip thrust; 1 kg em
  elevação lateral e face pull), arredondado a 0,5 kg.
- **Pictogramas**: `python3 tool/exercise_svgs/build.py` regera os SVGs (mesmo
  boneco, proporções e paleta em todos). O arquivo vem do nome do exercício
  sem acento (`Tríceps na polia` → `triceps_na_polia.svg`); sem desenho, o app
  mostra o ícone do grupo muscular.
- **CSV**: a pergunta "Substituir ou pular?" vale para todas as datas
  repetidas de uma vez, na pré-visualização. Colunas desconhecidas podem
  virar tipos de medida novos (categoria "outro", unidade escolhida).
- **Backup**: JSON `{app, formato, schema_version, exportado_em, tabelas}`;
  importar é atômico e recusa versão de schema mais nova.
- **Android**: `allowBackup=false` (fora do backup automático do Google),
  retrato, `minSdk 24`, permissão `INTERNET` removida no manifest de release.
  Permissões: notificações (pedida uma vez, ao abrir o treino), vibração e
  alarme exato (`USE_EXACT_ALARM`) para o aviso do descanso. Sem permissão de
  notificação o cronômetro funciona, só sem aviso em segundo plano.
- **Cronômetro**: baseado no horário de término (não em ticks), então não
  atrasa com a tela apagada. `flutter_local_notifications` exige compileSdk 37
  e desugaring. Canais de notificação são imutáveis no Android: um canal por
  combinação de som/vibração.
- **Massa muscular** em % (`massa_muscular_pct`, schema v2), como na
  avaliação da academia; o campo em kg continua opcional. **Resíduos (%)**
  = 100 − gordura% − massa muscular% é calculado, nunca gravado.
- **Fontes** Barlow Semi Condensed (títulos e números) e Barlow (texto) empacotadas em `assets/fonts/` (OFL 1.1).
