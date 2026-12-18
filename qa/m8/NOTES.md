# M8 — Materiais, luz e moods do Nether

Validação estática apenas (compilação com `glslangValidator` sobre os wrappers, checagens de
fórmula e auditoria de propriedades). **Nada aqui foi visto ou medido em jogo.**

| Item do plano | Status |
|---|---|
| N8 Materiais: pulso de lava/magma, sheen de basalto/obsidiana, alma fria | Feito — `NETHER_LAVA_PULSE`, `NETHER_MATERIAL_SHEEN`, IDs `10460..10463` |
| Auditoria de emissivos e `NETHER_LAVA_LIGHT` | Feito — lava/magma/portal entram em `isEmissiveEntity` e `emitterTint`; o tint de mood multiplica o campo, sem soma extra |
| Moods 0–3 com defaults, telas e lang | Feito — `NETHER_MOOD`, `NETHER_MOOD_STRENGTH`, `SCREEN_NETHER_ATMOS` |
| N7 Colunas de fumaça | **Cortado** (P1; orçamento não comprovado sem rodada em jogo) |
| N2 Miragem térmica | Feito — `NETHER_HEAT_SHIMMER`, `NETHER_HEAT_SHIMMER_STRENGTH`, off por `ACCESS_REDUCE_MOTION` |
| Alias `NETHER_EMBER_COLOR_MODE` | Mantido; modo 0 usa a paleta do mood, 1–4 sobrescrevem explicitamente |

## Moods

| Mood | Embers | Glow | Fog tint | Light tint | Densidade | Calor |
|---|---|---|---|---|---|---|
| 0 Cinder Cathedral | (0.90, 0.35, 0.10) | (0.80, 0.25, 0.05) | (1,1,1) | (1,1,1) | 1.00 | 1.00 |
| 1 Soulfrost | (0.22, 0.62, 1.00) | (0.08, 0.32, 0.72) | (0.55, 0.95, 1.35) | (0.68, 1.00, 1.28) | 0.84 | 0.35 |
| 2 Crimson Choir | (1.00, 0.20, 0.14) | (0.78, 0.08, 0.10) | (1.35, 0.60, 0.68) | (1.26, 0.72, 0.84) | 1.12 | 1.15 |
| 3 Warped Veil | (0.20, 0.95, 0.78) | (0.18, 0.48, 0.72) | (0.60, 1.08, 1.18) | (0.74, 1.08, 1.16) | 0.95 | 0.70 |

Todos os parâmetros passam por `mix(padrão, valor_do_mood, NETHER_MOOD_STRENGTH)` no ponto de uso
(ou no `#define` de paleta); `NETHER_MOOD_STRENGTH = 0` devolve a paleta fixa. O mood não duplica
funções de céu/névoa: `ydNetherOpenSky`, `ydNetherRoofSky`, `ydNetherFogFactor` e `ydMediumHeat`
são os mesmos; só as macro de paleta e multiplicadores mudam.

`NETHER_EMBER_COLOR_MODE` tem precedência sobre a paleta de brasas: 0 (padrão) usa o mood; 1–4 são
as sobrescritas explícitas antigas. Configurações antigas que dependiam da paleta padrão do mood 0
continuam iguais; trocar de mood com modo 1–4 não muda a paleta sobrescrita.

## N8 — Materiais

- **Pulso de lava/magma**: `lavaPulse = mix(0.85, 1.15, ydSlowNoise(t*0.055, 2.3))`, multiplicado em
  lava vanilla e magma; no DH o pulso entra sobre o grão de lava reconhecido. Desligado por
  `NETHER_LAVA_PULSE=0` ou `ACCESS_REDUCE_MOTION=1` (volta a 1.0).
- **Sheen**: basalto/blackstone ganham um Fresnel frio azulado (`vec3(0.42,0.55,0.78)*fres*0.08`);
  obsidiana, `vec3(0.46,0.36,0.86)*fres*0.11`; soul soil puxa o albedo e ganha rim azul;
  netherrack recebe um leve ajuste morno. Só em `GBUFFER_TERRAIN`, com `NETHER_MATERIAL_SHEEN=1`.
- **Alma fria**: já vinha do tint `ENTITY_E_SOUL`/`ENTITY_E_VOID`; o mood multiplica o campo por
  `NETHER_LIGHT_TINT` sem segunda luz. Lava/magma/portal foram adicionados a `isEmissiveEntity`
  (`ENTITY_LAVA=10098`, `ENTITY_PORTAL=10099`, `ENTITY_NETHER_MAGMA=10463`), corrigindo a perda de
  emissão após separar os IDs de lava de `10090`.
- **Tint de `NETHER_LAVA_LIGHT`**: não houve mudança na constante de 0.75; o mood só tinge o campo.
  Nenhuma luz colorida nova foi criada para os IDs de material.

## N2 — Miragem térmica

No `composite`, só em `NETHER`, `NETHER_HEAT_SHIMMER=1`, `YDREAM_QUALITY >= 2` e
`ACCESS_REDUCE_MOTION=0`: lê `depthtex0`, aplica um deslocamento UV de até `0.009 *
NETHER_HEAT_SHIMMER_STRENGTH` na cena opaca (não céu/UI), mascarado por calor visível no mip 4 do
`colortex1` e reduzido acima de 40–84 blocos de altitude. O ruído é `ydNoise3` em células
44×28, com `frameTimeCounter*1.15`. Padrão 0.30; o comentário da opção avisa de conforto.

## Limites conhecidos

- **N7 cortado.** Sem rodada em jogo não há como provar o orçamento do godray colorido; o plano
  manda cortar P1 nesse caso. As opções `NETHER_GODRAYS`/`NETHER_GODRAY_STRENGTH` não foram criadas.
- **N8 no Voxy**: o Voxy não entrega ID de bloco; lava do Voxy fica de fora do pulso e os sheens
  são só de terreno vanilla. O DH recebe o pulso de lava reconhecido por cor, não os sheens.
- O pulso de lava muda a emissão (e, com o campo de luz, o brilho refletido), mas não a luz da
  `NETHER_LAVA_LIGHT` base: é intencional para não piscar iluminação de sala inteira.
- O mood não muda a direção da luz, apenas cores/tints/força.
- O shimmer lê `colortex1` e `depthtex0` no início do `composite`; depende de a cena já estar
  resolvida, como o resto da passada.
