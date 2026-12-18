# M15 — Release v0.7

Validação estática e de fórmula apenas. **Não houve rodada em jogo** (cliente não iniciado): a
matriz completa, o orçamento medido, as capturas e o teste de Additions real são pendências do
jogador. O plano e o README foram atualizados para dizer "shipped" no roadmap, mas o release só
deve ser publicado depois dessa rodada.

| Checklist do plano | Status |
|---|---|
| Matriz de QA completa (§16) | **Pendente** — ver `qa/m9`, `qa/m13`, `qa/m14` |
| Orçamento de performance em todas as cenas P0 | **Pendente** — nenhuma medição de frame time/p95; só estimativa de chamadas por fórmula |
| Acessibilidade revisada | Feito no código/estática — `ACCESS_REDUCE_MOTION`, `SCREEN_ACCESSIBILITY`, pulsos lentos, eco/sigilos default off |
| Release notes, screenshots e README final | Release notes: `qa/m15/RELEASE_NOTES.md`; README atualizado; screenshots **pendentes** |
| Tag e artefato; rollback documentado | Tag/artefato automáticos no push a `main`, mas o workflow ainda gera `v0.6.x` e precisa de ajuste para `v0.7.x`; rollback para v0.6.2 documentado nas release notes |
| Additions anunciado como opcional | Feito no README e nas notas |

## O que fechou na v0.7 (estático)

- **Fundação** (M5): contrato de céu/névoa por dimensão, moods 0–N, telas.
- **Nether** (M6–M8): névoa de duas camadas, respiração, 3 camadas de partículas, 2 modos de céu,
  wisps de alma, sigilos P2, pulso de lava/magma, sheen, shimmer térmico, 4 moods, `NETHER_CLOSED`.
- **End** (M10–M12): Maré de Éter, Horizonte Abissal, Olho v2, Véus, Fendas, Poeira, Eco P2,
  materiais/gloss, portais ecoantes, domínio, 3 moods.
- **Integração** (M14): telas, lang en/pt/ja, `realtime.properties` 58, precedência de cor, README.
- **Bugs pré-existentes corrigidos no caminho**: `#ifdef A || defined B` inválido em composites;
  `textureLod` em GLSL 120; névoa do End chamando a função do Nether nos `gbuffers` do End; `END_CORE`
  sem efeito; `END_CORE_SCREEN_CENTER` morto; emissão de lava/portal/magma perdida na separação
  de IDs.

## Correções pós-v0.7 (DH, água, reflexos e nuvens — estáticas)

Plano completo em `PLANO_DH_AGUA_REFLEXO.md` (P0–P3) e `PLANO_SEGUNDA_CAMADA_NUVENS.md`.

- **P0 (commit `b936bbf`):** contrato de `dhDepthTex0`/`dhDepthTex1` com guarda de `0.0` nos
  composites, refração DH + fallback de `destinationDepth`, terreno DH não tratado como céu no
  `deferred`, dono único da fog subaquática (`finalcolor_dh` vs `composite`) e guardas de
  `dhRenderDistance == 0` na fog e no crossfade.
- **P1 (SSR):** projeção de vista devolve `clip.w` e aborta raio atrás da câmera; alcance até 256
  blocos sob DH; espessura acompanha o passo; refino binário valida tela/câmera e recalcula `hit`
  com `edgeFade` nas bordas.
- **P1 (reflexos/config):** passos de SSR crescem monotonicamente (Beautiful < Cinematic) com os
  5 níveis de `WATER_REFLECTION_QUALITY` (12–28, +4 no Cinematic); `cristal_shader` usa
  `1.0 - hitValid` no brilho solar; nuvens no reflexo da água DH só acima d'água; clamp de cor em
  `DH_WATER_F`/`DH_BLOCK`.
- **P1 (terreno DH):** Night Vision separada da luz de lava; ruído sintético usa só a máscara de
  altitude (sem `rainStrength`); escurecimento/rainFog ponderados por `rainStrength`; sombra DH
  multiplica o fade crepuscular em vez de sobrescrever.
- **P2 (paridade Vanilla ↔ DH na água):** água DH com glow solar/lunar, escurecimento noturno, SSS
  nas cristas, nuvens na janela de Snell e mesma fórmula de Fresnel; `sun_reflection` do DH alinhado
  (`dayNightMix` + `astroFade`); `fragposition` usa a posição pós-deslocamento de 0.125;
  `windowHasTerrain` prioriza `dhDepthTex1`; caustics restritos a geometria opaca no alvo vanilla.
- **P2 (dimensões desconhecidas):** adicionados `shaders/dh_terrain.vsh/fsh` e
  `shaders/dh_water.vsh/fsh` na raiz com `UNKNOWN_DIM`.
- **P3 (limpeza):** removidos `dh_water_cloud_coverage` + include morto de `cloud_noise`; removidas
  opções órfãs `WATER_FOAM`, `DH_SHADOW_REACH` e `DH_SHADOW_SOFTNESS` (config, menu, sliders, lang);
  removida `texture.dh_terrain.colortex7`; apagados `deferred5.*`, `composite6.*` (raiz + dimensões)
  e `common/reflection_fragment.glsl`, com as linhas `program.*` correspondentes.
- **Nuvens (camada superior):** fase 1 (camada superior opcional em Alta+), fase 2 (consistência de
  sombra, água e horizonte), fase 3 (acabamento/performance) e interior opaco sem horizonte visível.
- **Fix de compilação:** `gaux2` redeclarado no bloco de nuvens de `solid_dh_water_fragment.glsl`
  (o include `volumetric_clouds.glsl` voltou a usá-lo após a remoção da função morta).

Validação: apenas estática (`git diff --check`, balanceamento de sintaxe/referências); a rodada em
jogo com Iris + DH segue pendente para fechar o checklist do plano.

## Cortes documentados

- N7 (colunas de fumaça) — P1, sem orçamento comprovado.
- N9 (tempestade de brasas) — P2, depois do release.
- DH Textures — sem integração suportada pelo Iris atual.
- Voxy dedicado/perfis de Voxy — P2/opcional, não implementado.
- Poeira E5 sem parallax de translação (só direção de céu).
- `END_CORE_SCREEN_CENTER` removida.
- Profiles nomeados de mood — não adicionados (opcional).
- Voxy lava IDs/pulso de material — Voxy não entrega ID de bloco.

## Validação estática que rodou

| Verificação | Resultado |
|---|---|
| `glslangValidator` flat em 875 programas (world0/world1/world-1/Northstar) | 745 OK / 130 falhas; **0 novas** vs. baseline 725/150; 20 pré-existentes corrigidas |
| DH (`world0/1/-1`, `dh_terrain`/`dh_water`, vsh/fsh) | OK com stubs de `dhMaterialId`/`DH_BLOCK_*` |
| Voxy (`world0/1/-1`, opacos/translúcidos) | OK com stubs de `VoxyFragmentParameters`/uniformes |
| Matriz de opções | moods Nether 0–3, End 0–2, qualidade 0/2/3/5, toggles de camada, `END_CORE` 0/1, `END_DOMAIN` 0/1, `ACCESS_REDUCE_MOTION`, `END_ECHO`, shimmer/pulso/sheen, `NETHER_SKY_MODE`, `NETHER_CLOSED`, color styles 0/2/3/99 → compilam |
| `realtime.properties` | 58 entradas; nenhuma em `#if`, tipos batem |
| `shaders.properties`/lang | sem órfã nova; 103 chaves novas em cada idioma; nenhuma duplicata |
| `git diff --check` | limpo |

## Rollback

O release é automático no push a `main` (`.github/workflows/build.yml`), mas a linha `TAG="v0.6.${NEXT_BUILD}"` ainda é do ciclo v0.6 e precisa virar `v0.7.${NEXT_BUILD}` antes de publicar. Para voltar à v0.6, basta
instalar o artefato `yDream-v0.6.2.zip` (último tag v0.6) e reverter o commit da v0.7; como a v0.7
não migra configs em shader, as opções antigas voltam a valer com os valores padrão (paletas antigas
redefinidas).

## Falta antes de publicar

1. Rodada de QA em jogo (matriz §16 resumida em `qa/m9`, `qa/m13`, `qa/m14`).
2. Medir p95 nas cenas P0 e anotar em `qa/m9`/`qa/m13`; cortar conforme a lista se estourar o High.
3. Capturas antes/depois para o release.
4. Confirmar Additions com o mod instalado (log do `realtime.properties`) e sem o mod.
