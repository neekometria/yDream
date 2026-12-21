# M11 — Céu do End

Validação estática e de fórmula apenas. **Sem rodada em jogo**: percepção, aliasing, A/B e custo
real ficam para a QA do jogador.

| Item do plano | Status |
|---|---|
| E2 Olho v2 | Feito — corona interna/externa, prominências, pupila lenta, anel opcional, pulso |
| E3 Véus | Feito — `endVeilLayer`, cortinas por ruído direcional compartilhado |
| E4 Fendas | Feito — `endRiftLayer`, contorno celular com franja cromática |
| E5 Poeira de Memória | Feito — `endDustLayer`, motes com brilho do Olho |
| E10 Eco | Feito — P2, `END_ECHO` default 0, `final_fragment.glsl` |
| Ordem das camadas | Feito — `prepare` monta `ydSkyFogColorAt` (base) + Olho + véus + fendas + poeira + aura de domínio; não há segundo céu |
| Pupila/anéis não perseguem a câmera | Feito — ancorados em `END_CORE_DIR` e `worldDir`, sem matriz de view |
| Acessibilidade | Feito — pulsos congelam com `ACCESS_REDUCE_MOTION`; eco desliga; tudo lento (≤ ~0.05 Hz) |

## Camadas e custo por fórmula (High = 3)

Todas chamadas no `prepare` (uma vez por pixel de céu; o resto do quadro é coberto pelo early-out
de `facing <= 0` do Olho e pelas condições de camada).

| Camada | Chamadas | Tier |
|---|---|---|
| `endCoreLayer` | 3 `ydNoise3` + 2 `ydEndFbm` (cada 2 `ydNoise3`) + 4 `sin` | Olho em High/4/5; em <3 usa 1 `ydNoise3` e `fine=0.5` no lugar de 2 `ydEndFbm` |
| `endVeilLayer` | 1 `ydEndFbm` + 1 `sin` | ≥2; extra 1 `ydNoise3` em ≥4; escala 0.55 em 2 |
| `endRiftLayer` | 2 `ydEndFbm` | ≥3; early-out por horizonte/olho antes do ruído |
| `endDustLayer` | 0 ruído (hash) | ≥3; early-out por horizonte |
| `endSkyGradient` | 1 `pow` + 1 `exp` | sempre (base) |
| Eco (final) | 2 `ydSlowNoise` + 1 hash | só com `END_ECHO=1` e `!reduce_motion` |

Sem buffer, imagem 3D, passe ou textura nova. Em `YDREAM_QUALITY` 0–1: Olho simplificado, sem véus
(<2), sem fendas/poeira (<3). `SHOWCASE_MODE` (5) só aumenta as amostras do Olho/véus.

## Pulso e acessibilidade

- Olho: pulso `±6%` de intensidade em `ydSlowNoise(t*0.004)` — período > 4 minutos; `reduce motion`
  zera o termo. Pupila usa `ydSlowNoise(t*0.0032)` misturado com 0.5 quando `reduce motion` está
  ligado (abertura fixa).
- Véus: deriva linear lenta (`0.009, 0.003, -0.006` × `END_AURORA_SPEED`); sem pulso rápido.
- Fendas: pulso `0.72..1.0` em `ydSlowNoise(t*0.045)`; com `reduce motion` o pulso é `1.0` fixo.
- Poeira: respiração em `ydSlowNoise(t*0.035)`; com `reduce motion` o termo é congelado.
- Eco: `echoEnable = END_ECHO * (1 - ACCESS_REDUCE_MOTION)`; sem eco quando reduce motion.
- Nenhuma camada usa `sin` com frequência > 0.05 Hz; não há estroboscopia nem flash.

## Domínio e interação com o resto

`endFull *= 1 + clamp((endDomain-1)*0.22, 0, 0.18)`: aura no máximo +18% perto do centro, ausente
fora de `END_DOMAIN_RADIUS`. Véus pegam `0.75+0.25*domain`, fendas `0.80+0.20*domain`, poeira
`0.75+0.25*domain`; o Olho não usa domínio. O domínio também altera a densidade de névoa (até +11%),
coberto no M10.

## Limites conhecidos

- **Poeira (E5)** é direção de céu, sem parallax de translação: ela gira com a câmera e não tem
  profundidade. O plano pedia "motes com parallax"; a implementação usa apenas direção, como as
  camadas do Nether, para não ler depth no `prepare` (sem depth no estágio). Limite registrado: sem
  parallax de posição; trocar quando houver um passe de céu com depth ou um buffer de pontos.
- **Olho** é um disco projetado em plano tangente com tangente limitada por `END_CORE_SIZE`; não
  há auto-oclusão de véu atrás do disco além do `eyeClear` angular.
- O Olho não recebe `END_DOMAIN`, só o resto do céu.
- `END_CORE=0` remove só o Olho v2; véus/fendas/poeira continuam.
- **Custo High ≤ +0,8 ms não medido.** O Olho em High tem ~7 chamadas de `ydNoise3` por pixel de
  céu; o tier 2 tem 3 no Olho + 2 nos véus; tier 0–1 tem 1–2. Se a rodada em jogo estourar, cortar
  `YDREAM_QUALITY >= 3` do `fine`/`cells` do Olho em High (o caminho `>=3` já é otimizado para 1
  `ydNoise3` + 1 `ydEndFbm`; remover o `fine` economiza 1 `ydNoise3`).
- `END_EYE_RING`, `END_EYE_PROMINENCES`, `END_RIFTS`, `END_AURORA`, `END_STAR_SILT` são `#if` de
  compilação (recarregam o pack); forças e velocidades são uniformes.
- A paleta de véus/fendas/poeira vem do mood; `END_SKY_PALETTE`/`END_CORE_PALETTE` continuam sendo
  as bases misturadas por `END_MOOD_STRENGTH`.

## Falta a rodada em jogo

- Olho visível × coberto, FOV alto/baixo, Showcase e High; aliasing de véus/fendas com TAA/FXAA.
- `END_ECHO` ligado/desligado; `ACCESS_REDUCE_MOTION` ligado/desligado.
- Moods 0/1/2 e A/B do mood 0 (com `END_DOMAIN=0` para comparar com a v0.6).
- Custo no High e capturas antes/depois.

## Rework visual do End (pós-M12, 2026-12-21)

- **Céu**: novo gradiente em três paradas (`END_SKY_ZENITH/MID/HORIZON`) + `END_SKY_VOID` abaixo do
  horizonte; `endNebulaLayer` (rio de gás inclinado 2:1, dobras/filamentos, dust lane, 2 ruídos na
  qualidade 2 e 6 na 3+); `endStarLayer` (campo fraco 3D + estrelas raras brilhantes, magnitude/cor
  por célula, cintilação lenta congelada por `ACCESS_REDUCE_MOTION`). `END_NEBULA`, `END_STARS`,
  `END_STAR_TWINKLE` e as forças/densidades são configuráveis e aparecem em `SCREEN_END`.
- **Fog/luz**: `ydSkyFogColorAt` usa `END_MIST_HIGH_TINT` (frio) em vez de âmbar fixo; a luz do End
  passa a `END_LIGHT_COLOR = vec3(0.100, 0.130, 0.180)`, com tint por mood. O alvo do fog continua
  sem Olho/nebulosa/estrelas/véus/fendas/poeira e a paridade vanilla/DH/Voxy foi mantida.
- **Moods**: 0 = Véu de Ciano (padrão), 1 = Expansão Violeta, 2 = Horizonte de Cinzas. Paletas base
  de céu/núcleo/nebulosa/véus/fendas/poeira agora têm bases explícitas `END_BASE_*`/`END_MOOD_*`,
  sem autodefinição de macro. `END_RIFTS` e `END_STAR_SILT` passaram a default `0` (novo céu já
  carrega o peso visual).
- **Materiais**: sheen de púrpura usa `END_CORE_RIM` misturado ao violeta; demais IDs preservados.
- **Validação estática (2026-12-21)**: `world1/prepare`, `composite`, `deferred`, `final`,
  `gbuffers_terrain`, `gbuffers_skytextured` (vsh/fsh) compilam com `glslangValidator` (flat, stubs);
  `gbuffers_skybasic.vsh` mantém a falha pré-existente de `cameraPosition`. Variantes do `prepare`:
  moods 0/1/2, strength 0, qualidade 0–5, `END_NEBULA/END_STARS/END_STAR_TWINKLE/END_CORE/END_AURORA/
  END_EYE_PROMINENCES` off, `END_RIFTS/END_STAR_SILT/END_EYE_RING` on, paletas 1/2 — todas OK.
  `git diff --check`, chaves de idioma e autodefinição de macros OK.
- **Prévia off-line**: `qa/m11/evidence/end_sky_preview.png` (port Python/numpy das fórmulas, mood 0,
  qualidade 3, sRGB simples, sem terreno/pós-processamento): Olho, horizonte, horizonte lateral e
  vazio. Ainda **falta a rodada em jogo** com os 12 cenários do plano, câmeras/qualidades variadas e
  FPS/p95 reais.

### Integração do Olho ao ambiente (2026-12-21)

- Escolha: **integrar** o núcleo ao ambiente (não remover). O Olho continua em `END_CORE_DIR`
  (zênite), agora como fonte da atmosfera:
  - `ydEndCoreScatter` em `end_sky.glsl` adiciona um halo largo/frio (`END_CORE_RIM`) na direção do
    Olho dentro de `ydSkyBase`; como `ydSkyFogColorAt` o usa, **céu e alvo do fog** (prepare e
    finalcolor vanilla/DH/Voxy) herdam o mesmo halo — paridade mantida, sem ruído nem custo extra
    (dois `dot`/`pow`, só com `END_CORE=1`).
  - `ydEndDomainAt` segue moldando densidade de fog e aura; a aura do domínio agora soma um tint
    `END_CORE_RIM * domainAura * facing² * 0.09`, então perto da ilha central o domínio parece luz
    do próprio Olho, não um segundo clima.
  - Godrays, brilho de nuvens, direção da luz (`light_vertex*`, `shadow_src_vertex`) e sheen de
    obsidiana/púrpura já usavam `END_CORE_DIR`/`END_CORE_RIM` e foram preservados.
- Validação estática: `glslangValidator` OK em `prepare`, `final`, `composite`, `deferred`,
  `gbuffers_skybasic/skytextured/terrain` (vsh/fsh) e variantes do `prepare` com `END_CORE=0`,
  moods 1/2, qualidade 0/2/5, `END_DOMAIN=0`, paletas 2 (0 falhas); `git diff --check` OK.
- Prévia off-line atualizada em `qa/m11/evidence/end_sky_preview.png` (com halo/aura).

### Correção do núcleo (2026-12-21, pós-print)

- **Linhas**: as listras horizontais eram `linePhase = n.y * COUNT * PI` com `pow(1-|sin|,10)`
  (faixas periódicas de polo a polo na cor `END_CORE_VEIN`). Removidas; no lugar, filamentos
  orgânicos derivados do contorno do próprio campo `cells` (sem amostra de ruído extra),
  quebrados por `fine` e coloridos por `END_CORE_LINE_COLOR`. `END_CORE_LINE_STRENGTH` agora
  começa em `0.0` (sem filamentos por padrão); opção e traduções ajustadas nos 3 idiomas.
- **Pontos pretos**: `heat = 0.85*cells + 0.35*fine + 0.05` deixava células frias em `DEEP`
  (0.015, 0.07, 0.13), lidas como buracos pretos no disco iluminado. Novo mapeamento
  `heat = 0.30 + 0.50*cells + 0.20*fine` com `DEEP→MID` em `smoothstep(0.15, 0.50)` e
  `HOT` em `smoothstep(0.72, 1.00)`: o piso fica no azul médio e os realces quentes ficam raros.
  A pupila continua sendo a única região escura intencional.
- Validação: `glslangValidator` OK em todos os TUs e 9 variantes do `prepare` (0 falhas);
  prévia off-line regerada em `qa/m11/evidence/end_sky_preview.png`.

### Remoção do núcleo planetário (2026-12-21)

- Removido todo o subsistema do Olho/núcleo: `endCoreLayer`, `ydEndCoreScatter`, opções
  `END_CORE*`/`END_EYE_*` (config, `SCREEN_END`, `sliders`, `realtime.properties` e os 3 `.lang`),
  paletas/moods `END_*_CORE_*`, mixes `END_CORE_*`, e os `eyeClear` de nebulosa/estrelas/véus/
  fendas/poeira (as camadas agora não desviam de nenhum ponto do céu).
- `END_CORE_DIR` virou `END_LIGHT_DIR` (zênite) em luz, sombras, godrays, brilho de nuvens e
  gloss/Voxy/DH: a iluminação fria direcional do End continua igual, sem astro desenhado no céu.
- Sheen de obsidiana/púrpura/chorus voltou a cores literais (sem `END_CORE_RIM`/`END_CORE_LINE_COLOR`);
  a aura de domínio voltou a ser só multiplicador escalar.
- Validação: `glslangValidator` OK em todos os TUs e variantes; `git diff --check` OK; chaves de
  idioma sem duplicatas e sem referências órfãs a `END_CORE`/`END_EYE`.
