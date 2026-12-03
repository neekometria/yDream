# M5 — Fundação: framework de atmosfera mítica

| Item do plano | Status |
|---|---|
| `lib/mythic_common.glsl` | Parcial: só o mapeamento de mood (`YD_MOOD`); fases lentas e noise compartilhado entram com as camadas que os usam (senão é código morto) |
| `lib/nether_atmosphere.glsl` | Feito — contrato + extinção do meio + névoa de calor |
| `lib/end_sky.glsl` | Feito — `ydSkyBase` (gradiente do céu) |
| Contrato (duas dimensões) | Nether: 3/3. End: `ydSkyBase` + `ydSkyFogColor`; `ydMediumExtinction` só quando o End tiver meio (E1/M11) |
| `END_MOOD` / `NETHER_MOOD` | Feito, valor `[0]` (mood compat); moods 1+ entram em M8/M12 |
| Telas | `SCREEN_END` e `SCREEN_NETHER_ATMOS` já existiam; os moods entram no topo de cada uma |
| Debug views | Não foi preciso |

## O que mudou

Toda cor de céu/névoa das duas dimensões passa a sair de uma função só por dimensão:

- Nether: `ydSkyFogColor` = `netherFog(fogColor)`, `ydSkyBase` idem, `ydMediumExtinction` = `0.004` (termo de calor). `netherHeatFog` mudou de `nether_fog.glsl` para `nether_atmosphere.glsl` e consome a extinção. Terreno vanilla, DH, Voxy e o céu chamam o contrato em vez de repetir a expressão.
- End: `ydSkyFogColor` = `END_SKY_ZENITH` (`color_utils_end.glsl`), `ydSkyBase` = `endSkyGradient` (`end_sky.glsl`). O `finalcolor_dh` do End deixou de repetir a constante e passou a chamar o contrato (o TU `dh_terrain` do End agora inclui `color_utils_end`).

Nenhum valor muda no mood 0: as funções devolvem exatamente as expressões anteriores. Sem buffer, imagem 3D ou passe novo.

## Limites conhecidos

- O End não tem meio físico ainda: a névoa do `finalcolor` usa a cor do zênite e não varia com a direção, porque esse estágio não recebe o raio da câmera (`shortcut` anotado em `color_utils_end.glsl`). O valor é o mesmo da v0.6, então não há mudança visual; a igualdade literal com o céu entra com a névoa do E1 (M11).
- Paridade do Nether é por construção (mesma função nos três caminhos). No End, céu e névoa compartilham o *palette*, mas o céu ainda tem o tint de altitude aplicado no `prepare` — a igualdade literal fica para o M11, quando a névoa do End existir.

## Falta a rodada em jogo

- A/B do mood 0 contra a v0.6 (esperado: imperceptível).
- Borda do DH no Nether e no End com `DH_TERRAIN_NORMALS` ligado.
- Custo no High (gasto declarado ≤ 0,5 ms; aqui não há trabalho novo por pixel, só chamadas que o compilador inlina).