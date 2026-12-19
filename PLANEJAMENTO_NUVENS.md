# Planejamento — Nuvens volumétricas: forma vertical, horizonte e desempenho

Diagnóstico estático do código atual (sem alteração de shader nesta fase).
**Sem testes in-game em nenhuma fase** — toda verificação é estática: grep dos pontos
que calculam superfícies, `glslangValidator` nos estágios afetados, `git diff --check`
e checagem por construção (invariantes algébricas do desenho novo). Nada de screenshot,
FPS ou voo de câmera como critério.
Arquivos centrais: `shaders/lib/volumetric_clouds.glsl` (marcha + cor),
`shaders/lib/cloud_noise.glsl` (campos), `shaders/lib/config.glsl` (faixas/escalas),
`shaders/lib/cloud_palette.glsl` (cor base), `shaders/common/composite_fragment.glsl` (chamada principal).

## 1. O que está acontecendo hoje

### 1.1 Toda nuvem ocupa a faixa inteira (o problema principal)

Existe **um único escalar por coluna** (`shapedValue`, 0..1) e ele expande a nuvem
**simetricamente a partir do centro** nos dois sentidos:

```glsl
surface_inf = CLOUD_PLANE_CENTER - shapedValue * dif_inf * CLOUD_INF_SCALE;
surface_sup = CLOUD_PLANE_CENTER + shapedValue * dif_sup * CLOUD_SUP_SCALE;
```

Isso vale para a marcha principal, para a superfície da câmera, para a marcha de luz
e para o auto-sombreamento (`volumetric_clouds.glsl`:47-48, 208-209, 319, 357-358).
Consequências:

- **Não existe** nuvem "suspensa" (ex.: base em 10, topo em 15), nem nuvem fina grudada
  no fundo (0-5) ou no topo (15-20): a base só desce quando o topo sobe, na mesma proporção.
- A espessura é sempre proporcional à altura do topo — coluna alta é sempre coluna grossa
  da base até o topo. Forma estranha garantida.
- O teste dentro/fora é binário (laje sólida, sem perfil vertical): dentro = opacidade cheia
  por passo; fora = zero, exceto uma faixa de blur fina junto às superfícies.

A camada superior (`YDREAM_CLOUD_UPPER`) repete o mesmo padrão em volta de
`CLOUD_UPPER_MID_Y` (linhas 76-83, 247-250): base/topo simétricos ao redor do centro.

Faixa nominal no Overworld: `CLOUD_PLANE_CENTER - 56 .. +215`
(`config.glsl`:1778-1784), com `CLOUD_SUP_SCALE`/`CLOUD_INF_SCALE` de 0.55/0.50 no estilo
arredondado ou 1.0/1.0 no clássico (`config.glsl`:1171-1179). Torres têm anvil próprio
(linhas 211-225) que também parte do mesmo escalar.

### 1.2 Cor diferente no horizonte, no nível das nuvens

Termos dependentes da direção de vista que **mudam quando você olha para o horizonte**
(eyeDirection.y ≈ 0), candidatos — em ordem de suspeita:

1. **Fade de horizonte** (linha 32): `horizonFade` usa a faixa nominal `CLOUD_PLANE`,
   não a superfície real da coluna. Perto da base real da nuvem, o gate acende/apaga
   fora de hora — e ele zera a cobertura perto do plano quando `belowLayer` está ativo.
2. **Horizon bleed** (linha 469): mistura a cor do céu (`blockColor`) na cor da nuvem nas
   ângulos rasos, também gated pela faixa nominal e desligado por `interiorMask` —
   transição brusca de matiz ao cruzar a borda do interior.
3. **Termo de vista na cor de baixo** (linha 423): `cloudColor * (0.08 + 0.10 * (1-eyeDirection.y))`
   — olhar para baixo/horizonte/cima muda a cor da base mesmo com a mesma nuvem.
4. **Rim/silver lining** (linhas 426-448): dependem de `sunSide` e de `cloud_value`, que
   muda com o ângulo (raio raso acumula caminho ótico diferente) — perto do sol no horizonte
   o brilho estoura de forma dependente do pitch.
5. **Opacidade normalizada pelo ângulo** (linha 162): `opacity_y_factor` mistura
   `view_y_inv` (cap 6) — raio raso exige até 6x mais densidade acumulada para saturar,
   então a mesma nuvem fica mais transparente/escura no horizonte que olhando para cima.
   Isso é consequência direta de 1-4 na leitura visual.
6. `distanceFade` (linhas 141-151) e `atmosphereFade` (linha 477): reduzem cobertura/cor
   com a distância da câmera até a camada — no horizonte a "distância até a nuvem" é a
   distância de entrada no plano, que explode em ângulos rasos.
7. `undersideColor`, `topViewBoost`, `volumeGradient` (linhas 394-424): só atuam olhando
   para baixo — não explicam o sintoma (olhar para o horizonte), mas participam do balanço
   geral e devem ser revalidados na Fase 3.

### 1.3 Desempenho: onde o custo está

- `get_cloud` roda em tela cheia no composite (`composite_fragment.glsl`:346), com
  `CLOUD_STEPS_AVG` de 4 a 80 conforme o perfil (`config.glsl`:1527-1643).
- **Por passo primário**: `cloud_warp` = 2 fetches + campo de altura (LOD 3) = 2 fetches
  (+1 fetch extra se torres estiverem ligadas) ≈ 4-5 fetches de textura.
- **Marcha de luz** (`CLOUD_LIGHT_ENHANCED`): 4 passos, cada um com warp (2) + altura (2)
  = 16 fetches extras por pixel, quando `cloud_value > 0.02`.
- Céu vazio paga a marcha inteira até o fim (não há early-out por coluna vazia além do
  corte por `maxDist`/terreno); raio raso (horizonte) tem segmento longo com passos enormes
  (`maxRayDist` = faixa × 4) — barato por passo, mas a qualidade justamente ali é a pior.
- Sem sombra própria (`CLOUD_SELF_SHADOW`): +1 fetch de campo por pixel com nuvem.

## 2. Fases

### Fase 0 — Linha de base estática (antes de qualquer mudança)

- Inventário por grep de **todos** os pontos que calculam superfícies de nuvem
  (câmera, marcha, auto-sombra, marcha de luz, camada superior, torres, sombras no chão)
  e de todos os chamadores de `get_cloud` (composite, água, DH água, reflexo).
  Essa lista é o contrato da Fase 1 — nenhum ponto fora dela é esquecido.
- Anotar a config exata dos perfis (`CLOUD_VOL_STYLE`, `CLOUD_ROUNDED`, qualidade,
  `CLOUD_STEPS_AVG` por perfil) — a escala 0.55/0.50 muda a faixa real e os passos mudam o custo.
- Baseline de compilação: `glslangValidator` nos estágios tocados, hoje, para separar
  erro pré-existente de erro novo depois (`ANALISE_REVISAO_YDREAM.md` §5 já lista os pré-existentes).
- Contagem de fetches de textura por caminho (primário, luz, sombra) a partir do código —
  é a "medição" de desempenho possível sem rodar o jogo.

### Fase 1 — Separar base e topo (corrige o problema principal)

Ideia mínima: **dois escalares independentes por coluna** em vez de um só.

- `cloud_height_field_with_warp` hoje mistura 2 oitavas no mesmo retorno
  (`cloud_field_lod`: base + detalhe). Expor os dois componentes crus:
  topo usa a oitava base (campo filtrado atual), base usa a oitava de detalhe
  (ou uma segunda amostragem deslocada do mesmo ruído) — sem fetch extra.
- `surface_sup = CENTER + topShape * dif_sup * SUP_SCALE` (como hoje)
  base pendurada no topo: `espessura = mix(4, maxTopo + dif_inf*INF_SCALE, baseShape)`
  e `surface_inf = surface_sup - espessura` (helper `cloudSurfaces`).
  **Correção pós-teste:** ancorar base e topo no centro (`CENTER - baseShape*...`)
  partia toda coluna numa altitude fixa e deixava colunas penduradas só de um lado;
  pendurar a base no topo mantém a coluna contígua (mín. 4 blocos) e varia a espessura
  de forma independente, sempre dentro da faixa nominal.
- Aplicar **nos 5 lugares** que calculam superfícies: câmera (47-48), marcha (208-209),
  auto-sombra (319), marcha de luz (357-358) e camada superior (247-250, espelhar o mesmo
  desenho: base/topo independentes em volta de `CLOUD_UPPER_MID_Y`).
- Torres/anvil: manter a bigorna como está, mas o corpo da torre passa a usar base/topo novos.
- Sombras no chão (`cloud_shadow.glsl`): hoje usam só o limiar do campo — avaliar se a
  sombra deve seguir a cobertura (topo) ou a coluna inteira; alinhar com o que a Fase 1 desenhar.
- Critério de aceite (estático): grep confirma base/topo independentes nos 5 pontos
  da Fase 0, nenhum uso residual do escalar único; invariante `topo - base >= mínimo`
  visível no código em todos os pontos; compilação limpa nos estágios tocados.

### Fase 2 — Perfil vertical suave (forma, não só altura)

- Densidade dentro da coluna deixa de ser binária: peso vertical suave
  (ex.: `smoothstep` curto junto à base e ao topo, ou perfil `sin` normalizado),
  multiplicando `baseOpacity`.
- Opcional (só se a Fase 1 não bastar): erosão de alta frequência **dentro** do volume
  apenas perto da câmera (distância curta gastando detalhe onde ele é visível) — o topo
  continua usando o campo filtrado (lição dos espinhos, ver `ANALISE_REVISAO_YDREAM.md` §1).
  **Feito (sem a erosão opcional):** perfil `sin(πt)` normalizado na coluna,
  peso `0.35 + 0.65*profile` multiplicando a opacidade dentro nos dois ramos
  (inferior/superior). O blur externo junto às superfícies ficou intacto.
  Erosão de alta frequência pulada de propósito — sem teste in-game não há como
  calibrar a distância de corte, e o topo já usa campo filtrado (§1 da análise).

### Fase 3 — Cor no horizonte / dentro da camada

Sem defines de debug nem screenshot: o culpado é identificado por leitura do código —
todo termo cuja fórmula contém `eyeDirection.y` ou `view_y_inv` é um suspeito, e a
correção é remover a dependência de pitch, não ajustar constante no escuro:

- **Termo de vista da cor de baixo** (linha 423): `cloudColor * (0.08 + 0.10 * (1-eyeDirection.y))`
  na `undersideColor` — cor não pode depender do pitch. Remover o termo ou trocá-lo por
  constante derivada da luz (já existe via `darkCloudColor`/`cloudColor`).
- **Normalização de opacidade por ângulo** (linha 162): `opacity_y_factor` mistura
  `view_y_inv` (cap 6) — a saturação perto de ângulos rasos é a própria definição do bug
  ("cor diferente olhando para o horizonte"). Trocar por normalização pelo comprimento
  real do segmento atravessado, que é o que a densidade física usa.
- **Gates de horizonte** (linhas 24-32, 469): passarem a usar a superfície real da coluna
  (base/topo da Fase 1), não a faixa nominal `CLOUD_PLANE..CLOUD_PLANE_SUP`. O gate atual
  acende/apaga fora de hora justamente onde o sintoma aparece.
- **Rim/silver lining** (linhas 426-448): dependem de `sunSide` e de `cloud_value`
  (que muda com o ângulo via opacidade) — depois da correção da normalização, o resto
  é consequência; não mexer antes dela.
- Critério de aceite (estático): `eyeDirection.y` só nos usos intencionais abaixo;
  nenhum gate de horizonte referencia a faixa nominal.
  **Feito:** `view_y_inv` removido (alvo de opacidade fixo, sem fator de pitch; a marcha
  acumula o comprimento real do raio, então o raio raso satura sozinho);
  termo de pitch da cor de baixo removido (constante 0.13); o ramo entre-camadas da
  superior mantém o `step(0, eyeDirection.y)`.
  **Gate de horizonte revertido para o plano nominal:** usar a superfície local da câmera
  fazia o fade acender ao chegar no nível das nuvens e desenhar uma linha de horizonte
  no meio da tela separando as cores da nuvem. `belowLayer`/`horizonFade`/`horizonBleed`
  voltam a usar `CLOUD_PLANE`/`CLOUD_UPPER_BASE_Y` (como antes da Fase 3).
  Restam intencionais: `horizonFade`/`horizonBleed` (fade de horizonte em si),
  `topViewBoost`/`volumeGradient`/`topBoost` (só olhando para baixo) e o ramo
  entre-camadas da camada superior.

### Fase 4 — Desempenho (na marcha)

Em ordem de retorno esperado / risco:

1. **Early-out de coluna vazia**: antes da marcha, testar o campo no ponto de entrada
   do plano (1 warp + 2 fetches); se a coluna inteira do segmento está abaixo do limiar
   em amostras grossas, pular. Céu limpo é o caso mais comum.
2. **Menos fetches por passo**: altura por passo usa só a oitava base (1 fetch);
   `cloud_warp` recalculado a cada N passos (o warp varia devagar) ou só nos passos
   próximos; marcha de luz reaproveita o primeiro contato em vez de remarchar quando
   `CLOUD_LIGHT_ENHANCED` estiver desligado.
3. **Passos adaptativos**: número de passos cresce com o comprimento real do segmento
   atravessado (raio raso = segmento longo), em vez de fixo por perfil — melhora o
   horizonte e corta custo olhando para cima.
4. **LOD por distância**: passos distantes amostram mip maior (já existe o caminho
   `cloud_field_lod`); combinar com o passo adaptativo.
5. Só se a contagem de fetches da Fase 0 justificar: nuvem em meia-resolução no
   composite (backup grande, mexer em buffers do Iris — último recurso).
- Critério de aceite (estático): contagem de fetches por caminho menor que a baseline
  da Fase 0, sem nenhum novo fetch no caminho quente; chamadas de água/reflexo
  (`water_compose`, `water_blocks`, `solid_dh_water`) conferidas por grep — elas passam
  `maxDist = 1e9` e o contrato delas não pode mudar.
  **Tudo revertido após teste em jogo:** early-out de coluna vazia abria um buraco
  circular em volta da câmera ao voar no nível das nuvens (a coluna de entrada vazia
  não implica raio vazio); o cache de warp a cada 4 passos deixava descontinuidade no
  campo entre passos (faixas/listras). Ambos removidos: `cloud_warp` volta por passo e a
  marcha sempre roda quando há segmento. 4.3/4.4/4.5 seguem pulados (recalibração por
  medição).

### Fase 5 — QA estática

- Compilação `glslangValidator` em todos os estágios tocados e nos chamadores
  (`world0/1/-1` composite, gbuffers de água/DH): zero erro novo vs. baseline da Fase 0.
- `git diff --check` limpo; grep final conferindo: nenhum uso residual do escalar único
  de altura, nenhum `eyeDirection.y` em cor.
- Leitura dos caminhos de borda sem rodar: cobertura diária nos extremos (0% e 100%),
  chuva forte (camada superior fecha o céu), torres ligadas/desligadas, camada superior
  ligada/desligada, Nether/End e planetas Northstar (`CLOUD_PLANE_CENTER` próprio) —
  cada combinação tem de cair num ramo existente e nomeado do código.
  **Feito:** grep final — sem uso residual do escalar único (`shapedValue * dif_inf`
  zerado), sem early-out/cache de warp (removidos após teste), `eyeDirection.y` só nos
  usos intencionais (fade/bleed de horizonte, geometria do raio e termos de vista de cima).
  Compilação: composite e
  água limpos; `solid_dh_water` só o `#` solto pré-existente; `water_compose` isolado não
  compila sem contexto do chamador (pré-existente, baseline §5). Bordas lidas por construção:
  cobertura 0%/100% cai no `umbral` clampado existente; chuva fecha a superior via
  `mix(...,1.0,smoothstep(rain))` intacto; torres/anvil intactos; `CLOUD_PLANE_CENTER`
  de Nether/End/planetas intocado (Fase 1 ancora no centro, não na faixa).

### Fase 6 — Fechamento

- Se surgir slider novo (ex.: variação de base), entra em `config.glsl`,
  `shaders.properties` e nos 3 idiomas (en/ja/pt) — ou explicitamente sem slider,
  reusando os existentes (`CLOUD_INF_SCALE`/`CLOUD_SUP_SCALE` viram exposições do novo desenho).
- Atualizar `ANALISE_REVISAO_YDREAM.md` com causa/decisão de cada fase.
  **Feito nesta sessão:** causa/decisão das Fases 0-5 registradas neste arquivo
  (a análise antiga §1-3 segue válida; o desenho novo está em `cloud_field_pair_lod`/
  `cloud_height_pair_with_warp` e nos 5 pontos de `volumetric_clouds.glsl`).
  Nenhum slider novo — `CLOUD_INF_SCALE`/`CLOUD_SUP_SCALE` seguem como exposição.

## 3. Riscos conhecidos

- Base/topo independentes mexem em **5+ pontos** do mesmo arquivo e nos chamadores
  reflexo/água que assumem o desenho atual — esquecer um deles recria o bug de
  "câmera dentro" já corrigido (§3 da análise anterior).
- O divisor `(1.0 - umbral)` com piso 0.35: base independente em cobertura baixa pode
  recriar espinhos — manter o piso; sem teste in-game, a cobertura rara é verificada
  por construção (piso + campo filtrado LOD 3, como já está).
- Qualquer mudança no custo da marcha afeta os perfis de qualidade (steps fixos por perfil);
  passo adaptativo exige recalibrar os presets por contagem de fetches, não por medição.
- Sem teste in-game, o risco visual residual (forma/resultante de cor) não é eliminável
  por construção: o que se garante é ausência de regressão estrutural (compilação,
  contratos dos chamadores, invariantes), não o julgamento estético final.

## 2. Redesenho executado — nuvem como campo de densidade + TAA coerente

**Campo (`cloud_noise.glsl`).** A nuvem deixou de ser um mapa de altura com laje
sólida. Cada coluna (`cloud_column`) tem cobertura e espessura derivadas do campo
de ruído; dentro dela, `cloud_density_layer` integra perfil vertical (base plana
em `rel=0`, topo arredondado) com erosão 3D (`cloud_erosion`, ruído 2D com a
altura dobrada nas coordenadas, inclinação ~1 tile/800 blocos para os “billows”
variarem com a altura). A base não sobe com o topo: é o nível de condensação.
`cloud_density_at` combina os dois decks e alimenta também a máscara de câmera
dentro da nuvem (densidade real no ponto da câmera, não só a coluna XZ).

**Cobertura (`cloud_coverage.glsl`).** `cloud_threshold_from_coverage` mapeia
cobertura alvo → umbral medido nos quantis reais do campo misto (mean ~0,50,
std ~0,12): 20%→0,602, 40%→0,527, 60%→0,467, 80%→0,403, 90%→0,356. O umbral
antigo (0,99·x²) saturava o céu inteiro. Em chuva o deck superior fecha.

**Marcha e luz (`volumetric_clouds.glsl`).** Integração Beer–Lambert
(emissão/absorção) com passo dithered por frame; marcha de luz curta (4 taps +
2 taps no deck superior) com extinção exponencial, aproximação de múltiplo
espalhamento, fase Henyey–Greenstein (luz prateada de frente) e mistura entre
`darkCloudColor` (base/sombra) e `cloudColor` (topo iluminado). A marcha agora
é limitada a `CLOUD_MARCH_MAX` (inclui reflexos com `maxDist=1e9`), com fade de
aerial perspective até `CLOUD_AERIAL_DISTANCE` e fade de distância 16k–24k.
`get_cloud` ganhou um `out float cloudDistance` (distância média do hit
ponderada por transmissão).

**TAA/ATAA.** `composite` grava `colortex6.r = cobertura` e
`colortex6.g = distância normalizada por CLOUD_REPROJECT_RANGE`; `composite2`
reprojeta pixels de nuvem pelo ponto 3D real (câmera anterior, inclui
translação) em vez do plano fixo, e só para pixels com nuvem. `fast_taa` recebe
`cloudMask`: alarga o clip de variância (gamma 2,2) e reduz o peso de mistura
(0,06) em nuvem, para o ruído da marcha virar gradiente em vez de pontilhado.

**Checagem estática.** `glslangValidator` (harness `/tmp/opencode/check.py`):
`world1/composite`, `world1/deferred`, `gbuffers_water` (Overworld/End), `gbuffers_terrain`
(vsh/fsh), `final`, `composite2` (com `isnan` substituído, limitação do glslang)
compilam limpos. Erros restantes são pré-existentes no HEAD (`TRANSITION_DH_SUP`
em `dh_water`, `dhMaterialId` em `dh_terrain.vsh`, `isnan` em `composite2` no
glslang). `git diff --check` limpo.

**Não verificado em jogo:** forma final dos billows, densidade/contraste da luz,
horizonte e convergência do TAA em movimento — depende de rodar o shader.

## 3. Revisão de luz, chuva, sombras e camada superior

**Luz (`volumetric_clouds.glsl`).** O termo `bright = view·sun³` deixou de ser o
fator principal (ficou só no modo `VOL_LIGHT == 0`). Cada amostra recebe:
marcha de luz com 4 taps (teto 300 blocos, `CLOUD_SUN_EXTINCTION 0.026`,
`densScale` da camada superior), múltiplo espalhamento, gradiente vertical
(base `skyFill` 0,45 → topo 1,0; sol `heightSun` 0,55 → 1,0) e fase HG com
lobo forte (`scatter = multi·(0,65 + 3·phase)`); `sampleColor = darkCloudColor·
(0,55+0,55·skyFill) + cloudColor·(scatter·heightSun·0,95)` + silver lining.
O sol é a fonte real; `darkCloudColor` é só o preenchimento de céu.

**Chuva (`cloud_coverage.glsl`/`cloud_noise.glsl`).** `cloud_rain_close()`
(`smoothstep(0.05,0.45,rainStrength)`) leva o umbral diário para 0,08 e o do
deck superior também; o mesmo campo alimenta sombras, então o céu fecha e a
sombra de chuva vira cobertura contínua.

**Sombras no chão e no LOD (`cloud_shadow.glsl`, `cloud_shadow_vertex.glsl`,
`solid_dh_blocks_fragment.glsl`).** Força 1,6× (teto 0,9) e sol baixo aceito
até `lightDir.y` 0,02–0,22; sombra reduz direto e 35% do `omniLight` (tocha
não). Nos programas DH o ruído de nuvem passou a usar
`customTexture.ydCloudNoise` (`shaders.properties`), pois o Iris ignora
`texture.dh_*` e `gaux2` não tem binding no estágio DH.

**Camada superior opaca.** `segSamples` igual à inferior, `densScale = 3.0`
(principal e marcha de luz), espessura mínima 0,35 e rampa de espessura 0,16:
a coluna deixa de ser véu e cobre o LOD; a coluna fina continua suave na borda.

**Compilação.** `PERF_STEPS` agora retorna `int` de verdade
(`int(max(1.0, floor(...)))`); antes o macro dava `float` e quebrava a chamada
`get_cloud(..., CLOUD_STEPS_AVG, ...)` no GLSL 120 (era o erro de
`world0/composite.fsh`). `composite`/`deferred`/`gbuffers_*` do Overworld e do
End compilam limpos no harness; DH segue com os erros pré-existentes
(`TRANSITION_DH_*`, `dhMaterialId`, `DH_BLOCK_*` no harness) e `composite2`
com `isnan` do glslang.

**Não verificado em jogo:** brilho/contraste final da nuvem, alinhamento da
sombra com a abertura do céu, opacidade da camada superior no horizonte e o
binding `customTexture.ydCloudNoise` nos programas DH (testar; se o LOD ficar
sem sombra, trocar o sampler do bloco DH por `noisetex` ou outro slot).
