# /goal — Refazer o sistema de sombras da yDream

## Objetivo

Reconstruir o sistema de sombras da shader (shadow pass, shadow map, recepção
em terrain/DH/Voxy/entidades/água e opções do jogador) para caber numa única
seção de configuração, com qualidade ajustável pelo jogador, sem sombras
fantasma de LOD do Distant Horizons, sem auto-sombreamento de half slab,
mais rápido que hoje, mantendo sombras de LOD funcionais e com uma opção nova
que faz a sombra conversar com o sistema de iluminação de blocos.

## Diagnóstico atual (pontos de código)

- Opções espalhadas em `shaders/lib/config.glsl` (~linhas 89, 158, 176, 284-346,
  681, 1726-1731, 1895-2020): `SHADOW_TYPE` (com estilos que reescrevem em
  `STYLE_SHADOW_TYPE`), `PIXELATED_SHADOW_SCALE`, `SHADOW_BLUR`,
  `COLORED_SHADOW`, `DH_SHADOWS`, `DH_SHADOW_NORMAL_BIAS`,
  `DH_SHADOW_STRENGTH`, `DH_CLOUD_SHADOWS`, `DH_SHADOW_DISTANCE` (slider de
  16..2048), `NIGHT_SHADOWS`, `PLAYER_SHADOW_FLOOR`, `PLAYER_EF_BIAS`,
  `SHADOW_DISTANCE_SLIDER`, `SHADOW_QTY_SLIDER`, `SHADOW_LOCK`, matriz
  3×3 de `shadowDistance`/`shadowMapResolution`/`SHADOW_FIX_FACTOR`/`SHADOW_DIST`.
- Passes: `shaders/shadow.vsh/.fsh`, `shaders/world0/{shadow,dh_shadow}.vsh/.fsh`
  e equivalentes nos demais mundos/dimensões, `shaders/shadowcomp.csh`,
  `shaders/common/shadow_vertex.glsl`, `shaders/common/shadow_fragment.glsl`,
  `shaders/lib/shadow_vertex.glsl`, `shaders/lib/shadow_frag.glsl`,
  `shaders/src/shadow_src_vertex.glsl`.
- Receptor: `shaders/lib/shadow_frag.glsl` + `get_shadow_pos()` em
  `shaders/lib/shadow_vertex.glsl`; leitura do shadow map em
  `common/solid_blocks_fragment.glsl`, `water_blocks_fragment.glsl`,
  `solid_dh_blocks_fragment.glsl`, `composite_fragment.glsl`,
  `composite2_fragment.glsl`, `final_fragment.glsl`,
  `volumetric_light.glsl`.
- Half slab: `common/shadow_vertex.glsl` já marca `is_noshadow` para
  `ENTITY_SNOW_LAYER` e `ENTITY_NO_SHADOW_FIRE`, mas não para slabs/meias
  placas; nenhuma entidade de slab está em `lib/config.glsl` (só
  `ENTITY_SNOW_LAYER 10215.0`). A sombra da própria face recebe a si mesma.
- LOD fantasma: `world0/dh_shadow.vsh` usa `gl_ModelViewProjectionMatrix`
  com `SHADOW_DIST` e `clipPos.z *= 0.2`; `shadowtex*Clear = true` em
  `config.glsl`; `SUN_OCCLUSION` está 0; `DH_SHADOW_NORMAL_BIAS` é aplicado
  só no receptor DH. Cobertura do shadow map (75/105/255) é menor que o
  alcance do DH, então LOD fora do frustum/sem caster correspondente gera
  sombra sem objeto, e chunks LOD descarregados deixam depth stale.
- Ligação sombra ↔ luz de bloco hoje é indireta: `COLORED_SHADOW`,
  `YDREAM_VOXEL_LIGHT` (voxelização no shadow pass em
  `common/shadow_vertex.glsl`), `YDREAM_RSM_GI`, `lib/gi_light.glsl`,
  `lib/screen_light.glsl`, `lib/voxel_*.glsl`. Não existe opção única que
  exponha essa interação ao jogador.

## Requisitos

1. **Um único lugar de configuração**
   - Novo bloco "Sombras" em `shaders/lib/config.glsl`, com todos os
     parâmetros de sombra juntos (qualidade, distância, resolução, bias,
     blur, LOD/DH, cloud shadows, player, RSM/GI, ligação com luz de bloco).
   - Substituir a matriz 3×3 `SHADOW_DISTANCE_SLIDER` × `SHADOW_QTY_SLIDER`
     e `SHADOW_LOCK` por presets/da slider de qualidade legíveis e mais
     contínuos, ou manter compatibilidade via mapeamento interno sem expor
     pares confusos. Remover `SHADOW_TYPE`/estilos `STYLE_SHADOW_TYPE` se
     eles só trocam preset de qualidade.
   - Comentários `option.*.comment` no `pt_BR.lang` (e manter `en_US` em
     paridade) para toda opção nova/renomeada.
   - `shaders.properties` (gates `program.*/shadow`, `shadow.culling`,
     `dhShadow`, `shadowPlayer`) coerente com as novas opções.

2. **Qualidade de sombra ajustável pelo jogador**
   - Pelo menos: resolução do shadow map, distância, filtro/blur, bias,
     e um preset de qualidade que derive desses valores.
   - Mudar qualidade não pode quebrar gate de RSM/voxel/cloud shadows; opções
     inválidas devem cair em combinação segura (assert/guard por `#if`).

3. **Sem sombras fantasma de LOD / DH**
   - Garantir que todo texel do shadow map seja limpo ou coberto por caster
     real; nada de depth stale de frame/câmera/LOD anterior.
   - LOD que não está carregado/sucedido a caster não pode projetar sombra;
     sombra de LOD só existe quando existe geometria DH correspondente no
     mesmo espaço/projeção do mapa (revisar `dh_shadow.vsh/.fsh`, distorção,
     `clipPos.z *= 0.2` e `DH_SHADOW_STRENGTH`/`DH_CLOUD_SHADOWS`).
   - Alinhar alcance do mapa × `DH_SHADOW_DISTANCE` e a oclusão solar para
     que o tempo de vida da sombra DH corresponda ao frustum do shadow map.

4. **Half slab sem auto-sombreamento**
   - Adicionar a classe/entidade de slabs e meias placas à lista de
     `is_noshadow` no `common/shadow_vertex.glsl` (via `block.properties` +
     `lib/config.glsl`), mantendo-as RECEBENDO sombra normalmente.
   - Conferir também escadas, tapetes, pressure plates e snow layers pelo
     mesmo mecanismo, sem listar bloco por bloco além do que o
     `block.properties` já classifica.

5. **Desempenho**
   - Reduzir custo do shadow pass (resolução/distância proporcionais ao
     preset; evitar trabalho por vértice/quad redundante; cortar ramos mortos
     quando `NO_SHADOWS`/RSM desligado).
   - Evitar sampler/consulta redundante do shadow map no receptor (ex.:
     bloco/DH/água compartilharem função de consulta com bias consistentes).
   - Sem promessas de FPS medido (não há testes in-game); justificar ganho
     por construção no código.

6. **Sombras de LOD continuam funcionando**
   - `DH_SHADOWS`, `dhShadow.enabled`, `dh_shadow.vsh/.fsh` e receptores
     `solid_dh_blocks_fragment.glsl`/`solid_dh_water_fragment.glsl` devem
     continuar recebendo e projetando sombra (vanilla sobre DH e DH sobre DH).
   - `DH_SHADOW_STRENGTH`, `DH_SHADOW_NORMAL_BIAS`, `DH_CLOUD_SHADOWS`,
     `DH_OCCLUDE_SUN_EFFECTS` preservados/expostos na seção única.

7. **Opção: sombra ↔ iluminação de blocos**
   - Nova opção (ex.: `SHADOW_BLOCKLIGHT_COUPLING` ou nome melhor) que
     conecta a visibilidade da sombra solar com a iluminação de blocos:
     áreas sombreadas não podem ser "furadas" pela luz de bloco; luz de
     bloco/emissores podem modular a sombra (cor/intensidade) usando os
     buffers já existentes (`COLORED_SHADOW`, `YDREAM_VOXEL_LIGHT`,
     `YDREAM_RSM_GI`, `gi_light`/`screen_light`/`voxel_*`), sem criar pass
     novo.
   - Deve ser desligável; com 0 o comportamento atual (ou o pós-refatoração)
     permanece.
   - Descrever no `pt_BR.lang`/`en_US.lang` e conectar nos pontos de sombra
     (bloco, água, DH, entidade) de forma única, não duplicada.

## Restrições

- Seguir `AGENTS.md`: menor mudança completa, reutilizar helpers existentes,
  sem abstração/boilerplate, comentar só o porquê, manter tratamento de erro
  e validação.
- Não criar dependência externa.
- Não adicionar pass novo de render se os buffers atuais (shadow, colortex,
  voxel, RSM) puderem fazer o trabalho.
- Não remover funcionalidades existentes sem substituto (água sem sombra
  opaca, vegetação transmitindo luz, neve sem auto-sombra, player EPIC FIGHT,
  nether/end/northstar).
- Sem testes in-game; toda verificação é estática (ver abaixo).

## Critérios de aceite

1. Existe uma única seção de sombras em `config.glsl`; nenhuma opção de
   sombra antiga continua espalhada fora dela.
2. Toda opção nova/alterada tem `option.*.comment` em `pt_BR.lang` e
   `en_US.lang`; chaves sem órfão.
3. Slabs/half slabs não projetam sombra em si mesmos (marcados
   `is_noshadow`), mas recebem sombra.
4. Shadow map não tem texel sem clear/cobertura; LOD sem geometria não gera
   sombra; `dh_shadow` e receptor DH continuam funcionando.
5. Existe opção funcional e desligável de acoplamento sombra ↔ luz de bloco,
   aplicada nos receptores compartilhados.
6. Cada mundo/dimensão com `shadow.enabled` continua compilando
   (`world0`, `world1`, `world-1`, `northstar_*`).
7. `glslangValidator` passa em shadow stages e nos fragment shaders alterados;
   `git diff --check` limpo.

## Verificação (estática, sem in-game)

- `glslangValidator` (ou validador disponível no repo/CI) nos estágios
  `shadow.vsh/.fsh`, `dh_shadow.vsh/.fsh`, `shadowcomp.csh` de todos os
  mundos e nos receptores alterados.
- `grep`/checagem por script dos ids de `block.properties` × `config.glsl`
  × `is_noshadow`.
- Checagem algébrica de `get_shadow_pos()` × `shadow.vsh` × `dh_shadow.vsh`
  (mesma distorção/bias/alcance).
- `git diff --check` e revisão de chaves de `lang/*.lang` contra
  `config.glsl`.
- Se houver script de autocheck em `qa/`, rodar o relevante.

## Entrega

- Código + `pt_BR.lang`/`en_US.lang` atualizados.
- Nota curta em `qa/<milestone>/NOTES.md` (ou novo `qa/sombras/NOTES.md`)
  com o que mudou, o que foi validado estaticamente e o que ficou sem
  verificação in-game.
