# Design — Fôlego (identidade “ar e brasa”)

Nova identidade visual do Fôlego. **Nenhuma funcionalidade muda**: só marca, cores, fontes, pictogramas e o desenho das telas. Dados, ficha, cronômetro, trocas de treino, backup e tudo mais continuam iguais.

Abra `mockups/marca.html` (guia da marca) e `mockups/telas.html` (telas no celular) no navegador. Capturas em `mockups/screenshots/`. O pedido para o Claude Code está em `prompt-claude-code.md`.

## Conceito

Fôlego é ar. Sai o raio verde-limão (o clichê de app de academia gerado por IA) e entra **ar e brasa**: azul-gelo para ação e progresso, brasa para o esforço (sequência, recordes, descanso, esforço alto). Escuro, calmo e preciso, como um bom relógio de corrida. Continua sendo o irmão do Lastro: mesma estrutura de telas, cada um com sua cor.

## Estrutura

```
design/
├── README.md
├── prompt-claude-code.md
├── logo/                         ícone, símbolo, assinatura e nome em SVG
├── app-icon/                     substitui assets/branding/ (mesmos nomes de arquivo)
│   ├── icon.png, icon.svg, icon_foreground.png, icon_monochrome.png
│   ├── splash.png, splash_android12.png, preview_icon.png
├── fonts/                        Barlow (4 pesos) + Barlow Semi Condensed (3 pesos) + OFL
├── tokens/folego_colors.dart     nova classe FolegoColors (com aliases temporários)
├── tools/recolorir_pictogramas.py  troca as cores dos 141 SVGs de assets/exercises/
└── mockups/                      marca.html, telas.html, mockup.css, img/, screenshots/
```

## Logo

- **Símbolo**: um “f” minúsculo cuja barra se estica como uma expiração e termina num ponto de brasa.
- **Nome**: “fôlego” minúsculo em Barlow Semi Condensed 600 (letras em contorno no SVG).
- Ícone em fundo `#0D0F12`, símbolo em `#A9D2F5`, ponto em `#F27C4A`. Mínimos: ícone 20 px, assinatura 24 px.

## Paleta (tema escuro, o único do app)

| Papel | Cor |
|---|---|
| Ar — ação, progresso, seleção | `#A9D2F5` (texto escuro por cima) |
| Ar suave — destaque, aba ativa, chip | `#1B2633` |
| Brasa — esforço, sequência, recorde, descanso | `#F27C4A` / suave `#2A1A12` |
| Fundo | `#0D0F12` |
| Superfície (cards) | `#15181D` |
| Elevada (campos, pictogramas) | `#1E2229` |
| Borda | `#272C34` |
| Texto / apoio / fraco | `#EEF1F4` / `#98A2AE` / `#5F6873` |
| Menta (melhorou) | `#6BD4A2` |
| Areia (atenção) | `#F2B65A` |
| Coral (erro, desfazer) | `#F2706B` |

Brasa é tempero: no máximo um elemento grande por tela (o número da sequência, a barra de descanso, o recorde).

## Tipografia

- **Barlow Semi Condensed** (500–700): títulos de tela e todos os números, com algarismos tabulares. Substitui a Oswald.
- **Barlow** (400–700): texto, botões, rótulos. Substitui a Rubik.
- Títulos em caixa normal (“Treino de hoje”, “Corpo”), não em CAIXA ALTA.

## Layout (o que muda)

- **AppBar**: título grande à esquerda (30), subtítulo opcional em cima (data, “Superior B · 2 de 5”), ações em botões quadrados de 40 px com fundo de card.
- **Hoje**: card de Sequência (número em brasa) e Cumprimento (barra em ar); card “Treino de hoje” em destaque (fundo ar suave, anéis sutis de “respiração”), com “Começar treino” e “Trocar”; metas do dia em lista com pictograma, séries/carga e check quadrado.
- **Treino de hoje**: cabeçalho com pictograma e meta, chip em brasa “Suba para X kg”, séries em grade (kg, reps, última, ✓); série feita fica em ar suave; substitutos como chips; **barra de descanso** em brasa no rodapé com tempo grande, −15/+15/Pular.
- **Lançar**: Força/Cardio em controle segmentado, exercícios como chips, pictograma grande, stepper com número enorme, esforço 1–10 em botões (selecionado em brasa).
- **Corpo**: última avaliação num bloco destacado com peso, gordura e massa muscular; métricas em grade 2×2 com variação (▲/▼, cor conforme a meta); metas com barra.
- **Evolução**: totais em grade, barras semanais (semana atual em ar), calendário do mês (força em ar, cardio em ar suave, hoje com contorno brasa), recordes com o valor em brasa.
- **Navegação**: mesma barra; indicador em ar suave com ícone em ar (não mais o limão cheio).
