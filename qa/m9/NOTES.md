# M9 — QA e performance do Nether

Validação estática apenas: compilação de todos os wrappers com `glslangValidator` (flat, com
stubs para globais externas do Iris/voxel), contagem de chamadas por camada e revisão de fórmula.
**Não houve rodada em jogo**: compilação real, FPS/p95, estética e telas ficam para a rodada de QA.

| Tarefa do plano | Status |
|---|---|
| Matriz parcial (linhas 1–5, 8, 9, 11–14) | Parcial — compilação estática do Nether; sem rodada visual/mod |
| Perfis 0, 2, 3 e 5; p95 | **Pendente** — só checagem de branch/compilação por tier; sem números de ms |
| DH, Voxy, BetterNether/BetterEnd | Estático — DH/Voxy compilam com stubs; propriedades revisadas; sem rodada em jogo |
| Aplicar cortes se algum tier estourar | Feito por orçamento de fórmula (ver cortes) |

## Matriz estática que rodou

| Verificação | Resultado |
|---|---|
| Compilação flat dos 875 programas listados na árvore (world0, world1, world-1, Northstar) | 745 OK / 130 falhas pré-existentes; **zero falhas novas** vs. baseline `725 OK / 150 falhas`; 20 programas deixaram de falhar (principalmente `world1/*` e `composite` dos mundos, por causa de `#ifdef` inválido e da névoa do End chamando a função do Nether) |
| Nether `prepare`/`composite`/`gbuffers` com moods 0–3, `NETHER_SKY_MODE` 0/1/2, `NETHER_CLOSED` 0/1, qualidade 0/2/5, shimmer off, reduce motion | Compila; `NETHER_CLOSED` corta o bloco de céu/partículas |
| DH Nether (`dh_terrain`, `dh_water`, vsh/fsh) | Compila com stubs de `dhMaterialId`/`DH_BLOCK_*` |
| Voxy Nether (`world-1/voxy_opaque.glsl`, `world-1/voxy_translucent.glsl`) | Compila com stubs de `VoxyFragmentParameters` e uniformes |
| Grades de qualidade | `NETHER_EMBERS` ativo só `YDREAM_QUALITY >= 2`; `NETHER_ASH` e `NETHER_SOUL_WISPS` só `>= 3`; shimmer com `NETHER_HEAT_SHIMMER && >= 2 && !ACCESS_REDUCE_MOTION` |
| Orçamento por fórmula | Sem passe, buffer ou imagem nova; no Nether o custo novo por pixel vem de `ydNetherBreath` (2 noise), partículas (1 `ydNetherParticleLayer` = 1 hash por camada, mais `ydNoise3` só no vento `ydNetherWind`), shimmer (3 `ydNoise3` na cena opaca) e pulso (1 `ydSlowNoise`) |

## Falhas pré-existentes (não são regressão desta fase)

O baseline já tinha 150 falhas de ambiente no `glslangValidator` por símbolos exclusivos do Iris
ou de ferramentas externas: `get_cloud`, `isnan`, `int maxStars` (float→int), `MC_RENDER_STAGE_*`,
`TRANSITION_DH_*`, `dhMaterialId`, `gl_VertexID`, `cameraPosition` em skybasic e `REFLECT_STEPS`.
A contagem caiu para 130 porque 20 programas deixaram de falhar, todos falhas pré-existentes
corrigidas pelo mesmo conjunto de mudanças (não são regressão): `#ifdef A || ...` inválido nos
shaders de `composite`, e a névoa do End chamando `ydNetherFogFactor` no lugar de `ydEndFogFactor`
em `world1/*.vsh`. A comparação completa foi por programa (`/tmp/base_bad_norm.txt` ×
`/tmp/cur_bad_full.txt`), não pelo número final.

## Achados e cortes

- **N7 Colunas de fumaça (P1): cortado.** Não há medição que comprove o orçamento; o plano manda
  cortar P1 nesse caso. Nenhuma opção de godray do Nether foi criada.
- **N9 Tempestade de brasas (P2): cortado** (P2 só depois do release).
- **Tint duplo de lava**: a lava/magma/portal passou a ser emissiva por ID; o campo de luz colorida
  recebe `NETHER_LIGHT_TINT`, não uma segunda soma. A `NETHER_LAVA_LIGHT` continua 0.75.
- **Lava do DH**: o reconhecimento é por cor (o DH não entrega ID de bloco), então concreto laranja
  também recebe o termo emissivo e magma escuro escapa — limite já documentado em M6/M7.
- **Voxy não tem ID de bloco**: pulso e sheen de material do Voxy ficam de fora; a névoa/Voxy
  continua coberta pelo contrato de paridade.
- **Moods 1–3 não mudam a direção da luz**; só paleta, tint, densidade e força do calor.

## O que falta na rodada em jogo

1. Matriz de robustez (1.21.1 NeoForge + Iris 1.8.1+, Iris recente, Additions presente/ausente,
   1.21.x/26.x compile smoke).
2. Cenas do Nether em `qa/m0`: lava low/high, vale de almas, crimson, warped; perfis 0/2/3/5;
   medir p95 e comparar com o Overworld dia (+5%).
3. Borda do DH/Voxy (vale aberto e corredor fechado), BetterNether/BetterEnd e Create.
4. A/B visual do mood 0 e dos moods 1–3 com 3 color styles (default/frio/quente).
5. Capturas antes/depois para o release.
