# M10 — Meio e vazio do End

Validação estática e de fórmula apenas. **Sem rodada em jogo**: compilação real, custo, A/B e
observação de altitude ficam para a QA do jogador.

| Item do plano | Status |
|---|---|
| E1 Maré de Éter | Feito — `ydEndMistDensity`, `END_MIST_DENSITY`, `END_MIST_HEIGHT` |
| E6 Horizonte Abissal | Feito — `ydEndAbyssFactor`, `END_ABYSS_START`, `END_ABYSS_DEPTH` |
| Paridade terreno/DH/Voxy | Feito — mesmo `ydEndFogFactor` e `ydSkyFogColorAt` nos quatro caminhos |
| Mood 0 reproduzindo o End atual | Feito no plano Y=64; em altitude muda por causa do E1 (ver ressalvas) |
| Custo | Estimativa por fórmula: `ydEndFogFactor` tem dois `pow` e dois `smoothstep` por vértice/fragmento; `ydEndDomainAt` tem 1 `length` e 2 `smoothstep` |

## Fórmulas

```
mist(y)   = mix(1.0, 0.12, smoothstep(END_MIST_HEIGHT - 96, END_MIST_HEIGHT, y)) * END_MIST_DENSITY
abyss(y)  = smoothstep(END_ABYSS_START - depth, END_ABYSS_START, y)
depth     = max(END_ABYSS_DEPTH * mix(1, END_MOOD_ABYSS_MULT, END_MOOD_STRENGTH), 1)
density   = mist(y) * mix(1, clamp(domain, 1, 2), 0.20)
fogFactor = mix(1, 1 - (1 - pow(d, 1.6))^density, abyss(y))
```

Com os padrões (`END_MIST_HEIGHT=160`, `END_ABYSS_START=0`, `END_ABYSS_DEPTH=64`, densidade 1,
`domain=1`):

| Y | mist | fator em 50% do alcance | 90% | 100% |
|---|---|---|---|---|
| 0 | 1.00 | 0.330 | 0.845 | 1.00 |
| 32 | 1.00 | 0.330 | 0.845 | 1.00 |
| 64 | 1.00 | 0.330 | 0.845 | 1.00 |
| 96 | 0.772 | 0.266 | 0.763 | 1.00 |
| 160 | 0.120 | 0.047 | 0.200 | 1.00 |
| 256 | 0.120 | 0.047 | 0.200 | 1.00 |

Abaixo de Y=0 o fator vai a 1 e o alvo da névoa é multiplicado por `abyss(y)`, que é 0 em
Y=-64; o horizonte escurece progressivamente entre 0 e -64 em vez de cortar o quadro de uma vez.

## Paridade

| Caminho | Onde | Altura | Direção/alvo |
|---|---|---|---|
| Terreno vanilla | `src/fog_vertex.glsl`, `src/finalcolor.glsl` | `dimensionFogY` += `cameraPosition.y` | `ydEndWorldPos - cameraPosition` |
| Água vanilla | `src/finalcolor.glsl` (`GBUFFER_WATER`) | `worldposition.y` | idem, com o ponto do fragmento |
| DH | `src/fog_vertex_dh.glsl`, `src/finalcolor_dh.glsl` | `position.y + cameraPosition.y` | `position.xyz` (camera-relativo) |
| Voxy opaco/água | `solid_voxy_blocks_fragment.glsl`, `water_voxy_blocks_fragment.glsl` | `worldPos.y + cameraPosition.y` / `worldposition.y` | `worldPos.xyz` (camera-relativo) |

O alvo da névoa é o céu sem Olho/veus/fendas/poeira; o `prepare` usa `fogSky` igual a esse valor.
O `ydEndDomainAt` multiplica a densidade em 20% do seu excesso, no máximo ~11% no centro
(domínio 1.55).

## Limites e ressalvas

- **Mood 0 não é idêntico em altitude**: a v0.6 tinha o mesmo `pow(d,1.6)` em qualquer altura; o
  E1 reduz a névoa acima de `END_MIST_HEIGHT-96` (Y=96→0.77, Y=128→0.35, Y=160→0.12). No plano
  Y=64 e densidade 1 a curva é a antiga. Para A/B exato do mood 0, `END_MIST_HEIGHT=256` ainda não
  volta a 1 até Y=256; a opção `END_MIST_DENSITY` só escala, não desfaz a rampa. **Decisão:** manter
  a rampa como feature do E1; documentar no release notes.
- `END_DOMAIN` padrão ligado acrescenta até ~11% de densidade perto do centro e 18% de aura no céu;
  isso já existe no mood 0. Para A/B puro, `END_DOMAIN=0`.
- O abismo usa a altura do **ponto** e a da câmera no alvo (`min(abyss(ponto), abyss(câmera))`):
  perto de Y=0 o terreno ainda aparece, abaixo de -64 satura.
- `ydEndFogFactor` é chamado por vértice no vanilla/DH e por fragmento no Voxy; a diferença é de
  interpolação.
- O Olho fica no céu (`fullSky`), fora do `fogSky`; a névoa não o engole, mas a verificação visual
  com o Olho visível continua sendo da rodada em jogo.
- Custo de `pow` extra por vértice/ fragmento não medido; meta ≤ +0,2 ms pendente.

## Falta a rodada em jogo

- Y=0, 32, 64, 160 e 256 com o Olho visível e com DH/Voxy ligados.
- Borda do LOD do DH e do Voxy (terreno e água).
- A/B mood 0 em Y=64 (deve bater com a v0.6 se `END_DOMAIN=0` e `END_MIST_HEIGHT` não intervir).
- Medição de custo no High.
