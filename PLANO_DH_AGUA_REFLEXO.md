# Plano de Correção — Distant Horizons, Água e Reflexos

Auditoria estática focada nos passes de **Distant Horizons (DH)**, **água (vanilla + DH)** e **reflexos (SSR + cristal/gelo + céu/nuvens)**.  
Cada item aponta arquivo, linhas, causa raiz e a menor correção completa (sem reescrita desnecessária).

---

## Resumo por Prioridade

| Prioridade | Qtd | Foco |
|---|---:|---|
| **P0 — Crítico** | 4 | Quebra de depth/binding do DH, refração morta no DH, dupla/tripla fog subaquática, divisão por zero com `dhRenderDistance == 0` |
| **P1 — Alto** | 3 | Bugs de SSR (projeção atrás da câmera, alcance no DH, espessura), inversão Beautiful/Cinematic, `cristal_shader` invertido, bugs de cor/luz no terreno DH |
| **P2 — Médio** | 2 | Costura visual Vanilla ↔ DH na água (ondas, noite, SSS, sol, Snell), fallback de dimensões desconhecidas sem `dh_*` |
| **P3 — Baixo** | 1 | Código morto, opções/sliders órfãos e passes desativados |

---

## P0 — Críticos

### 1. Contrato inconsistente de `dhDepthTex0` vs `dhDepthTex1` e falta de guarda contra `0.0`

**Onde ocorre:**
- `shaders/common/composite_fragment.glsl:142-146` (`dh_sun_clear`): lê `dhDepthTex1` sem guarda `> 0.000001`. A linha `213` do **mesmo arquivo** documenta que `dhDepthTex1` chega `0.0` (sem binding) no composite deste Iris → `step(0.999999, 0.0)` retorna `0.0` e **zera os godrays** quando o sol está na tela.
- `shaders/common/composite_fragment.glsl:306-307` (`YDREAM_CLOUD_PASS`): lê `dhDepthTex0` sem guarda `> 0.000001` → se `0.0`, `dhCloudDist = dhNearPlane` e corta as nuvens.
- `shaders/common/composite1_vertex.glsl:24` (`flare_sky`): lê `dhDepthTex0` sem tratar `0.0` como céu → mata o lens flare quando o buffer está zerado/sem binding.
- `shaders/common/composite2_fragment.glsl:159-165`: lê `dhDepthTex1` sem guarda `> 0.000001` → se `0.0`, classifica **todo o céu** como geometria LOD no `dhNearPlane`, quebrando reprojeção do TAA e Motion Blur. Além disso, usa `depthtex1` (só opacos) para vanilla, causando ghosting na superfície da água.
- `shaders/lib/water_ssr.glsl:28-32` (`ydr_water_ssr_scene_z`), `shaders/lib/water.glsl:116` (`scene_depth_sky`), `shaders/lib/water.glsl:199` (`water_shader`), `shaders/lib/water_dh.glsl:79` (`water_shader_dh`): todos testam `dd < 0.999999` sem `dd > 0.000001`. Se `dhDepthTex1` vier `0.0`, o depth linear colapsa para `dhNearPlane`, zerando `thickness`, disparando falso hit no SSR e marcando o céu inteiro como sólido no `cristal_shader`.

**Correção mínima:**
- Criar um único helper compartilhado (ou padrão único em `lib/depth_dh.glsl` / `lib/water_body.glsl`): `bool dhDepthValid(float d) { return d > 0.000001 && d < 0.999999; }` e aplicá-lo em **todos** os consumidores acima.
- Nos passes `composite` / `composite1` / `composite2`, usar `dhDepthTex0` (já validado no Iris alvo) em vez de `dhDepthTex1`.
- Em `composite2_fragment.glsl`, avaliar usar `depthtex0` (ou manter `depthtex1` somente se o TAA de mão/entidade exigir — validar em jogo).

---

### 2. Refração quebrada na água DH e `destinationDepth` obsoleto no fallback (Vanilla e DH)

**Onde ocorre:**
- `shaders/lib/water_dh.glsl:100-104`:
  ```glsl
  float destinationDepth = texture2D(depthtex1, refractUV).r;
  float baseDepth = texture2D(depthtex1, screenUV).r;
  if (destinationDepth >= 0.999999 || destinationDepth < baseDepth - 0.00005) {
      refractUV = screenUV;
  }
  ```
  Na zona do DH, `depthtex1` é sempre céu (`1.0`). Logo `destinationDepth >= 0.999999` é **sempre verdadeiro** e `refractUV` volta para `screenUV` em 100% dos pixels — a refração no DH nunca acontece.
- `shaders/lib/water.glsl:219-225` e `shaders/lib/water_dh.glsl:102-110`: quando `refractUV` cai no fallback `refractUV = screenUV`, `destinationDepth` **não é atualizado para `baseDepth`** antes de chamar `ydr_bed_underwater_fog(..., refractUV, destinationDepth, ...)`. Se o pixel refratado era céu (`1.0`) ou estava à frente da água, `ydr_bed_underwater_fog` recebe a profundidade errada.
- `shaders/lib/water_body.glsl:56` vs `water.glsl:199` / `water_dh.glsl:79`: `ydr_bed_underwater_fog` consulta `dhDepthTex0` enquanto `thickness` consulta `dhDepthTex1`. Se `dhDepthTex0` contiver a própria água DH, `bedDist <= surfaceDepth` força o fallback de coluna infinita mesmo em água rasa.

**Correção mínima:**
- Em `water_dh.glsl`, validar `refractUV` contra `dhDepthTex1` (com fallback para `depthtex1` quando vanilla estiver presente), usando o helper de validade `dhDepthValid`.
- Em `water.glsl` e `water_dh.glsl`, atualizar `destinationDepth = baseDepth` dentro do `if` de fallback de `refractUV`.
- Alinhar qual sampler DH (`dhDepthTex1` opaco quando bound, com fallback seguro) é usado entre `thickness` e `ydr_bed_underwater_fog`.

---

### 3. Terreno DH tratado como céu no `deferred` + dupla/tripla fog subaquática

**Onde ocorre:**
- `shaders/common/deferred_fragment.glsl:187-196`: quando `isEyeInWater == 1`, checa `if (linearDepth > 0.9999)` usando apenas `depthtex0`. Como `dh_terrain` renderiza **antes** de `deferred`, todo o terreno DH tem `depthtex0 == 1.0` e é sobrescrito/misturado com `underwaterSky`/`windowSky` tanto em `colortex1` quanto em `gaux1`.
- `shaders/src/finalcolor_dh.glsl:38-68` + `shaders/common/composite_fragment.glsl:355-394`: quando `isEyeInWater == 1`, `finalcolor_dh.glsl` aplica fog subaquática em `dh_terrain` **e** em `dh_water`; em seguida, `composite_fragment.glsl` aplica a **mesma fog subaquática de novo** sobre `colortex1` usando `ydr_underwater_opaque_distance`.
- Efeito colateral grave na água DH: `solid_dh_water_fragment.glsl` inclui `finalcolor_dh.glsl`, fechando a janela de Snell vista de baixo com `uwTransEff` — enquanto a água vanilla (`finalcolor.glsl:41`) não aplica fog subaquática nenhuma ali.

**Correção mínima:**
- Em `deferred_fragment.glsl:188`: só tratar como céu submerso se `linearDepth > 0.9999` **e** `!dhDepthValid(texture2DLod(dhDepthTex0, texcoord, 0.0).r)` (o sampler `dhDepthTex0` já está declarado no arquivo).
- Definir **um único dono** da fog subaquática no DH: remover o bloco `else` (submerso) de `finalcolor_dh.glsl` e deixar `composite_fragment.glsl` aplicar o meio aquático uma única vez para vanilla + DH com a mesma função (mantendo a janela de Snell intacta no `dh_water`).

---

### 4. Divisão por zero na fog e descarte indevido de terreno vanilla com `dhRenderDistance == 0`

**Onde ocorre:**
- `shaders/src/fog_vertex.glsl:17` e `shaders/src/fog_vertex_dh.glsl:4`: `gl_FogFragCoord / dhRenderDistance` sem guarda quando `dhRenderDistance <= 0` → gera `+Inf`/`NaN`, saturando `frogAdjust = 1.0` (tela inteira em fog).
- `shaders/common/solid_blocks_fragment.glsl:28-31, 212-213`: diferente de `water_blocks_fragment.glsl:344`, não declara nem verifica `dhRenderDistance > 0 && dhNearPlane > 0.0` antes do crossfade → descarta chunks vanilla e abre buracos quando o DH está instalado mas desativado.

**Correção mínima:**
- Em `fog_vertex.glsl`: usar `float fogEnd = (dhRenderDistance > 0) ? float(dhRenderDistance) : far;` (e no caso `dhRenderDistance <= 0`, usar o expoente vanilla `mix(fogDensityCoeff, 1.0, vertexRain)`).
- Em `fog_vertex_dh.glsl`: proteger com `max(float(dhRenderDistance), far)`.
- Em `solid_blocks_fragment.glsl`: declarar `uniform int dhRenderDistance;` sob `#if defined DISTANT_HORIZONS` e aplicar o mesmo guard `if (dhRenderDistance > 0 && dhNearPlane > 0.0 && dhSpan > 1.0)`.

---

## P1 — Altos

### 5. Bugs geométricos e de alcance no SSR de água (`shaders/lib/water_ssr.glsl`)

**Onde ocorre:**
- `ydr_water_project_view` (`linha 15`): `clip.xy / max(abs(clip.w), 1e-6) * sign(clip.w)` — se `clip.w <= 0.0` (ponto atrás da câmera), `sign(clip.w)` inverte X/Y e projeta o raio de volta para dentro da tela como falso hit.
- `rayLength` (`linha 42`): `clamp(abs(viewPos.z) * 0.42, 2.0, 42.0)` — 42 blocos é insuficiente para refletir montanhas/ilhas do DH na água distante (200–2000 blocos).
- `thickness` vs `stride` (`linhas 43, 57-58`): com `stride` de 3–5+ blocos e `thickness = max(0.12, abs(samplePos.z) * 0.012)`, raios pulam através de paredes/blocos sem detectar impacto.
- Refino binário (`linhas 59, 67-83`): `hit` é calculado **antes** do refino binário (usando o `delta` grosso) e nunca é recalculado; `midUV` não verifica saída de tela nem `clip.w <= 0`; falta `edgeFade` em `hitUV` (causa corte seco nas bordas da tela).

**Correção mínima:**
- Retornar `vec3(uv, clip.w)` (ou checar `samplePos.z >= -near`) e dar `break` quando `clip.w <= 0.0`.
- Escalar `rayLength` com `abs(viewPos.z)` até um teto maior sob `DISTANT_HORIZONS` (ex.: `min(abs(viewPos.z) * 0.55, 256.0)`) e escalar `thickness` com `max(stride * 0.65, abs(samplePos.z) * 0.015)`.
- Recalcular `hit` após o refino binário e multiplicar por um `edgeFade` suave nas bordas de `hitUV` (`smoothstep(0.0, 0.08, min(...))`).

---

### 6. Inversão de qualidade de reflexo, `cristal_shader` invertido, nuvens submersas no DH e falta de clamp

**Onde ocorre:**
- `shaders/lib/config.glsl:1418-1434`: `WATER_REFLECTIONS == 3` (**Cinematic**) usa `12 / 8` passos de SSR, enquanto `WATER_REFLECTIONS == 2` (**Beautiful**) usa `24 / 12` (invertido). Além disso, `WATER_REFLECTION_QUALITY` (`25/50/75/100/125`) só diferencia `< 100` de `>= 100`.
- `shaders/lib/water.glsl:277` (`cristal_shader`): `sun_reflection(normalReflect) * lightColor * visibleSky * hitValid` — multiplica por `hitValid` em vez de `(1.0 - hitValid)`. O brilho do sol no vidro/gelo aparece quando o raio é **bloqueado** por terreno e some quando aponta para o céu.
- `shaders/common/solid_dh_water_fragment.glsl:233-243`: `CLOUD_REFLECTION` executa `get_cloud(...)` sem `if (isEyeInWater == 0)` (marcha nuvens no reflexo mesmo debaixo d'água).
- `shaders/src/writebuffers.glsl:18-24`: ramos `DH_WATER_F` e `DH_BLOCK` não aplicam `clamp(blockColor, vec4(0.0), vec4(vec3(50.0), 1.0))`, permitindo que valores inválidos/explosivos vazem para `colortex1`, Bloom e TAA.

**Correção mínima:**
- Em `config.glsl`: corrigir os passos para crescerem monotonicamente (`Beautiful < Cinematic`) e mapear os 5 níveis de `WATER_REFLECTION_QUALITY` (ou escalar proporcionalmente).
- Em `water.glsl:277`: trocar `* hitValid` por `* (1.0 - hitValid)`.
- Em `solid_dh_water_fragment.glsl:233`: envolver o bloco em `if (isEyeInWater == 0)`.
- Em `writebuffers.glsl:18-24`: adicionar `blockColor = clamp(blockColor, vec4(0.0), vec4(vec3(50.0), 1.0));`.

---

### 7. Bugs de iluminação e cor no terreno DH (`shaders/common/solid_dh_blocks_fragment.glsl`)

**Onde ocorre:**
- `linha 243`: `blockColor.rgb *= mix(realLight, dhLavaLight, max(isDhLava, nightVision * 0.125));` — com **Night Vision** fora de lava (`isDhLava == 0`), mistura a luz do terreno DH com `dhLavaLight = vec3(1.29, 3.70, 0.06)` (**verde-limão**) em vez de `vec3(1.0)`.
- `linha 160`: `syntheticNoise *= terrainRain;` — `getTerrainRain()` inclui `rainStrength`, então o ruído sintético do terreno DH é **zerado sempre que não está chovendo** (o comentário indica que deveria apenas desligar acima das nuvens).
- `linhas 258-267`: quando `cameraPosition.y > CLOUD_PLANE_SUP && blockY < CLOUD_PLANE`, multiplica o terreno DH por `0.4` e aplica `ZENITH_SKY_RAIN_COLOR * 0.35` **mesmo com `rainStrength == 0`** (dia limpo).
- `linha 225` (`DH_SHADOWS`): `shadowValue = mix(1.0, shadowSample, shadowFade);` sobrescreve `shadowValue = abs((dayNightMix * 2.0) - 1.0)` da linha `196`, removendo o fade do crepúsculo dentro do `dhShadowRange` e criando uma banda brilhante no pôr/nascer do sol.

**Correção mínima:**
- `linha 243`: separar Night Vision de lava:
  ```glsl
  vec3 nvLight = mix(realLight, vec3(1.0), nightVision * 0.125);
  blockColor.rgb *= mix(nvLight, dhLavaLight, isDhLava);
  ```
- `linha 160`: usar apenas a máscara de altitude `(1.0 - smoothstep(CLOUD_PLANE_CENTER + 20.0, CLOUD_PLANE_CENTER + 70.0, dhWorldY))` sem multiplicar por `rainStrength`.
- `linhas 258-267`: condicionar/ponderar o escurecimento e `rainFog` por `rainStrength` (só atuar quando estiver chovendo).
- `linha 225`: multiplicar pelo fator crepuscular (`shadowValue *= mix(1.0, shadowSample, shadowFade);`) em vez de sobrescrever.

---

## P2 — Médios

### 8. Paridade visual Vanilla ↔ DH na água (costura no crossfade e janela de Snell)

**Onde ocorre:**
- `shaders/common/solid_dh_water_fragment.glsl`: faltam quatro termos presentes em `water_blocks_fragment.glsl`:
  1. Glow solar/lunar em `skyColorReflect` (`water_blocks_fragment.glsl:193-201`);
  2. Escurecimento noturno `waterNightDim` (`water_blocks_fragment.glsl:267-268`);
  3. SSS nas cristas de onda (`water_blocks_fragment.glsl:277-285`);
  4. `#define YDR_WATER_WINDOW_CLOUDS` para nuvens na janela de Snell (`water_blocks_fragment.glsl:119`).
- `shaders/lib/water_dh.glsl:22` (`sun_reflection`): usa `worldTime > 12900` em vez de `step(0.5, dayNightMix)` e omite `astroFade` (sol/lua continuam refletindo abaixo do horizonte).
- `shaders/common/solid_dh_water_fragment.glsl:299` vs `water_blocks_fragment.glsl:288-291`: fórmula de `fresnel` sob `WATER_TEXTURE == 1` diverge entre vanilla e DH.
- `shaders/common/solid_dh_water_vertex.glsl:80-81` vs `shaders/src/position_vertex_dh.glsl:3-5`: `gl_Position` projeta `position.y -= 0.125`, mas `fragposition` é calculado sem o `-0.125` (desalinhando `surfaceDepth` e a origem do SSR em 0.125 bloco).
- `shaders/lib/water_compose.glsl:105`: `windowHasTerrain` testa `dhDepthTex0 < 0.999999`; se `dhDepthTex0` incluir água DH, pode substituir céu/sol/nuvens da janela de Snell pelo `gaux1`.
- `shaders/common/composite_fragment.glsl:420-446`: `uwDistance` usa `depthtex0` (que inclui superfície da água), logo caustics podem ser projetadas na própria superfície da água vista de baixo (`uwWorld.y <= 62.5`).

**Correção mínima:**
- Extrair ou espelhar os 4 termos de paridade em `solid_dh_water_fragment.glsl` e alinhar `sun_reflection` de `water_dh.glsl` com `water.glsl`.
- Derivar `fragposition` em `solid_dh_water_vertex.glsl` de `(gbufferModelView * position).xyz` (mantendo o cálculo de `fogDistance` alinhado com `gl_FogFragCoord` do vanilla).
- Em `composite_fragment.glsl:421`, restringir caustics à geometria opaca (testando `depthtex1` ou `depthtex0 >= depthtex1 - 1e-5` quando o alvo é vanilla).

---

### 9. Dimensões desconhecidas / mods sem programas `dh_*` na raiz

**Onde ocorre:**
- `shaders/` (raiz) não possui `dh_terrain.vsh/fsh`, `dh_water.vsh/fsh` nem `dh_shadow.vsh/fsh` (presentes apenas em `world0/`, `world-1/`, `world1/` e `northstar_*`). Em dimensões de mods com DH ativo, o Iris não encontra shaders DH na raiz.

**Correção mínima:**
- Adicionar os wrappers mínimos `dh_terrain.vsh/fsh` e `dh_water.vsh/fsh` (com `#define UNKNOWN_DIM`) na raiz `shaders/`, seguindo exatamente o padrão de `world0/dh_*`.

---

## P3 — Baixos / Limpeza

### 10. Código morto, opções órfãs e passes desativados

- `shaders/common/solid_dh_water_fragment.glsl:89-125`: `dh_water_cloud_coverage()` e seu `#include "/lib/cloud_noise.glsl"` nunca são chamados → remover.
- `shaders/lib/config.glsl:109, 294-295, 1193-1201` + `shaders/shaders.properties:322, 433` + `shaders/lang/*.lang`: `WATER_FOAM`, `DH_SHADOW_REACH` e `DH_SHADOW_SOFTNESS` não são lidos por nenhum shader ativo → remover do menu/sliders (ou implementar `WATER_FOAM` separadamente).
- `shaders/shaders.properties:476`: `texture.dh_terrain.colortex7 = colortex7` é ignorada pelo Iris alvo (já anotado em `qa/m14/NOTES.md`).
- `shaders/deferred5.fsh/vsh` (que também mistura `dhDepthTex1` não-linear com `depthtex0`), `shaders/common/reflection_fragment.glsl` e `composite6.*`: desabilitados em `shaders.properties` (`program.*.enabled = false`); podem ser removidos em um commit de limpeza separado.

---

## Ordem Sugerida de Execução

1. **Etapa 1 (Depth & Guards — P0 #1 e #4):** Helper `dhDepthValid` + troca para `dhDepthTex0` nos composites + guards de `dhRenderDistance > 0` em `fog_vertex*` e `solid_blocks_fragment`.
2. **Etapa 2 (Submerso & Refração — P0 #2 e #3):** Corrigir `deferred_fragment` (DH não é céu), remover dupla fog em `finalcolor_dh.glsl`, corrigir refração DH em `water_dh.glsl` e fallback de `destinationDepth` em `water.glsl`/`water_dh.glsl`.
3. **Etapa 3 (Reflexos & Terreno DH — P1 #5, #6, #7):** Corrigir `water_ssr.glsl`, `config.glsl` (passos Beautiful/Cinematic), `cristal_shader`, `CLOUD_REFLECTION` submerso no DH, clamps em `writebuffers.glsl`, e os 4 bugs de `solid_dh_blocks_fragment.glsl`.
4. **Etapa 4 (Paridade & Limpeza — P2 #8, #9 e P3 #10):** Fechar costura Vanilla ↔ DH na água, adicionar `shaders/dh_*` raiz e limpar código/opções mortas.

---

## Checklist de Verificação (in-game com Iris + DH)

- [ ] **Acima d'água (dia/pôr do sol/noite):** sem costura de brilho/cor entre água vanilla e água DH; refração ativa na água DH; sem corte brusco do SSR nas bordas da tela nem falso hit olhando para baixo/atrás.
- [ ] **Submerso (raso e fundo):** janela de Snell contínua entre vanilla e DH com nuvens e sol; terreno DH visível sob a mesma fog do vanilla (sem dupla fog nem "céu falso" do `deferred`); caustics só no leito, não na superfície.
- [ ] **DH ligado vs `dhRenderDistance = 0`:** sem buracos no terreno vanilla, sem tela 100% em fog, godrays e lens flare funcionando normalmente.
- [ ] **Terreno DH especial:** testar **Night Vision** no Overworld (sem tom verde-limão), voar acima das nuvens em dia limpo (sem escurecer `* 0.4`), e pôr do sol (sem faixa brilhante no `dhShadowRange`).
- [ ] **Vidro/Gelo + TAA:** brilho solar no vidro/gelo aparece voltado para o céu e some atrás de paredes; céu sem ghosting/arrasto no TAA/Motion Blur com DH ativo.
