# Relatório do redesign "ar e brasa"

Branch: `redesign`, criada a partir da `origin/master` atualizada (97dfb9a).
Nada foi mesclado nem enviado para a `master`. Banco, schema, repositórios,
providers, regras de domínio e rotas **não foram alterados**.

## Resultado final

- `flutter analyze`: **No issues found!**
- `flutter test`: **103 testes, todos passando** (`All tests passed!`), os
  mesmos 103 que já passavam antes de começar.
- Versão: `1.4.0+9`.

**SDK usado:** o Flutter instalado na máquina (3.47.8, Dart 3.13.7) é mais
antigo do que o projeto pede (`sdk: ^3.14.0`) e o `pub get` falhava. Para não
mexer no seu SDK (ele tem um commit local), baixei um Flutter 3.50.0 separado,
a mesma versão do workflow `apk.yml`, numa pasta temporária, e rodei tudo com
ele. Seu SDK em `~/development/flutter` não foi tocado. Para rodar localmente
você vai precisar atualizar o Flutter para 3.50 (ou usar outra instalação).

## Etapas e commits

| Etapa | Commit | O que foi feito |
|---|---|---|
| 1. Marca, ícone, splash, fontes, pictogramas | `a91aee3` | `assets/branding/` trocado pelos arquivos de `design/app-icon/`; `#12161C` → `#0D0F12` no ícone adaptativo e no splash, recursos Android regerados (`flutter_launcher_icons` e `flutter_native_splash`); Oswald/Rubik removidas, Barlow Semi Condensed (500–700) e Barlow (400–700) + licença OFL em `assets/fonts/`; 141 pictogramas recoloridos pelo script; o gerador `tool/exercise_svgs/` recebeu as mesmas cores (senão regerar os SVGs voltaria ao limão); o raio da tela Sobre virou o símbolo novo (`assets/branding/icon.svg`). |
| 2. Tema | `80520f9` | `FolegoColors` nova; `ColorScheme` e todos os temas de componentes (AppBar 30/600 à esquerda, Card sem borda raio 20, NavigationBar, botões, chips, segmented, inputs preenchidos, snackbar, dialog, sheet, slider, switch, progresso, checkbox, date picker); `lime`/`bold` trocados por `accent`/`ember` (recordes em brasa) e aliases removidos; títulos em caixa normal e nomes sem `toUpperCase()`. |
| 3. Componentes e navegação | `ed2a074` | `AppCard` sem borda + variante de destaque com anéis (CustomPaint); `BigStat` 38/600; `ProgressBar` 6 px; `VariationText` com seta e cor conforme a meta; novos `ScreenTitle`/`screenAppBar` (subtítulo em cima), `HeaderAction` (botão quadrado de 40 px), `InfoChip`, `SquareCheck`; `ExerciseImage` com raio 13/18/22; NavigationBar com borda superior. |
| 4. Hoje e Treino de hoje | `2a4a35f` | Hoje: data em cima, atalho do cronômetro, Sequência (brasa) \| Cumprimento, card do treino em destaque com Começar treino/Trocar, metas num card com chip "n de m", pictograma e check. Treino: cabeçalho "Treino de hoje · n de m" + nome do treino, card do exercício com pictograma grande, chip em brasa "Suba para X kg", grade de séries (nº, carga, reps, última, ✓), "+ Série extra", substitutos como chips, barra de descanso em brasa flutuante, anel do cronômetro em ar com brasa nos últimos 3 s. |
| 5. Lançar e Cardio | `e5fed0f` | Chip do dia no cabeçalho, Força/Cardio segmentado, chips de exercício com "· meta N", card com pictograma, "Feito hoje: X de Y", stepper 52 px/54 pt, esforço em 10 botões (escolhido em brasa); cardio em cards e números em Barlow Semi Condensed. |
| 6. Corpo | `04c10c8` | Bloco de destaque da última avaliação (peso, gordura, massa muscular), grade 2×2 com variação, relações num card, metas num card com barras; detalhe, comparação, formulário e metas corporais no mesmo padrão. |
| 7. Evolução, Extrato e Mais | `dad2abc` | Totais em grade, barras semanais (anteriores `#2E3A48`, atual em ar), calendário força/cardio/hoje em brasa, gráfico em linha sem área, recordes com pictograma e valor em brasa; Extrato com destaque; Mais em cards; demais telas com o cabeçalho novo. |
| 8. Fechamento | `d7e6909` | Versão `1.4.0+9`; nenhuma cor fixa fora de `FolegoColors`; README atualizado; correções vistas nas capturas (abaixo). |

O commit seguinte a estes adiciona a pasta `design/` (o material que você
mandou), este relatório e as capturas em `design/capturas-app/`.

## Decisões que tomei sozinho

1. **Saudação mantida.** O mockup mostra "Hoje" como título, mas o app mostra
   "Bora, <nome>" (com perfil) e os testes contam com isso. Mantive a
   saudação; a data ficou como subtítulo em cima, como no mockup.
2. **Botão do cronômetro em Hoje** abre Mais › Cronômetro (a tela de ajustes
   que já existe). Não existe cronômetro avulso no app e eu não criei um.
3. **Treino de hoje continua uma lista** com todos os exercícios. O mockup
   mostra um exercício por vez; transformar em "um por vez" mudaria o fluxo.
   Apliquei o visual do mockup a cada card da lista. O cabeçalho mostra o
   nome do treino (não o de um exercício) e "Treino de hoje · feitos de meta".
4. **Resumo do card do treino** mostra só o que já existia (cardio planejado e
   "n/m exercícios (meta)"); não inventei tempo estimado nem contagem de
   séries, porque a ficha tem opções além da meta de 5 e o número enganaria.
5. **"Suba para X kg"** vira chip em brasa, e a frase da regra ("Bateu 10 reps
   em todas as séries. Suba a carga.") continua logo abaixo, sem mudar.
6. **Cabeçalho da grade de séries** em caixa normal ("Carga", "Reps",
   "Última"), porque o pedido diz que o único lugar com caixa alta é o rótulo
   "TREINO DE HOJE · QUINTA". Pelo mesmo motivo, o rótulo do destaque do Corpo
   ficou "Última avaliação · <data>" em caixa normal (no mockup está em
   caixa alta).
7. **Cor da variação no Corpo** (menta/brasa) só aparece quando há meta
   corporal ativa da métrica: melhorou = andou na direção do alvo. Sem meta,
   fica neutra (cinza), porque o app não sabe se subir ou descer é bom.
8. **Nova avaliação** saiu do botão flutuante e virou o "+" do cabeçalho do
   Corpo, como no mockup (mesma ação, com tooltip "Nova avaliação").
9. **Lançar**: o seletor de data virou o chip do dia no cabeçalho ("Hoje" ou
   "16/12"), abrindo o mesmo calendário com os mesmos limites. A linha
   "Meta: 40 reps" virou "Feito hoje: X de 40 reps", como o pedido descreve.
10. **Cores de aviso**: o laranja antigo servia para tudo. Agora brasa só para
    esforço (sequência, recorde, descanso, meta ousada); atenção (backup
    antigo, troca que substitui outra, "já existe" no CSV, avisos de
    validação) em areia; erro e remoção (botão de excluir, linhas do CSV com
    erro) em coral.
11. **Calendário**: dias de força e de cardio passaram a ser separados (um
    provider novo só de leitura na tela, usando as mesmas consultas de
    antes); dia com os dois conta como força. Legenda "força/cardio" no card.
12. **`NumberField`** (todos os campos numéricos do app) passou a usar a fonte
    dos números, para cardio e avaliações ficarem iguais.
13. **Versão da tela Sobre** estava fixa em "1.0.1"; troquei para "1.4.0".
14. **Testes**: só mudaram buscadores, nenhuma verificação: textos em caixa
    alta → caixa normal; a barra de descanso é achada pela chave do tempo
    (a nota do treino também contém "Descanso"); o botão "Trocar" da folha e
    a aba "Hoje" são pegos pelo último widget (agora há um "Trocar" no card e
    um chip "Hoje" no Lançar); o esforço 7 é achado pela chave `esforco-7`.
15. **Correções da etapa 8** que vieram das capturas: o rótulo dos chips não
    resolvia o estilo por estado e perdia a fonte (ficaria em Roboto); o
    espaçamento entre letras padrão do Material foi zerado (texto ficava
    espalhado); as setas ▲/▼ viraram ícones (a Barlow não tem esses
    caracteres); o número do stepper fica centrado junto da unidade.

## O que ficou pendente ou não pôde ser verificado

- **Não rodei em emulador nem no celular**: não há emulador nem aparelho
  conectado nesta máquina. Para compensar, renderizei as telas principais em
  imagem com as fontes reais e dados de exemplo (teste temporário, apagado
  depois) e comparei com os mockups: estão em `design/capturas-app/`.
  Ícone, splash, notificações e o comportamento ao toque não foram vistos.
- **Workflow `apk.yml`**: ele roda em push de qualquer branch (inclusive
  `master`) e usa Flutter 3.50.0, o mesmo que usei. O push da `redesign`
  dispara uma execução que, se passar, publica uma **pré-release** no GitHub
  (`v1.4.0-build.N`) com os APKs, como já acontece com qualquer push. Não
  fiz merge na `master`, então a execução na `master` só acontece quando
  você mesclar.
- **`assets/branding/icon.svg`** tem um bloco `<metadata>` (assinatura C2PA)
  que o `flutter_svg` ignora com um aviso no log de debug ("unhandled element
  <metadata/>"). Não afeta o desenho; mantive o arquivo como veio.
- **Gerador de pictogramas** (`tool/exercise_svgs/`): troquei as cores, mas
  não rodei o `build.py` para conferir que ele gera exatamente os SVGs atuais.
- Nenhuma cor fixa ficou fora de `FolegoColors`. As únicas cores literais
  fora da paleta são `Colors.transparent`/`Colors.black` (sombra e scrim) no
  próprio tema.

## O que conferir no celular

1. Instalar o APK por cima da versão atual (mesma chave): os dados têm que
   continuar lá (versionCode 8 → 9).
2. Ícone novo na tela inicial (adaptativo e monocromático, Android 13+) e o
   splash em `#0D0F12`.
3. **Hoje**: sequência em brasa, card do treino com os anéis, "Começar
   treino" e "Trocar" (troca e desfazer funcionando), metas com o check e o
   menu de opções/segurar.
4. **Treino de hoje**: lançar uma série pelo ✓ (vira ar suave), segurar o ✓
   para apagar, "+ Série extra", trocar por substituto, a barra de descanso
   em brasa (−15/+15/Pular e o aviso "Bora, próxima série!"), cronômetro de
   prancha (3-2-1, anel em ar e brasa nos últimos 3 s).
5. **Lançar**: chip "Hoje" abre o calendário; stepper, esforço (tocar de novo
   limpa), salvar e o aviso de recorde; aba Cardio.
6. **Corpo**: bloco da última avaliação, cores da variação com uma meta
   corporal ativa, "+" para nova avaliação, comparar.
7. **Evolução**: barras semanais, calendário (força em ar, cardio em ar suave,
   hoje com contorno em brasa), gráfico de métricas, recordes.
8. Leitura geral em sol/luz forte: contraste dos textos cinza
   (`#98A2AE`/`#5F6873`) sobre o fundo.
