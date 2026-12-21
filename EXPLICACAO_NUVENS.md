# Como as nuvens do yDream funcionam

Documento de leitura do código atual (sem alterar shader). Explica o que cada
etapa faz e qual é o objetivo provável de cada decisão. Arquivos centrais:

| Arquivo | Papel |
|---|---|
| `shaders/lib/cloud_coverage.glsl` | cobertura diária do céu → limiar (`umbral`) do campo |
| `shaders/lib/cloud_noise.glsl` | campo de ruído, 3 geradores, coluna e densidade 3D |
| `shaders/lib/volumetric_clouds.glsl` | marcha do raio, marcha de luz, Beer-Lambert, cor por amostra |
| `shaders/lib/cloud_palette.glsl` (`src/` e `lib/`) | cores base `cloudColor` / `darkCloudColor` |
| `shaders/lib/cloud_shadow.glsl` | sombra analítica das nuvens no chão |
| `shaders/lib/volumetric_clouds_vertex.glsl` | calcula `umbral` e as cores no vertex das etapas |
| `shaders/common/composite_fragment.glsl` | chamada principal de `get_cloud` (céu) |
| `shaders/lib/water_compose.glsl`, `shaders/common/water_blocks_fragment.glsl`, `shaders/common/solid_dh_water_fragment.glsl` | nuvem refletida na água e na janela de Snell |
| `shaders/common/deferred_fragment.glsl` | também inclui a marcha (outras dimensões/compat) |
| `shaders/gbuffers_clouds.*` + `common/clouds_blocks_fragment.glsl` | nuvem vanilla em blocos (outro caminho, opcional) |
| `shaders/lib/config.glsl` | todos os sliders e constantes |

> Aviso: `PLANEJAMENTO_NUVENS.md` descreve o redesenho antigo (mapa de altura
> com base/topo). O código atual **não** é mais isso: é um campo de densidade
> 3D por coluna, com 3 geradores e duas camadas. Alguns comentários nos
> headers de `cloud_noise.glsl` e `volumetric_clouds.glsl` ("flat base",
> "erosion-billowed top") também ficaram defasados em relação ao código.

---

## 1. Objetivo provável do sistema

Substituir as nuvens em blocos do Minecraft por **nuvens volumétricas
procedurais**, calculadas em tela cheia (ray marching), que:

- tenham **formato orgânico** (bancos, bordas quebradas, núcleos mais altos)
  em vez de uma laje plana;
- **combinem com o resto da atmosfera**: a mesma cor de céu/sol/chuva,
  sombra no chão alinhada com as aberturas do céu, reflexo na água igual ao
  céu de cima;
- tenham **iluminação física plausível** (topo claro, base escura, borda
  prateada perto do sol, auto-sombra) usando Beer-Lambert + Henyey-Greenstein;
- **variem ao longo do tempo** (ciclo dia/noite de 10 padrões diários e chuva
  que fecha o céu) e sejam **controláveis** por vários sliders;
- sejam **estáveis temporalmente** (o ruído da marcha é pontilhado por pixel e
  resolvido pelo TAA, com o TAA sabendo a profundidade real da nuvem).

Tudo no shader serve a esses cinco pontos. O código é altamente parametrizado
(um shaderpack configurável), não um modelo meteorológico: é uma aproximação
artística barata em GPU.

---

## 2. Pipeline de dados (visão de cima)

```
worldTime/worldDay  ──►  cloud_daily_coverage()       (0..1)
                              │
                              ▼
                     cloud_threshold_from_coverage()  (limiar no ruído)
                              │  + CLOUD_SPARSITY, chuva
                              ▼
                          umbral  ──────────────────────────┐
                                                           │
posição XZ ──► cloud_field_parts()  ──► 2 octavas + warp   │
                    │                                      ▼
          cloud_generator_weights() ──► G1 / G2 / G3  (blend por valor do campo)
                    │
          cloud_generator_field()  ──► campo próprio de cada gerador
                    │
          cloud_generator_column() ──► cobertura e espessura da coluna
                    │
          cloud_density_layer_er() ──► perfil vertical + erosão 3D  (0..1)
                    │
                    ▼
       cloud_layer_density() / cloud_density_at()  ──► densidade(p)
                    │
                    ├──► get_cloud()          (marcha do olhar: composite/água/DH)
                    ├──► marcha de luz        (auto-sombra, dentro de get_cloud)
                    └──► cloud_coverage_at()  (sombra no chão)
```

A mesma função de campo é usada por todos os consumidores — é isso que garante
que nuvem, sombra no chão e reflexo na água fiquem alinhados.

---

## 3. Cobertura e limiar (`cloud_coverage.glsl`)

- `cloud_variation_targets(variation)` guarda, para cada um dos 10 padrões
  diários, 4 coberturas-alvo: madrugada, tarde, crepúsculo e noite
  (configs `CLOUD_DAY1_DAWN` … `CLOUD_DAY10_NIGHT`, em %).
- `cloud_daily_coverage()`:
  - `day = worldDay mod 10` escolhe o padrão do dia;
  - `dayFrac = worldTime / 24000` interpola suavemente entre os 4 alvos ao
    longo do dia (0 = 06:00, 0.25 = 12:00, 0.5 = 18:00, 0.75 = 00:00);
  - perto da virada do dia (~1,5 h de cada lado) faz **crossfade** com o
    padrão do dia vizinho, para a mudança nunca ser um degrau;
  - divide por `CLOUD_SPARSITY` (slider "esparsidade": aumenta o limiar, ou
    seja, abre mais buracos sem mudar a densidade interna da nuvem).
  - Com `CLOUD_DAILY_VARIATION == 0`, retorna `-1` e o chamador usa um limiar
    fixo baseado em `0.62 / CLOUD_SPARSITY`.
- `cloud_threshold_from_coverage()` converte cobertura-alvo em limiar do ruído
  por uma curva por faixas (`0.25 → 0.585`, `0.50 → 0.484`, `0.75 → 0.415`,
  `1.0 → 0.27`). O comentário explica que os pontos foram medidos nos
  quantis reais do campo (média ≈ 0.49, desvio ≈ 0.11), para "30% de
  cobertura" cobrir de fato ~30% do céu em vez de saturar.
- `cloud_rain_close() = pow(rainStrength, 0.8)` — a chuva fecha o céu
  gradualmente em toda a intensidade.
- `cloud_daily_umbral()` = limiar diário misturado com `0.42` conforme a chuva.
  A camada inferior mantém aberturas mesmo em chuva forte; a superior
  (`cloud_upper_umbral()`) fecha até ~0.08 (overcast), criando um céu de
  tempestade em duas camadas.
- O `umbral` final passa por `cloud_umbral_with_density()`: `CLOUD_DENSITY`
  agora controla **extinção/opacidade** (`densScale` na marcha) e só desloca o
  limiar numa faixa contida (`-(CLOUD_DENSITY - 1) * 0.04`, clamp 0.05..0.84).
  O antigo `umbral / CLOUD_DENSITY` saiu: em 0.6 ou 1.4 ele empurrava o limiar
  para fora da faixa útil do ruído. Céu, sombra e água usam o mesmo helper.

**Objetivo provável:** céu que varia de forma natural (dia a dia, hora a hora,
chuva) sem "pop" visual, com um único escalar (`umbral`) controlando tudo —
e o mesmo limiar alimentando nuvem e sombra.

---

## 4. Campo de ruído e forma (`cloud_noise.glsl`)

### 4.1 Fonte do ruído
- Textura 2D em tons de cinza `textures/clouds_natural_512_R_8bit.png`,
  ligada ao slot `gaux2` (colortex5) via `shaders.properties`
  (`texture.composite.gaux2`, `texture.deferred.gaux2`, etc.). O comentário
  registra que nomes arbitrários de sampler não funcionaram no Iris; `gaux2`
  é o caminho comprovado.

### 4.2 Warp (variação por banco) — `cloud_warp(posXZ)`
- Amostra 2 valores do ruído deslocados (`+0.37,0.71` e `+0.83,0.19`),
  subtrai 0.5, e gera uma pequena oscilação senoidal no tempo
  (`sin(phase), cos(0.73·phase)`) com fase derivada do próprio ruído.
- Retorna um deslocamento limitado (`CLOUD_WIND_AMP = 0.05·CLOUD_WIND_VARIATION`,
  com wobble reduzido para 0.25) aplicado às coordenadas de amostragem — não é velocidade, é um "wobble"
  por banco, para os bancos não se moverem todos idênticos. O movimento
  principal continua sendo a deriva uniforme do tempo adicionada em
  `cloud_field_parts` (`frameTimeCounter · CLOUD_HI_FACTOR/LOW_FACTOR`).

### 4.3 Duas octavas — `cloud_field_parts(posXZ, lod)`
- `base`: amostra do ruído em `posXZ · CLOUD_NOISE_SCALE + tempo·HI + warp`.
- `detail`: segunda amostra rotacionada 37° (`cloud_noise_uv`: `(0.8x-0.6y, 0.6x+0.8y)`),
  escala `·1.7`, tempo `LOW_FACTOR·1.2`, mesmo warp.
- Só 2 fetches de textura para as duas octavas, e devolve `vec2(base, detail)`
  para que os 3 geradores derivem estruturas diferentes sem novos fetches.

### 4.4 Três geradores (G1/G2/G3) — a ideia central do desenho atual
Em vez de um único campo, o valor normalizado `v ∈ [0,100]` (campo misto entre
as duas octavas, remapeado do limiar até o teto ~0.72) seleciona **pesos de
partição da unidade** com `cloud_generator_weights()`:

- `v ∈ [0,48]`: **G1** — "franjas/bordas" (mistura 0.55× o detalhe, mais lisa);
- `v ∈ [18,78]`: **G2** — "corpo" (mistura normal `CLOUD_DETAIL_WEIGHT`);
- `v ∈ [40,100]`: **G3** — "núcleos densos" (mistura 1.35× o detalhe).

O seletor usa um campo mais suave (`cloud_generator_selector`: 0.4× do peso de
detalhe) e a normalização tem piso de span 0.12, para G3 não fatiar em ilhas
minúsculas nem sumir em céu esparso. Acima de umbral 0.58→0.72, G3 é dobrado
em G2 (céu muito esparso só tem fiapos, não núcleos). Os pesos **sempre somam
1** (verificado por `qa/cloud_generators_check.py`). O
comentário explica o motivo histórico: o campo bruto vive em 0.3–0.7, então
sem normalizar tudo caía em G1/G2 e G3 nunca aparecia.

Cada gerador tem seu próprio campo (`cloud_generator_field`) e sua própria
erosão (`cloud_generator_erosion`: G1 usa só a 1ª amostra, G2 mistura 65/35,
G3 mistura 75% da 2ª).

**Objetivo provável:** dar **hierarquia morfológica** às nuvens — franjas finas
e macias nas bordas, corpo equilibrado no meio, torres/núcleos densos e
quebrados no centro — reutilizando as mesmas 2 amostras horizontais.

### 4.5 Coluna por gerador — `cloud_generator_column(raw, umbral, gen, soft)`
- `cov = smoothstep(umbral+dead, umbral+edge, raw)`: cobertura 0..1 da coluna.
  `dead` foi rebaixado de 0.02 para 0.008 (0.004 nas sombras) e `edge` foi
  alargado para 0.12/0.11/0.10 (0.14 em `softCoverage`), suavizando a borda
  sem desperdiçar a faixa útil.
- `thickness = max(pow(cov, 1.5) · scale, 0.12·scale·smoothstep(0,0.02,cov))`
  (`scale` = 0.72/0.84/0.96): o `cov³` colapsava colunas de borda em ~0.002 da
  camada (fiapos/scanlines). O `pow 1.5` mantém a hierarquia borda rasa/core
  alto e o piso dá volume físico a qualquer banco válido, sumindo de forma
  contínua em `cov = 0`.
- Em chuva (`cloud_rain_close()`) a espessura é misturada para 0.72 com peso
  `rain·0.75·smoothstep(0, 0.08, cov)`: a tempestade cresce em volume, não só
  em cobertura, e a rampa de cobertura impede que a franja externa pule para
  parede de altura total em `cov ≈ 0`. Nunca vira altura 1 (topo/base continuam
  variando por coluna, sem plano reto ao nível do olho).
- Retorna `(cov, thickness)`; `cov <= 0` zera tudo.

### 4.6 Densidade 3D dentro da coluna — `cloud_density_layer_er()`
Recebe o ponto 3D `p`, a coluna `(cov, thickness)`, `baseY/topY` da camada e
uma amostra de erosão:
- `h = layerH · thickness` — altura real da coluna;
- `off = (0.04 + (1-cov)·0.18) · layerH`, limitado a `layerH - h` — **não há
  base plana**: colunas finas começam um pouco mais altas e densas ancoram
  baixo, mas o deslocamento foi limitado a 22% da camada (era 49%) para não
  esmagar o núcleo de colunas de cobertura média;
- `rel = (p.y - baseY - off)/h`; fora de `0..1` → densidade 0;
- o perfil vertical é deformado por erosão 3D:
  `t = rel + (er-0.5)·CLOUD_EROSION_AMOUNT·(0.12·t + 0.55·t²)·erMask`, com
  `erMask` mais fraco em franjas finas (0.55→1.0). A inclinação vertical da
  erosão caiu de 0.6/0.8 para 0.35/0.45 para não rasgar bancos em tiras;
- `prof = smoothstep(0,0.12,t)·(1-smoothstep(0.35,1.0,t))` — topo arredondado
  (cai suavemente de 0.35 a 1.0) e base com subida suave em 0.12;
- `side = smoothstep(0,0.55,cov)` — silhueta lateral depende **só** da
  cobertura, sem erosão: erosão nas laterais cavava "manchas isoladas" ao
  lado da borda da nuvem (comentário no código).

Erosão 3D — `cloud_erosion_parts(p)`:
- 2 amostras de ruído 2D com a altura **dobrada** nas coordenadas
  (`x + 0.35y, z + 0.45y`), em escala `CLOUD_EROSION_SCALE = CLOUD_NOISE_SCALE·3`,
  com deriva no tempo; amostradas em **mip 1** (mais suave) para não
  "salpicar" a silhueta na resolução da marcha;
- a inclinação (~1 tile a cada 800 blocos) faz os "billows" variarem com a
  altura em vez de ser uma silhueta 2D extrudada.

### 4.7 `cloud_layer_density` e `cloud_density_at`
- `cloud_layer_density(p, baseY, topY, umbral, useErosion)`:
  rejeita fora da faixa; calcula `parts` em LOD 2.0 (note: **LOD 2.0 fixo**,
  mais barato/filtrado que LOD 0, também usado pela sombra), o campo misto,
  os pesos dos 3 geradores, as 3 colunas (só para peso > 0.0001) e soma
  `w · density_layer` de cada gerador. `useErosion=false` zera a erosão
  (usado na marcha de luz: auto-sombra mais barata e macia).
- `cloud_density_at(p, umbralLower, umbralUpper, useErosion)`: densidade
  combinada da camada inferior (`CLOUD_PLANE..CLOUD_LOWER_TOP_Y`) e da
  superior (`CLOUD_UPPER_BASE_Y..CLOUD_UPPER_TOP_Y`), quando
  `YDREAM_CLOUD_UPPER` está definido, pegando o `max`.

**Geometria das camadas (config):**
- Overworld: `CLOUD_PLANE_CENTER = CLOUD_HEIGHT_OVERWORLD` (padrão 400).
  Estilo não-arredondado (padrão): `CLOUD_PLANE = centro-56`,
  `CLOUD_PLANE_SUP = centro+215`, `CLOUD_SUP_SCALE = CLOUD_INF_SCALE = 1.0`,
  então `CLOUD_LOWER_TOP_Y = centro+215` (faixa real 344..615 se centro=400).
- Estilo arredondado (`CLOUD_ROUNDED`): ruído maior (0.00050), escalas
  0.55/0.50 comprimem a faixa.
- Camada superior (só `CLOUD_UPPER_LAYER == 1`, qualidade ≥ Alta, Overworld,
  sem Northstar/Atmosferics): base = topo da inferior + `gap·espessura`,
  espessura = `CLOUD_UPPER_THICKNESS · espessura base`, esparsidade e densidade
  próprias, ruído deslocado (`+4171,2833`) em `cloud_coverage_at`.

---

## 5. Marcha e iluminação (`volumetric_clouds.glsl`)

### 5.1 Entrada/saída de camada — `cloud_layer_entry`
Calcula `t0,t1` = interseções do raio com os planos `baseY/topY`
(`(y - origem.y)/dir.y`), `tEnter = max(min, 0)`, `tExit = min(max,
maxDist, CLOUD_MARCH_MAX=14000)`. Limita o raio mesmo quando `maxDist = 1e9`
(reflexos) para não marchar dezenas de milhares de blocos.
Casos de borda tratados em `get_cloud`:
- `|dir.y| <= 0.0001` e câmera dentro de uma camada: marcha de 0 até
  `CLOUD_MARCH_MAX`;
- raio rasante que fica muito tempo na camada superior: `upperClipped`
  limita o trecho a `CLOUD_UPPER_THICKNESS_Y · CLOUD_UPPER_SPAN (16)` e o
  final é dissolvido com `endFade` (fração 0.70..1.0) para o corte não virar
  uma faixa visível;
- resultados de `len <= 0.001` marcam a camada como inválida.

### 5.2 Câmera dentro da nuvem — `interiorMask`
Calcula `cloud_density_at(base_pos, ...)` no ponto da câmera e
`interiorMask = smoothstep(0.08, 0.45, camDensity)`. Se o raio não pega
nenhuma camada mas a câmera está dentro da nuvem, pinta o céu de
`cloudColor · CLOUD_BRIGHTNESS` com máscara; se pega, mistura `cloudCoverage`
com 1 pela `interiorMask`. Isso é o "whiteout" suave ao entrar na nuvem.

### 5.3 Ordem das camadas
Se as duas são válidas, ordena por `tEnter` (processa primeiro a mais próxima),
fazendo até 2 passes (`passCount = 2`), reiniciando `transmittance` só no
fim... na verdade `transmittance` é compartilhado entre os passes: o segundo
pass acumula sobre o que sobrou do primeiro. Se a transmitância cair abaixo
de 0.02, encerra.

### 5.4 Amostragem por camada
- `segSamples = samples` (`CLOUD_STEPS_AVG` = 4/6/16/22/80/10 por perfil de
  qualidade, escalado por `PERF_STEPS` com `PERF_CLOUDS`); a camada superior
  aumenta o número conforme `span / (altura·0.25)` (cap 64), mínimo 4, máximo 96.
- Jitter: `jitter = fract(dither + 0.5)`; cada amostra `f = (i + jitter)/N`.
  O comentário: é o que o TAA médio resolve (ruído vira gradiente).
- Distribuição de passos: `fDist = mix(f, pow(f, CLOUD_STEP_POW=1.6), w)`,
  onde `w = clamp(1 - |dir.y|·1.5, 0, 1)`. Para raios rasos, os passos ficam
  **empacotados perto da câmera** (potência 1.6); para raios íngremes,
  uniformes. `stepLen` é a derivada correspondente (limitada ao span).
- `densScale = CLOUD_DECK_DENSITY (3.0)` (a superior multiplica também por
  `CLOUD_UPPER_DENSITY`); escala comum para os dois decks serem igualmente
  sólidos de perto.
- Densidade: `dens = cloud_layer_density(p, baseY, topY, umbral, true)`.
  `dens <= 0.001` pula a amostra.

### 5.5 Marcha de luz (auto-sombra) por amostra
Só se `lightDir.y > 0.02` (sol acima do horizonte):
- 4 passos (`LIGHT_STEPS=4`) do ponto `p` em direção a `lightDir` até o topo
  da camada (cap 300 blocos); se cair abaixo da base, para;
- soma densidade (sem erosão, mais barata/macia) × `densScale` × comprimento
  do passo → `sunDepth`;
- se a camada inferior estiver em uso e existir camada superior acima, lança
  também 2 amostras pela camada superior no caminho do sol (até 400 blocos)
  e soma à `sunDepth` — **a camada superior sombreia a inferior**;
- `sunTrans = exp(-sunDepth · CLOUD_SUN_EXTINCTION(0.026) · CLOUD_SHADOW_STRENGTH)`.
- `multi = mix(sunTrans, pow(sunTrans, 0.35), 0.50)`: aproximação de
  **múltiplo espalhamento** (a luz que atravessa a nuvem e ricocheteia, o que
  clareia a sombra em vez de deixá-la preta).

### 5.6 Cor da amostra
- `sunUp = smoothstep(0, 0.10, lightDir.y)` desliga a luz direta no
  crepúsculo;
- `relY = (p.y - layerBase)/layerHeight` (0 base, 1 topo);
- `skyFill = mix(0.45, 1.0, smoothstep(0, 0.85, relY))` — preenchimento de
  céu mais claro em cima;
- `heightSun = mix(0.55, 1.0, smoothstep(0, 0.90, relY))` — sol mais forte
  no topo;
- `phase = cloud_phase(cosTheta)`: Henyey-Greenstein `g = CLOUD_PHASE_G 0.65`,
  `mix(0.25, hg, CLOUD_PHASE_STRENGTH 0.75) · 0.25`. O `0.25` isotrópico
  evita o lado contra-luz ficar preto; o lobo frontal cria a **borda
  prateada** perto do sol;
- `scatter = clamp(multi · (0.65 + 3·phase), 0, 1.9) · sunUp`;
- `sampleColor = darkCloudColor · (0.55 + 0.55·skyFill) + cloudColor · (scatter · heightSun · 0.95)`;
- soma `cloudColor · (pow(max(cosTheta,0),12) · 0.35 · multi · sunUp)` — glow
  extra quando a amostra está quase no disco solar.

### 5.7 Integração Beer-Lambert
Por amostra:
- `stepDens = dens · stepLen · CLOUD_EXTINCTION(0.022) · mix(1, RAIN_CLOUD_DENSITY(6), rain^0.8 · 0.6)`
  — extinção óptica proporcional ao caminho; a chuva engrossa a nuvem;
- `stepTrans = exp(-stepDens)`, `alpha = (1-stepTrans)·endFade`;
- guarda `accumLight += transmittance · alpha · sampleColor`,
  `cloudCoverageRaw += transmittance·alpha`,
  `weightedDist += transmittance·alpha·t` (distância média do hit ponderada
  pela transmissão — usada pelo TAA);
- `transmittance *= stepTrans`; se `< 0.02`, para.

### 5.8 Resultado final
- `cloudOpacity = 1 - transmittance`; se ≈ 0, cai no caso da câmera dentro da
  nuvem (`interiorMask`) ou devolve a cena.
- `cloudResult = accumLight / cloudOpacity` (radiação média, não
  pré-multiplicada).
- `cloudDistance = weightedDist / cloudCoverageRaw`.
- `nightCloudSheer`: nuvem fina fica mais apagada à noite contra o céu lunar.
- `marchFade`: dissolve o fim da marcha entre `0.6·MARCH_MAX` e `MARCH_MAX`
  (para o limite de 14 km não criar faixa); em reflexos (`maxDist > 1e8`)
  ignora o `nightCloudSheer`.
- `aerial = 1 - exp(-cloudDistance / CLOUD_AERIAL_DISTANCE(7000))`: **perspectiva
  aérea** — nuvem distante mistura com a cor do céu que já está em
  `blockColor` (até 0.85), dissolvendo a borda no horizonte. Em reflexos
  (`maxDist > 1e8`) desliga a perspectiva aérea.
- `cloudResult *= CLOUD_BRIGHTNESS · atmosphereFade`; `atmosphereFade` vem do
  composite (camada de atmosfera acima de `ATMOSPHERE_START..END`, que escurece
  a nuvem em alta altitude).
- `cloudCoverage = mix(cloudCoverage, 1, interiorMask)`;
- `blockColor = mix(blockColor, cloudResult, cloudCoverage)`.
- Em `VOL_LIGHT == 0` (godrays desligados) há um leve clarear de
  `blockColor` só em reflexos.

### 5.9 Onde é chamado
- **Céu (composite_fragment)**: por pixel, `cloudEyeDirection` é a direção
  reconstruída do far plane; `sceneDist` limita a marcha à distância da
  superfície visível (terreno/DH na frente corta a nuvem); `cloudDither` vem
  do dither temporal; `cloudLightDir` interpola sol→lua pelo zênite no
  crepúsculo (sem salto); `cloudColor`/`darkCloudColor` vêm do vertex
  (`src/cloud_palette.glsl` via `volumetric_clouds_vertex.glsl`);
  `northstarCloudUmbral` adapta Marte.
- **Reflexo na água** (`water_blocks_fragment.glsl`,
  `solid_dh_water_fragment.glsl`) e **janela de Snell**
  (`water_compose.glsl`): chamam o mesmo `get_cloud` com a direção refletida,
  `maxDist = 1e9` e `samples · 0.8/0.5` — a nuvem vista na água é a mesma
  do céu.
- **Deferred** (`deferred_fragment.glsl`): inclui a marcha para dimensões onde
  o composite não compõe nuvens (compatibilidade).

### 5.10 Paleta (`src/cloud_palette.glsl` e `lib/cloud_palette.glsl`)
Calculada no vertex (uma vez por vértice, barata) e interpolada:
- `cloudSunLight` = cor da luz do sol/lua via `dayBlend`;
- `cloudZenithRgb`/`cloudHorizonRgb` = cores do céu do momento via `skyBlend`;
- `cloudTwilight` = proximidade do horizonte solar (±0.45);
- `cloudLitBase` (lado iluminado) puxa para a cor do pôr do sol no crepúsculo,
  neutraliza saturação fora dele e adiciona luminância do céu;
- `cloudShadeBase` (sombra) é mais próxima do céu/zenital, com um pouco da
  luz solar;
- **chuva**: `cloudRain` mistura para cinzas dessaturados (`cloudRainLit` /
  `cloudRainShade`);
- **noite**: mistura para azul escuro (`vec3(0.50,0.60,0.84)*0.30` e
  `vec3(0.024,0.036,0.090)`);
- `YDREAM_COLOR_STYLE == 3` escurece `darkCloudColor` em 10%.
- `src/` e `lib/` têm a mesma estrutura com pequenas diferenças de
  constantes (a versão `src/` é a usada nos vertex shaders; `lib/` nos
  fragment shaders que a incluem).

**Objetivo provável:** a cor da nuvem "pertencer" ao céu e à hora do dia sem
custar por pixel, e a nuvem escura/de chuva continuar legível em vez de
virar silhueta preta.

---

## 6. Sombras no chão (`cloud_shadow.glsl`)

Chamada por vertex de blocos e pelo terreno LOD
(`src/cloud_shadow_vertex.glsl`, `solid_dh_blocks_fragment.glsl`):
- só com sol acima de `lightDir.y >= 0.02`;
- projeta o ponto do chão até o plano `CLOUD_SHADOW_PLANE_CENTER`
  (`CLOUD_HEIGHT_OVERWORLD`) ao longo de `lightDir`, com `t = (plano - y)/lightDir.y`;
- `umbral = cloud_daily_umbral()/CLOUD_DENSITY` — **o mesmo limiar do céu**;
- `coverage = cloud_coverage_at(pos, umbral, false)` — mesma blend de 3
  geradores e mesmo campo, porém em **LOD 2.0 e com `softCoverage`** (edge
  0.12), então a sombra é suave e suas aberturas batem com as aberturas do
  céu;
- se a camada superior existe, projeta também nela
  (`cloud_coverage_at(..., true) · CLOUD_UPPER_DENSITY · 0.75`) e usa o `max`;
- `amount = coverage · (CLOUD_GROUND_SHADOWS/100) · 1.6 · smoothstep(0.02,0.22,lightDir.y)`,
  limitado a 0.9.
No vertex: `directLightStrength *= 1 - shadow` e
`omniLight *= 1 - shadow·0.35` (tochas continuam acesas).

**Objetivo provável:** a sombra no chão ser um "recorte" coerente da mesma
nuvem que aparece no céu (mesma fonte de ruído, mesmo limiar, mesmo blend de
geradores), com custo baixo (2 fetches por vértice, sem marcha).

---

## 7. Nuvem vanilla em blocos (caminho separado)

Quando `CLOUD_TYPE` seleciona o modo vanilla (ou em dimensões sem nuvens
volumétricas), o pack usa os `gbuffers_clouds` nativos:
- `src/cloudfinalcolor.glsl` escurece/aplica fade de distância
  (`VANILLA_CLOUD_FADE`) e mistura com `gaux4`;
- `common/clouds_blocks_fragment.glsl` aplica opacidade
  (`VANILLA_CLOUD_OPACITY`), sombreado (`VANILLA_CLOUD_SHADING`) e
  arredondamento por SDF (`VANILLA_CLOUD_ROUNDNESS`, `CELL_SIZE`,
  `CELL_HEIGHT`, `SOFTNESS`) — outra opção de estilo, independente do sistema
  volumétrico.

`CLOUD_TYPE == 4` ("Desligado") define `V_CLOUDS 0`; `ATMOSPHERICS_CLOUDS == 1`
também desliga as nuvens da shader (o mod tem o próprio deck em Y=192).

---

## 8. Integração temporal (TAA)

- `composite_fragment` grava em `colortex6`: `r = cloudCoverage`,
  `g,b = cloudDistance / CLOUD_REPROJECT_RANGE (16000)` em dois canais de 8
  bits (hi/lo).
- `composite2_fragment` lê `colortex6`; pixels com `cloudMask > 0.01` usam
  `cloudDist` como distância de movimento (reprojeção 3D real, não o plano
  fixo) e marcam como céu.
- `fast_taa` alarga o clip de variância e reduz o peso quando é nuvem, para o
  ruído do jitter virar gradiente em vez de pontilhado.

**Objetivo provável:** a marcha é barata com poucos passos + jitter; o TAA
faz a convergência visual sem "fantasmas" quando a câmera translada, porque a
nuvem tem profundidade própria.

---

## 9. Parâmetros e constantes principais

| Constante / slider | Valor atual | Efeito |
|---|---|---|
| `CLOUD_TYPE` | 2 (Volumétricas suaves) | 4 = off, 1 = vanilla, 2/3 = volumétricas |
| `YDREAM_QUALITY` | 3 (Alta) | `CLOUD_STEPS_AVG` 16; 4→22, 5→80, 2→10, 1→6, 0→4 |
| `PERF_CLOUDS` | — | multiplica os passos (`PERF_STEPS`) |
| `CLOUD_UPPER_LAYER` | 1 | ativa 2ª camada (precisa Alta+) |
| `CLOUD_UPPER_GAP/THICKNESS/SPARSITY/DENSITY` | 0.22 / 0.55 / 1.0 / 1.0 | geometria e opacidade da 2ª camada |
| `CLOUD_HEIGHT_OVERWORLD` | 400 | centro da faixa (blocos) |
| `CLOUD_LIGHTING` | 0 (padrão do estilo → `CLOUD_LIGHT_ENHANCED` em Realista/Fancy) | define `CLOUD_LIGHT_ENHANCED` |
| `CLOUD_DENSITY` | 1.0 | divide o limiar (fecha/abre) |
| `CLOUD_BRIGHTNESS` | 1.0 | multiplica a cor final |
| `CLOUD_SHADOW_STRENGTH` | 1.0 | extinção na marcha de luz |
| `CLOUD_SPARSITY` | 1.15 | sobe o limiar (mais buracos) |
| `CLOUD_DAILY_VARIATION` | 1 | liga os 10 padrões diários |
| `CLOUD_PATTERN_SCALE` | 1.0 | tamanho dos bancos (via `CLOUD_NOISE_SCALE = BASE·PATTERN_SCALE`) |
| `CLOUD_DETAIL_STRENGTH` | 1.0 | peso do detalhe (`CLOUD_DETAIL_WEIGHT`) e da erosão |
| `CLOUD_SPEED` | 0 | deriva (`CLOUD_HI_FACTOR`/`LOW_FACTOR`) |
| `CLOUD_WIND_VARIATION` | 0.35 | amplitude do warp por banco |
| `CLOUD_GROUND_SHADOWS` | 100 | intensidade da sombra no chão |
| `RAIN_CLOUD_DENSITY` | 6.0 | extinção extra na chuva |
| `CLOUD_EXTINCTION` / `SUN_EXTINCTION` | 0.022 / 0.026 | opacidade óptica por bloco |
| `CLOUD_DECK_DENSITY` | 3.0 | escala opaca comum aos decks |
| `CLOUD_MARCH_MAX` / `AERIAL_DISTANCE` | 14000 / 7000 | alcance e perspectiva aérea |
| `CLOUD_STEP_POW` | 1.6 | empacotamento de passos em raios rasos |
| `CLOUD_PHASE_G` / `STRENGTH` | 0.65 / 0.75 | lobo HG (borda prateada) |
| `CLOUD_EROSION_SCALE` / `AMOUNT` | `NOISE_SCALE·3` / `0.32·DETAIL` | billows 3D |
| `CLOUD_NOISE_BASE` | 0.000278 (0.00050 arredondado) | escala do campo |
| `CLOUD_NOISE_SCALE` | `BASE · PATTERN_SCALE` | frequência horizontal |
| `CLOUD_BASE_UMBRAL` | `0.22·SPARSITY` | base histórica do limiar (hoje o caminho diário usa a curva por cobertura) |

---

## 10. Observações de manutenção (coisas que o código atual tem)

- **Sliders sem efeito no caminho volumétrico atual**: `CLOUD_TOWERS`
  (torres/anvil foi removido do código, mas o slider e os textos continuam em
  `config.glsl`, `shaders.properties` e `lang/`), `CLOUD_INTERIOR_DENSITY`
  (não é lido em `volumetric_clouds.glsl`), `CLOUD_UPPER_BRIGHTNESS` (não é
  usado), `CLOUD_VOL_STYLE` (sempre 0 nos estilos; os ramos `== 1` de escala
  arredondada ficam inativos). Vale limpar ou religar em outro trabalho.
- **`CLOUD_BASE_UMBRAL`** é definido mas não aparece no caminho diário
  (`cloud_daily_umbral` usa a curva por cobertura); serve só ao fallback
  estático.
- **LOD fixo 2.0** em `cloud_field_parts(..., 2.0)` para densidade e sombra:
  o campo é propositalmente filtrado (mais barato e sem ruído de alta
  frequência); a erosão 3D é que dá o detalhe (em mip 1).
- **Comentários defasados**: `cloud_noise.glsl` (linhas 1–7) e
  `volumetric_clouds.glsl` (linhas 3–6) ainda falam em "flat base" / mapa de
  altura; o código real usa `off` dependente da cobertura (sem base plana).
  O `PLANEJAMENTO_NUVENS.md` descreve uma iteração anterior.
- **Dependência de binding**: `cloud_noise.glsl` espera `gaux2` (colortex5)
  ligado à textura de ruído em todos os programas que o incluem
  (`shaders.properties`); os programas DH usam `customTexture.ydCloudNoise`.
  Se um programa novo incluir o módulo sem esse binding, as nuvens desse
  estágio somem/quebram.
- **Custo**: por amostra principal, ~6 fetches (2 warp + 2 campo + 2 erosão)
  mais 4 passos de luz (sem erosão, mas cada um refaz campo + warp = 4
  fetches por passo) — por isso o teste de `dens <= 0.001` pula antes da
  marcha de luz e o `useErosion=false` barateia a sombra; céu vazio ainda
  paga a marcha inteira até o fim (early-out foi tentado e revertido por
  abrir buraco circular perto da câmera).

---

## 11. Resumo em uma frase

O shader define um limiar (`umbral`) a partir da cobertura diária/chuva; com
uma textura de ruído 2D + warp e três geradores morfológicos
(franja/corpo/núcleo) constrói, por coluna, cobertura e espessura; dentro de
cada camada (inferior + superior opcional) calcula densidade 3D com base
deslocada e erosão, integra essa densidade ao longo do raio do olhar com
Beer-Lambert e jitter temporal, ilumina cada amostra com uma curta marcha até
o sol (auto-sombra + múltiplo espalhamento + fase HG), mistura tudo sobre a
cena com perspectiva aérea e usa o mesmo campo para sombras no chão, reflexo
na água e reprojeção do TAA.


---

## 8. QA de campo e sliders mortos

- `qa/cloud_field_telemetry.py` reproduz `cloud_coverage.glsl` + `cloud_noise.glsl`
  sobre `textures/clouds_natural_512_R_8bit.png` (mips incluídos) e mede raw,
  umbral final, cov e thickness nos 10 dias × 4 períodos × chuva 0/1.
  Resultado com padrões (DENSITY=1.0, SPARSITY=1.15): os cenários presos em
  `cov` baixo são os dias de cobertura 0–10% (umbral 0.65–0.72), onde quase
  tudo é céu vazio (3–8% de colunas válidas). Antes, `cov³` deixava ~51% das
  colunas válidas abaixo de thickness 0.05 (fiapos); agora fica ~0.7–2.1%,
  com piso de ~0.10–0.15 da camada nos bancos existentes. Em chuva o céu
  fecha (umbral 0.42, cov p50 ~0.65, thickness 0.72).
- `qa/cloud_generators_check.py` verifica partição de unidade dos pesos,
  paridade de lang, mesmos 6 taps de textura, ausência do antigo
  `umbral / CLOUD_DENSITY` e uso do helper comum de densidade.
- **Sliders mortos / legado** (documentados no `config.glsl` e removidos da
  tela/sliders de `shaders.properties`, defines mantidos para compatibilidade):
  `CLOUD_TOWERS`, `CLOUD_INTERIOR_DENSITY`, `CLOUD_UPPER_BRIGHTNESS` e o
  `CLOUD_VOL_STYLE` (sempre 0 nos estilos atuais; ramo `==1` e geometria
  compacta são legado). Não usar como hipótese em testes.
- Coerência: `cloud_umbral_with_density()` alimenta `get_cloud` (céu, água,
  Snell, DH) e `cloud_shadow_amount`; `cloud_layer_density()` continua sendo a
  única fonte de densidade; `colortex6` grava `cloudCoverage` + distância
  normalizada por `CLOUD_REPROJECT_RANGE` para a reprojeção do TAA.
