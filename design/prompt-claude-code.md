Quero refazer a identidade visual e o visual das telas do Fôlego, **sem mudar nenhuma funcionalidade**. É o app que eu uso todo dia no treino: banco, ficha, metas, cronômetro, troca de treino, extrato, avaliações, backup e o comportamento de cada tela têm que continuar exatamente iguais. Trabalhe na branch `master`.

Leia antes o `README.md` e o `LEIAME-RELEASE.md` do projeto. Todo o design está em `design/`: leia `design/README.md` e abra `design/mockups/marca.html` e `design/mockups/telas.html` (capturas em `design/mockups/screenshots/`). O resultado tem que ficar igual aos mockups: identidade **ar e brasa**, escuro, cores chapadas, muito respiro, títulos em caixa normal, sem verde-limão, sem neon, sem degradê.

## Como trabalhar

- **Uma etapa por vez.** Antes de editar, me mostre um plano curto (arquivos e riscos). Depois siga sem esperar, a menos que algo contradiga este pedido: aí pare e pergunte.
- Não adiante etapas. Não mude banco, schema, repositórios, providers, regras de domínio, rotas nem textos de regra (só caixa alta → caixa normal e o que estiver escrito aqui).
- Nenhum pacote novo.
- Ao fim de cada etapa:
  1. `flutter analyze` sem erros nem avisos e `flutter test` passando.
  2. Rode no emulador ou no celular (`flutter run`) e compare as telas da etapa com os mockups. Se não conseguir rodar, diga no relatório.
  3. Commit em português, descritivo, na `master`.
  4. Relatório: o que foi feito, arquivos alterados, resultado do analyze/test, o que eu devo conferir no celular.
  5. **Pare** e espere eu mandar a próxima.

---

## Etapa 1 — Marca, ícone, splash, fontes e pictogramas

1. **Branding**: substitua o conteúdo de `assets/branding/` pelos arquivos de `design/app-icon/` (mesmos nomes: `icon.png`, `icon.svg`, `icon_foreground.png`, `icon_monochrome.png`, `splash.png`, `splash_android12.png`, `preview_icon.png`).
2. **Ícone e splash**: no `pubspec.yaml`, troque `#12161C` por `#0D0F12` em `flutter_launcher_icons` (`adaptive_icon_background`) e em `flutter_native_splash` (todas as cores). Regere com `dart run flutter_launcher_icons` e `dart run flutter_native_splash:create` e confira `android/app/src/main/res/`.
3. **Fontes**: copie `design/fonts/*.ttf` e a licença para `assets/fonts/`. No `pubspec.yaml`, troque as famílias `Oswald` e `Rubik` por `BarlowSemiCondensed` (500, 600, 700) e `Barlow` (400, 500, 600, 700). Apague os arquivos da Oswald e da Rubik.
4. **Pictogramas**: rode `python3 design/tools/recolorir_pictogramas.py` na raiz (troca as cores dos 141 SVGs de `assets/exercises/` para a paleta nova; o mapa de cores está no próprio script). Confira alguns no app e procure em `lib/` cores dos pictogramas fixadas no código (ex.: `ColorFilter`, `#C6F432`).
5. Procure outros usos do ícone antigo (raio) e troque, inclusive no `README.md` se houver imagem.

## Etapa 2 — Tema

1. Em `lib/app/theme.dart`, substitua a classe `FolegoColors` e as constantes de fonte pelo conteúdo de `design/tokens/folego_colors.dart`. A classe nova mantém `lime`, `onLime` e `bold` como aliases `@Deprecated`, para o app compilar enquanto a troca acontece.
2. Reescreva o `ColorScheme` e o `buildTheme()`:
   - `primary` = `accent`, `onPrimary` = `onAccent`, `primaryContainer` = `accentSoft`, `onPrimaryContainer` = `accent`; `secondary` = `accent`; `secondaryContainer` = `accentSoft`, `onSecondaryContainer` = `accentStrong`; `tertiary` = `ember`, `onTertiary` = `onAccent`; `error` = `error`; superfícies conforme a classe nova.
   - Títulos (`display*`, `headline*`, `titleLarge`) em `BarlowSemiCondensed`; o resto em `Barlow`. Tire o `letterSpacing` de 0,4 dos títulos.
   - `numberStyle` passa a usar `BarlowSemiCondensed` (mesma assinatura).
   - **AppBar**: título 30/600 à esquerda, fundo `background`, sem tint.
   - **Card**: `surface`, raio 20, **sem borda** (a borda some; o contraste vem da superfície).
   - **NavigationBar**: fundo `surface`, borda superior 1 px `border`, indicador `accentSoft`, ícone selecionado `accent`, rótulo selecionado `text`, demais `textFaint`, altura 68.
   - **FilledButton**: `accent`/`onAccent`, altura 52, raio 16. **Tonal**: `surfaceHighest`/`text`. **Outlined**: borda `borderStrong`. **Text**: `accent`.
   - **Chip/FilterChip/ChoiceChip**: raio 10, fundo `surfaceHigh`, selecionado `accentSoft` com texto `accent`, sem borda.
   - **SegmentedButton**: trilho `surface`, selecionado `surfaceHighest`.
   - **Input**: preenchido `surfaceHigh`, raio 14, sem borda até o foco (1,5 px `accent`).
   - **SnackBar, Dialog, BottomSheet, Slider, Switch, ProgressIndicator** coerentes com isso (sheet em `surface`, raio 24 no topo).
3. Troque em todo o `lib/` os usos de `FolegoColors.lime` por `accent` (ou `ember` quando o significado for esforço/recorde/sequência — ver Etapa 3) e `bold` por `ember`. No fim da etapa não pode sobrar uso dos aliases; aí remova os aliases.
4. Títulos em CAIXA ALTA (`'TREINO DE HOJE'`, `'CORPO'`, `'LANÇAR'`, `'EVOLUÇÃO'`, `.toUpperCase()` em nomes de treino/exercício etc.) viram caixa normal: “Treino de hoje”, “Corpo”, “Lançar”, “Evolução”, nome do treino como está cadastrado.

## Etapa 3 — Componentes compartilhados e navegação

Em `lib/core/widgets/common.dart` e onde mais estiverem:
- **AppCard**: raio 20, padding 16, fundo `surface`, sem borda; variante de **destaque** (fundo `accentSoft`, raio 24, dois ou três anéis concêntricos finos e transparentes no canto superior direito, desenhados com `CustomPaint` ou `Container` com borda) para o card do treino do dia e o bloco da última avaliação.
- **BigStat**: número em `BarlowSemiCondensed` 38/600 com unidade menor em `textSecondary`. A **sequência** usa `ember`; os demais, `text`.
- **ProgressBar**: altura 6, trilho `surfaceHighest`, preenchimento `accent`, cantos arredondados.
- **VariationText**: ▲/▼ + valor + unidade, cor conforme a meta (melhorou = `positive`, piorou = `ember`), nunca só cor.
- **Check de meta/série**: quadrado de 26 px, raio 8, borda `borderStrong`; marcado = fundo `accent` com ✓ `onAccent`.
- **ExerciseImage**: pictograma sobre quadradinho `surfaceHigh` (raio 13 na lista, 18–22 no destaque).
- **Shell**: mesma `NavigationBar`, com o tema novo. Destinos e ícones iguais (pode trocar para variantes outlined/filled mais finas se ficar coerente).
- Títulos de tela com subtítulo opcional em cima (data, “Superior B · 2 de 5”): crie um widget simples para isso e use nas abas principais e no treino.

## Etapa 4 — Hoje e Treino de hoje

Iguais às duas primeiras telas de `telas.html`.
- **Hoje**: subtítulo com a data por extenso; botão do cronômetro à direita. Card de Sequência | Cumprimento (divisor vertical de 1 px). Card do treino da ficha em destaque: rótulo pequeno em caixa alta e espaçado (“TREINO DE HOJE · QUINTA” — é o único lugar com caixa alta), nome do treino 26/600, resumo (exercícios · séries · tempo estimado, se já existir esse dado; se não existir, mostre só o que já existe), botões “Começar treino” (cheio) e “Trocar” (tonal). Dia de descanso e treino trocado mantêm os textos atuais. Metas do dia num card com chip “3 de 5” e linhas com pictograma, nome, “séries × reps · carga” e o check.
- **Treino de hoje**: cabeçalho com voltar, subtítulo “Treino · n de 5”, nome do exercício e o botão ⇄. Card da meta com pictograma grande e a sugestão de progressão como chip em brasa (“Suba para 52,5 kg”). Séries em grade: nº, kg, reps, última, ✓; campos em `surfaceHigh` raio 11; série feita em `accentSoft` com número em `accentStrong`. “+ Série extra” como texto em `accent`. Substitutos (“Faça este ou:”) como chips. **Barra de descanso** fixa acima da navegação: fundo `emberSoft`, borda 1 px brasa a 35%, rótulo “Descanso”, tempo 30/600 em brasa, barrinha de progresso, botões −15 / +15 e “Pular” (cheio em brasa). O cronômetro de exercício por tempo (3-2-1, anel) usa `accent` no anel e `ember` nos últimos 3 s.

## Etapa 5 — Lançar e Cardio

- **Lançar** (terceira tela): título “Lançar” com o chip do dia à direita; Força/Cardio em controle segmentado; exercícios como chips (o que tem meta mostra “· meta N”); card central com pictograma grande, nome, “Feito hoje: X de Y” e o stepper (botões de 52 px, número 54/600 com unidade menor); esforço percebido como 10 botões, selecionado em brasa, e o texto do nível à direita do título; “Salvar lançamento” cheio.
- **Cardio** (formulário e card): mesmos padrões; números (tempo, distância, calorias, FC) em `BarlowSemiCondensed`.

## Etapa 6 — Corpo

Quarta tela. Bloco de destaque com a data da última avaliação e peso, gordura e massa muscular grandes; métricas em grade 2×2 com `VariationText`; relações cintura/quadril e cintura/altura num card simples; metas com barra; histórico, comparação, detalhe e formulário de avaliação no mesmo padrão (campos preenchidos, seções em cards).

## Etapa 7 — Evolução, Extrato e Mais

- **Evolução** (quinta tela): totais em grade 2×2; gráfico de dias de treino por semana com barras arredondadas (`#2E3A48` nas semanas anteriores, `accent` na atual); calendário do mês com dias de força em `accent` (texto escuro), cardio em `accentSoft` (texto `accent`), hoje com contorno em brasa, dias sem treino neutros; gráficos de métrica em linha `accent` (fl_chart, sem área forte); recordes com o valor em brasa.
- **Extrato semanal**, **Mais**, **Ficha/editor de plano**, **Catálogo**, **Cronômetro (ajustes)**, **Backup** e **Importar CSV**: aplique os mesmos componentes, sem mudar fluxos.

## Etapa 8 — Fechamento

- Remova qualquer cor fixa que tenha sobrado fora de `FolegoColors` (liste no relatório se alguma ficar e por quê).
- Atualize o `README.md` (descrição visual, fontes, comandos de ícone/splash) e o `LEIAME-RELEASE.md` se citar cores ou ícone.
- Suba a versão no `pubspec.yaml` para `1.4.0+9` (o `versionCode` do APK vem do número depois do `+`, hoje `8`; o "build 10" das tags do GitHub é só o número da execução do workflow), para instalar por cima **sem perder dados** (mesmo pacote e mesma assinatura).
- Confirme que o workflow `apk.yml` roda na `master` e gera o APK.

## Regras finais

- Funcionalidade e dados intactos. Se uma mudança visual exigir mexer em lógica, pare e pergunte.
- Contraste legível; nada depende só de cor.
- No fim de cada etapa, pare e espere eu mandar a próxima.
