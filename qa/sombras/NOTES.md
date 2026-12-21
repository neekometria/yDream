# Sombras — refatoração

## O que mudou

- **`shaders/lib/config.glsl`**: todas as opções de sombra num único bloco:
  `SHADOW_CASTING`, `SHADOW_RESOLUTION`, `SHADOW_DISTANCE`, `SHADOW_FILTER`,
  `SHADOW_BLUR`, `SHADOW_BIAS`, `PIXELATED_SHADOW_SCALE`, `COLORED_SHADOW`,
  `NIGHT_SHADOWS`, `SHADOW_BLOCKLIGHT_COUPLING`, `PLAYER_SHADOW_FLOOR`,
  `PLAYER_EF_BIAS`, `CLOUD_GROUND_SHADOWS`, `DH_SHADOWS`,
  `DH_SHADOW_NORMAL_BIAS`, `DH_SHADOW_STRENGTH`, `DH_CLOUD_SHADOWS`,
  `DH_OCCLUDE_SUN_EFFECTS`, `DH_SHADOW_DISTANCE`.
  Removidos `SHADOW_TYPE`/`STYLE_SHADOW_TYPE`, a matriz
  `SHADOW_DISTANCE_SLIDER` × `SHADOW_QTY_SLIDER` e `SHADOW_LOCK`.
  `SHADOW_QUALITY` (0..4) e `SHADOW_DIST` são derivados de resolução ×
  distância; valores fora de faixa caem no padrão via `#if` (sem shader
  inválido). `shadowtex*Clear = true` em todos os buffers do mapa.
- **`shaders/lib/shadow_math.glsl`** (novo, pequeno): distorção (`get_shadow_distortion`),
  clip (`get_shadow_clip`) e constantes `SHADOW_Z_SCALE`/`SHADOW_Z_BIAS`
  compartilhados por `shadow.vsh`, `dh_shadow.vsh`, `get_shadow_pos()`,
  volumétricos e GI — mesma álgebra em caster e receptor.
- **`shaders/lib/shadow_frag.glsl`**: usa `SHADOW_FILTER` (0 simples, 1 suave,
  2 pixelado), `SHADOW_BLUR_EFF`, `SHADOW_Z_BIAS`; novo helper
  `shadowBlocklightCoupling()` (vec3/float) usado uma vez em bloco, água, DH
  e entidade. `SHADOW_BLOCKLIGHT_COUPLING 0` devolve a sombra inalterada.
- **Casters**: `common/shadow_vertex.glsl` usa `get_shadow_clip` e marca
  `ENTITY_NO_SHADOW_SMALL` (10216) em `is_noshadow`; `dh_shadow.vsh`
  (world0/world1) usa o mesmo clip e descarta (fora do clip) vértices LOD
  fora de `min(DH_SHADOW_DISTANCE, SHADOW_DISTANCE)`, com `DH_SHADOWS == 0`,
  ou `DH_SHADOW_STRENGTH <= 0` — sem caster no frustum não há sombra LOD.
- **Receptores**: gates `SHADOW_LOCK` → `SHADOW_SNAP_GRID` e
  `SHADOW_TYPE == 1` → `SHADOW_FILTER == 1` em bloco/água/posição;
  acoplamento de luz de bloco aplicado após a leitura da sombra
  (`finalCandleColor`/`candleColor`).
- **`block.properties`**: classe `block.10216` com slabs, stairs, pressure
  plates e carpets vanilla; snow layers seguem via 10215. Slabs continuam
  recebendo sombra; só não se projetam. Purpur/blackstone ficam nas classes
  antigas para não perder a classe de material (`shortcut`: lista vanilla
  explícita porque `block.properties` não tem wildcards; atualizar ao novo
  bloco/versão).
- **`shaders.properties`**: `SCREEN_SHADOWS` reúne as opções; presets
  Potato/Fast/Fancy/Cinematic usam `SHADOW_RESOLUTION`/`SHADOW_DISTANCE`;
  sliders atualizados; `dhShadow.enabled = true` mantido.
- **`lang/pt_BR.lang`, `en_US.lang`, `ja_JP.lang`**: chaves antigas removidas,
  novas opções com `.comment`/`value.*` em paridade nos três idiomas.

## Sombras fantasma de LOD (correção)

- Causa: o passe `dh_shadow` recebe todos os chunks LOD dentro do frustum,
  inclusive os que ficam dentro do render distance vanilla. Ali o LOD é uma
  malha grosseira cobrindo o mesmo chão que o vanilla já sombreia e escrevia
  depth falso no shadow map (manchas/faixas na neve). Além disso,
  `dh_shadow.vsh` jogava vértices fora do alcance para `(2,2,2,1)`, esticando
  triângulos e podendo cobrir o mapa com depth falso ("sombra no vazio").
- Correção em `world0/dh_shadow.vsh/.fsh` e `world1/dh_shadow.vsh/.fsh`:
  - caster só aplica `get_shadow_clip(gl_ModelViewProjectionMatrix * gl_Vertex)`
    (mesma álgebra do receptor); nenhum vértice é reposicionado.
  - `vRelPos` leva a posição relativa à câmera; o fragmento descarta quando
    `DH_SHADOWS == 0`, `DH_SHADOW_STRENGTH <= 0`, distância horizontal `< far`
    (coberto pelo vanilla), ou `> min(DH_SHADOW_DISTANCE, SHADOW_DISTANCE)`.
  - LOD continua projetando sombra quando o shadow map passa do render
    distance vanilla (`SHADOW_DISTANCE > far`), e receptores DH seguem iguais.
  - Sombra LOD visível: antes o padrão 128/128 com render distance 5 chunks
    (`far=80`) deixava só ~16 blocos de faixa forte (fade em 0.75*range) antes
    de sumir. Defaults agora `SHADOW_DISTANCE=256` / `DH_SHADOW_DISTANCE=512`
    e slider de `SHADOW_DISTANCE` até 512 (guarda 32..512): com `far=80` a
    faixa forte vai até 192 no padrão e 384 no máximo, sem afetar o corte
    `dhDist < far` que impede o LOD sobreposto ao vanilla de projetar sombra.

## Validação estática

- `rg` sem sobras de `SHADOW_TYPE`, `STYLE_SHADOW_TYPE`, `SHADOW_LOCK`,
  `SHADOW_QTY_SLIDER`, `SHADOW_DISTANCE_SLIDER`, `SHADOW_SAMPLE_TYPE`.
- `git diff --check` limpo.
- Compilação com `glslangValidator` (pré-processando `#include` locais) de
  `shadow.vsh/.fsh` de world0/world1/world-1/northstar_* e dos receptores
  `gbuffers_terrain`, `gbuffers_water`, `gbuffers_dh_terrain`,
  `gbuffers_dh_water`, `gbuffers_entities`, `composite`, `final`: 34/36 OK.
  `world0/world1 dh_shadow.vsh` falham apenas por `dhMaterialId`, uniform
  injetada pelo Distant Horizons/Iris que o validador isolado não define
  (não é regressão; o restante do arquivo usa o mesmo caminho do original).
- Checagem algébrica: distorção/bias agora vêm de `lib/shadow_math.glsl` para
  caster e receptores; `DH_SHADOW_DISTANCE` é limitado por `shadowDistance`
  no caster LOD.

## Sem teste in-game

- Nada foi testado em jogo (sem instância/Iris aqui): não dá para afirmar
  ausência de artefatos, FPS ou qualidade visual. Verificar em jogo:
  half slabs/stairs/carpets/pressure plates sem auto-sombra e recebendo
  sombra, bordas do alcance LOD, `dhShadow` com chunks descarregados, e
  `SHADOW_BLOCKLIGHT_COUPLING` 0 vs 1 com tochas em sombra.
- `shadowcomp.csh` não foi alterado nem recompilado por este validador.
