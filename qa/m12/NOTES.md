# M12 — Materiais, portais e domínio do End

Validação estática e de fórmula apenas. **Sem rodada em jogo**: superfícies, bloom, arena e custo
real ficam para a QA.

| Item do plano | Status |
|---|---|
| E7 Materiais | Feito — end stone/purpur/obsidiana/chorus/end frame no gloss; end rod com emissão reduzida |
| E8 Portais Ecoantes | Feito — `END_PORTAL_BLOOM`, poeira estelar e brilho suave localizados em portal/frame |
| E9 Domínio | Feito — `ydEndDomainAt` como multiplicador radial/vertical; sem segunda atmosfera |
| Auditoria de emissores | Feito — IDs novos em `block.properties` e `config.glsl`; lava/portal/magma no emissivo; nenhuma luz colorida nova |

## IDs e mapeamento (moderno e legado)

| ID | Blocos | Uso |
|---|---|---|
| 10098 | `minecraft:lava`, `flowing_lava` | `ENTITY_LAVA`, emissivo/emitter |
| 10099 | `minecraft:end_portal`, `end_gateway` | `ENTITY_PORTAL`, emissivo/emitter e portal E8 |
| 10450 | end stone, bricks, stairs, slab, wall | `ENTITY_END_STONE` |
| 10451 | purpur block/pillar/stairs/slab | `ENTITY_END_PURPUR` |
| 10452 | obsidian, crying_obsidian | `ENTITY_OBSIDIAN` |
| 10453 | chorus plant/flower | `ENTITY_END_CHORUS` |
| 10454 | end_portal_frame | `ENTITY_END_FRAME` |
| 10460 | basalt/polished/smooth, blackstone family | `ENTITY_NETHER_BASALT` |
| 10461 | soul sand, soul soil | `ENTITY_SOUL_SOIL` |
| 10462 | netherrack | `ENTITY_NETHERRACK` |
| 10463 | magma_block | `ENTITY_NETHER_MAGMA` |

O `block.properties` legado (`#else`) também recebeu os IDs com nomes simples. O `ENTITY_PORTAL`
antigo (`10090`) foi separado de lava/ender rod: `10090` continua `ENTITY_S_EMMISIVE` (end rod,
campfire etc.) e `10097` ficou só `nether_portal`/`ENTITY_E_VOID`. O `10098` novo recebeu lava e o
`10099` portal/teleport End.

## E7 — Materiais

- **Gloss** (`solid_blocks_vertex.glsl`, `THE_END`, `END_MATERIAL_SHEEN=1`): end stone
  `lumaPower 1.5, glossPower 12, glossFactor 1.15`; purpur `1.6 / 48 / 1.45`; obsidiana
  `lumaFactor 1.20, lumaPower -1, glossPower 110, glossFactor 1.30`; chorus `1.15 / 18 / 1.10`;
  end frame `1.8 / 32 / 1.20`. Só com `MATERIAL_GLOSS` (qualidade 3+; o modo PBR tem o seu).
- **Fresnel/shen** no fragmento: obsidiana `mix(vec3(0.55,0.38,0.95), END_CORE_RIM, 0.5) * fres * 0.14`;
  purpur `vec3(0.62,0.32,0.95) * fres * 0.06`; chorus `END_CORE_LINE_COLOR * fres * 0.16`; end stone
  multiplica `vec3(0.98,1.02,1.00)`. O normal usado é `normalize(flatNormal)` e a direção é
  `normalize(-viewPositionNormalized)`.
- **End rod**: `terrainMaterial == ENTITY_S_EMMISIVE` multiplica `emitMask` por `0.70` (só End
  terrain). O limite de radiance do Olho (`END_CORE_RADIANCE_CAP = 1.15`) não se aplica a blocos.
- **Materiais fora do gloss**: block entities/entidades não recebem o Fresnel do terrain; o gloss
  só existe em `GBUFFER_TERRAIN`.

## E8 — Portais Ecoantes

No `solid_blocks_fragment.glsl`, `THE_END && GBUFFER_TERRAIN`, `END_PORTAL_BLOOM=1`: portal
(`ENTITY_PORTAL`) peso 1.0; frame (`ENTITY_END_FRAME`) 0.20. Grade 3D `terrainWorldPos * 2.4` com
subida lenta (`frameTimeCounter * 0.015`), hash por célula, estrela em 14% das células
(`smoothstep(0.86, 0.99)`), pulso `0.70..1.00` em `ydSlowNoise(frameTimeCounter*0.05 + seed*17)`.
Cor `mix(vec3(0.48,0.34,1.0), vec3(0.88,0.96,1.0), seed)`; brilho `0.55` do peso e um fundo fraco
`0.04`. **Não cria luz colorida nova**; o campo voxel de portal já existia (tint de `ENTITY_PORTAL`
em `solid_blocks_vertex.glsl`: `vec3(0.45, 0.30, 1.0)`).

## E9 — Domínio

`ydEndDomainAt(worldPos) = 1 + END_DOMAIN * END_DOMAIN_STRENGTH * 0.55 * radial * vertical`, com
`radial = 1 - smoothstep(radius*0.55, radius, length(xz))` e
`vertical = 1 - smoothstep(96, 224, abs(y-64))`. No centro dá `1.55` (strength 1); o céu multiplica
`1 + (domain-1)*0.22` clampado em 0.18; a densidade de névoa multiplica `mix(1, domain, 0.20)` no
`ydEndFogFactor`. Fora de `END_DOMAIN_RADIUS` o domínio é 1.000. O aura é um multiplicador, não um
céu separado.

## Limites conhecidos

- O pacote não detecta boss/dragão: a arena é a mesma com ou sem o dragão (exigência do plano).
- `END_PORTAL_BLOOM` e `END_MATERIAL_SHEEN` são `#if` de compilação; `END_PORTAL_BLOOM_STRENGTH` é
  uniforme. O bloom em si é o bloom global do compositor; os portais geram semente de brilho, não
  um bloom dedicado.
- O frame tem peso 0.20; o portal `end_gateway` usa o mesmo ID do portal. Não há distinção de
  piscina/frame além desses IDs.
- Em qualidade < 3 o `MATERIAL_GLOSS` não existe, então o gloss (parte do E7) não aparece; o
  Fresnel/E9 e a poeira de portal são independentes de tier. Com PBR ativo (`PBR_MODE > 0`), o
  `PBR_ACTIVE` tem precedência sobre `MATERIAL_GLOSS` no terreno, então o gloss material do End
  não roda; Fresnel e poeira de portal continuam (o respaldo do PBR no End não define a luz direta
  do Overworld, então é um caso a olhar na rodada em jogo se o usuário ligar PBR no End).
- A poeira do portal é procedural no fragmento do bloco; não há partícula de tela ou buffer
  auxiliar, então ela não cobre o frame além da face do bloco.
- Custo: a poeira é 1 hash + 1 `ydSlowNoise` por fragmento de portal/frame; o domínio é 1 length +
  2 smoothstep no `prepare` e no `ydEndFogFactor` (por vértice/fragmento conforme o caminho).

## Falta a rodada em jogo

- Arena com e sem dragão; portal aceso, frame parcial, gateway.
- End stone/purpur/obsidiana/chorus/end rod em High e Showcase, com e sem PBR.
- Domínio perto do centro × ilha externa; A/B com `END_DOMAIN=0`.
- Custo dos materiais/portal no High.
