# M13 — QA e performance do End

Validação estática e de fórmula apenas. **Sem rodada em jogo**: p95, A/B, compatibilidade visual
e mods ficam para o jogador.

| Tarefa do plano | Status |
|---|---|
| Matriz parcial (linhas 1–5, 7, 11–15, 18) | Parcial — compilação estática do End, Northstar e DH/Voxy; sem rodada visual/mod |
| Perfis 0, 2, 3 e 5 | Checagem de branch/compilação por tier; **sem números de ms** |
| DH/Voxy e Northstar | Estático — wrappers do End compilam com stubs; Northstar não foi tocado |
| Aplicar cortes P1/P2 se o High estourar | Sem corte feito porque não houve medição; lista abaixo é o plano de corte |

## Matriz estática que rodou

| Verificação | Resultado |
|---|---|
| `world1` prepare/composite/gbuffers com `END_MOOD` 0/1/2, `END_CORE` 0/1, `END_DOMAIN` 0/1 | Compila |
| `world1` e `world-1` DH (`dh_terrain`, `dh_water`, vsh/fsh) | Compila com stubs de `dhMaterialId`/`DH_BLOCK_*` |
| `world1/voxy_*` com `VOXY_WATER` | Compila com stubs de `VoxyFragmentParameters` |
| Northstar | Sem alteração; continua com a direção antiga `(0, 0.8944, 0.4472)` no Nether/Northstar e `END_CORE_DIR` só no End |
| Acessibilidade | `ACCESS_REDUCE_MOTION` corta pulso do Olho, fendas, poeira, eco, shimmer e pulso de lava; todos os pulsos ≤ ~0.1 Hz |
| Orçamento por fórmula | Sem buffer/imagem/passe novo; `prepare` do End tem custo variável por tier (ver M11) |

## Por tier (YDREAM_QUALITY)

| Tier | Olho | Véus (≥2) | Fendas/poeira (≥3) | Gloss (≥3) |
|---|---|---|---|---|
| 0–1 | simplificado (1 `ydNoise3`) | não | não | não |
| 2 | 1 `ydNoise3` (caminho `<3`) | escala 0.55 | não | não |
| 3 (High) | 1 `ydEndFbm` (2 `ydNoise3`) + 1 `ydNoise3` | completa | sim | sim |
| 4 | igual a 3 | +1 `ydNoise3` | sim | sim |
| 5 (Showcase) | igual a 3 | igual a 4 | sim | sim (`SHOWCASE_MODE`) |

## Cortes se a rodada em jogo estourar o High

Ordem já prevista no plano (§12.4), adaptada ao que existe:
1. `END_ECHO` e camadas P2 já estão default off (`END_ECHO=0`).
2. Shimmer térmico do Nether (N2) é P1 e já desligável; no End não há shimmer.
3. Véus/fendas são P0/P1; antes de cortar, baixar `YDREAM_QUALITY >= 4` do extra de véus.
4. `END_DOMAIN` pode ser desligado sem tocar no resto.
5. Fendas (E4) e poeira (E5) são `#if` e podem ir para `YDREAM_QUALITY >= 4` se o High estourar.

Nada foi cortado por falta de medição; a lista fica registrada para a rodada.

## O que falta na rodada em jogo

1. Robustez (1.21.1 NeoForge + Iris 1.8.1+, Iris recente, Additions presente/ausente, 1.21.x/26.x).
2. Cenas do End em `qa/m0`: centro, ilha externa, abaixo de Y=0, alto; perfis 0/2/3/5; p95 vs.
   Overworld dia (+5%).
3. DH/Voxy no End (terreno e água) na borda do LOD.
4. Northstar (Moon/Mars/Mercury/Venus/Orbit) para regressão.
5. Moods 0–2 com 3 color styles e A/B; acessibilidade com FOV alto/baixo e reduce motion.
6. Capturas antes/depois.
