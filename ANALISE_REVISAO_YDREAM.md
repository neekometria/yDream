# Revisão yDream — nuvens, chuva e horizonte Distant Horizons

Revisão estática (sem cliente em jogo). Todo o trabalho está no working tree, sem commit.

## 1. Espinhos no topo das nuvens (Soft/Detailed)

**Causa:** a altura da nuvem, o teste de câmera dentro da nuvem e a marcha de luz
usavam `cloud_field` em resolução cheia e ainda somavam detalhe/erosão de alta
frequência. O relevo resultante tinha inclinação muito alta (picos).

**Correção:** `shaders/lib/cloud_noise.glsl` passou a expor `cloud_field_lod` e
`cloud_height_field_with_warp` (mip lod 3.0). Altura, superfícies de câmera,
marcha de luz, cobertura da camada superior e sombras de nuvem
(`volumetric_clouds.glsl`, `cloud_shadow.glsl`) usam o campo filtrado. Inclinação
medida por fórmula caiu de ~4 para ~1,3 blocos/bloco.

**Regressão posterior (corrigida):** em cobertura baixa (`umbral` alto) o divisor
`1.0 - umbral` amplificava o relevo e ainda gerava picos (inclinação máx ~7
blocos/bloco com cobertura 0.05). O divisor agora tem piso 0.35 em
`volumetric_clouds.glsl`; a inclinação máxima nesse caso caiu para ~2,9 e o topo
em cobertura rara fica mais baixo (antes de saturar em 215).

## 2. Chuva não reforçava a camada superior

**Causa:** `cloud_column_field_with_warp` não alterava a cobertura da camada
superior com a chuva.

**Correção:** `upper = mix(upper, 1.0, smoothstep(0.10, 0.70, rainAmount))`, então
com chuva forte a camada superior cobre o céu inteiro. `RAIN_CLOUD_OFFSET` foi
removido de config, properties e lang (en/ja/pt) sem referências órfãs.

## 3. Horizonte/terreno DH visível de dentro da nuvem

**Causa:** a marcha de nuvem é limitada por `maxDist` (`sceneDist` em
`composite_fragment.glsl`, tirado de `depthtex0` + `dhDepthTex0`). Em pixels de
Distant Horizons a marcha parava na distância do terreno LOD, acumulando menos
densidade que em pixels de céu — o terreno aparecia através do interior da nuvem.
Além disso, `interiorAmount` era multiplicado por `insideLayer`, uma faixa
nominal `CLOUD_PLANE..CLOUD_PLANE_SUP`, que zera a detecção de "câmera dentro"
em torres/altitudes fora da faixa; e os dois ramos de `get_cloud` usavam limiares
diferentes para forçar opacidade.

**Correção (`shaders/lib/volumetric_clouds.glsl`):**

- `interiorAmount` usa `insideCloud` (limitado pelas superfícies reais da coluna,
  incluindo torres), sem o fator `insideLayer`.
- `cameraInCloud = interiorMask` nos dois ramos (`if`/`else`), garantindo nuvem
  opaca enquanto a câmera está no volume. A câmera usa o mesmo campo filtrado da
  altura visível, então o teste "dentro" bate com o topo desenhado.
- Callers de água/reflexo (`water_compose.glsl`, `water_blocks_fragment.glsl`,
  `solid_dh_water_fragment.glsl`) passam `maxDist = 1e9` e mantêm o
  comportamento cheio; os testes `maxDist > 1e8` continuam intactos.

**Regressão posterior (corrigida):** a primeira versão desta correção usava
`interiorMask = smoothstep(0.05, 0.25, interiorAmount)` e
`rayMaxDist = mix(maxDist, 1e9, interiorMask)`. Com a câmera apenas perto do topo
da nuvem, `interiorAmount` fica entre 0 e 1 e o `mix` já jogava a marcha para
~1e9, desligando o corte por `sceneDist`/DH: a nuvem passava a ser desenhada
sobre o terreno DH e o horizonte (marcha longa com poucas amostras) virava
agulhas/noise. Além disso os limiares baixos forçavam um véu de nuvem na tela
toda perto da borda. Removido `rayMaxDist` (volta o limite `maxDist`), removido o
`mix` forçado de `horizonFade` e limiares restaurados para
`smoothstep(0.10, 0.40, interiorAmount)`.

## 4. Chuva (working tree já existente)

- `solid_blocks_fragment.glsl` troca a textura azulada da chuva vanilla por
  `ydRainTex` (PNG `shaders/textures/rain_streaks.png`) e usa
  `RAIN_FADE_START_Y..RAIN_FADE_END_Y` com `terrainWorldY` por fragmento.
- **Risco a testar em jogo:** o binding é `customTexture.ydRainTex` em
  `shaders.properties`. Em versões do Iris testadas neste pack, nomes arbitrários
  de sampler falharam em alguns estágios; se a chuva renderizar branca/quadrada,
  é esse binding. Não dá para trocar por `gaux2` em `gbuffers` porque esse slot
  está ocupado pelo ruído de nuvem/sombra de nuvem no mesmo estágio.

## 5. Observações do review completo

- `texture.dh_*` é ignorado por esta versão do Iris; `dhDepthTex1` no composite
  pode chegar sem binding — o código já usa `dhDepthTex0` com guarda
  `0.000001 < d < 0.999999` em `composite_fragment.glsl`, `composite2_fragment.glsl`
  e `water` distance.
- Falhas de compilação pré-existentes (não introduzidas aqui): macros
  `TRANSITION_DH_INF/SUP` nos `dh_terrain`/`dh_water` (artefato do pré-processador),
  conversão de `const float` para `int` em `composite1`, `isnan` em `composite2`.
- `shaders/lib/config.glsl` termina sem newline (estilo pré-existente, mantido).
- `shaders/common/composite_fragment.glsl` mantém a composição de nuvens no
  composite (depois de água/translúcidos), conforme o contrato do pack.

## 6. Verificação

- `git diff --check`: limpo.
- Compilação estática via `/tmp/opencode/check.py` (pré-processa includes,
  normaliza macros float em `#if`, roda `glslangValidator`):
  `world0/1/-1 composite`, `gbuffers_weather` (vsh/fsh), `gbuffers_terrain`,
  `dh_water` OK; `dh_terrain` mantém só os erros pré-existentes de macro.
- **Não testado em jogo:** visual dos espinhos, opacidade do interior da nuvem
  sobre DH, textura de chuva e camada superior sob chuva.

## 7. Ciclo das nuvens (Fases 0–6) — base/topo independentes, horizonte e custo

Plano completo em `PLANEJAMENTO_NUVENS.md`. Resumo de causa/decisão por fase;
verificação foi estática em todas (sem teste in-game, por instrução).

- **Fase 1 — base e topo independentes.** Causa: um único escalar por coluna
  expandia a nuvem simetricamente do centro (`surface_inf/sup` com o mesmo
  `shapedValue`), então toda coluna ocupava a faixa inteira. Correção:
  `cloud_field_pair_lod`/`cloud_height_pair_with_warp` (`cloud_noise.glsl`)
  expõem as duas oitavas já amostradas — `.x` campo misto (topo, inalterado),
  `.y` oitava de detalhe sozinha (espessura) — sem fetch novo; `cloud_column_field`
  virou `vec4` (`.w` = espessura base superior). Aplicado nos 5 pontos que
  calculam superfícies (câmera, marcha, marcha de luz, camada superior ×2;
  auto-sombra segue só no topo, que é o que ela testa) via `cloudSurfaces`:
  a base pende do topo (`topo - espessura >= 4`), em vez de ancorar no plano
  médio, que partia a coluna numa altitude fixa; colunas vazias colapsam.
  shortcut: espessura limitada à faixa nominal, então distâncias de plano seguem válidas.
- **Fase 2 — perfil vertical suave.** Densidade dentro da coluna deixou de ser
  laje sólida: peso `0.35 + 0.65*sin(πt)` entre base e topo, nos dois ramos.
  Erosão de alta frequência pulada (sem teste in-game não há corte calibrável;
  o topo já usa campo filtrado, §1).
- **Fase 3 — cor no horizonte.** Causa: termos com `eyeDirection.y`/`view_y_inv`
  na opacidade e na cor. Correção: alvo de opacidade fixo, sem fator de pitch
  (a marcha acumula o comprimento real do raio, então o ângulo raso satura
  sozinho); termo de pitch da cor de baixo virou constante 0.13; o ramo
  entre-camadas da superior mantém o `step(0, eyeDirection.y)` (não força o
  gate olhando para baixo entre os decks). **Gate de horizonte revertido para o
  plano nominal:** usar a superfície local da câmera acendia o fade ao chegar
  no nível das nuvens e desenhava uma linha no meio da tela separando as cores
  da nuvem. Restam só usos intencionais de `eyeDirection.y` (fade de horizonte,
  geometria, termos de vista de cima).
- **Fase 4 — desempenho (revertida após teste em jogo).** O early-out de coluna
  vazia abria um buraco circular em volta da câmera ao voar no nível das nuvens
  (coluna de entrada vazia não implica raio vazio); o cache de warp a cada 4
  passos causava descontinuidade no campo (faixas/listras). Ambos removidos;
  passos adaptativos, LOD por distância e meia-resolução seguem pulados e
  registrados no plano.
- **Fase 5 — QA estática.** Compilação dos estágios tocados idêntica à baseline
  da Fase 0 (composite/água limpos; `solid_dh_water` só o `#` solto pré-existente);
  grep final sem escalar único residual nem early-out/cache de warp; bordas
  (cobertura 0%/100%, chuva, torres, camada superior, Nether/End/planetas) lidas
  por construção, caindo em ramos existentes.
- **Fase 6 — fechamento.** Nenhum slider novo: `CLOUD_INF_SCALE`/`CLOUD_SUP_SCALE`
  seguem como a exposição do desenho novo (nada em `config.glsl`/
  `shaders.properties`/lang). Nenhum define de debug deixado para trás.

**Não testado em jogo (Fases 0–6):** forma final das colunas finas/suspensas,
matiz no horizonte após a normalização nova, custo real por perfil. O que se
garante por construção: compilação, contratos dos chamadores e invariantes —
não o julgamento estético.

## 6. Nota sobre sombra de nuvens no DH

`solid_dh_blocks_fragment.glsl` e `solid_dh_water_fragment.glsl` passaram a
declarar `uniform sampler2D ydCloudNoise`, ligado por
`customTexture.ydCloudNoise = textures/clouds_natural_512_R_8bit.png` em
`shaders.properties`. Isso contorna `gaux2` sem binding e `texture.dh_*`
ignorado. Risco: se esta versão do Iris também ignorar `customTexture` no
estágio DH (como fez com nomes arbitrários de sampler), a sombra de nuvem no
LOD volta a não aparecer; o `noisetex` (`texture.noise`) é o fallback garantido,
mas usa a textura de água e não bate com o padrão do céu.
