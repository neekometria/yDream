# M7 — Céu e partículas do Nether

Implementação de N1, N3, N4, N5 e N10. A validação visual, de compilação e de custo em jogo
**não foi feita neste ambiente** (cliente não iniciado); os números abaixo são de fórmula.

| Item | Status |
|---|---|
| N1 Respiração | Feito — `ydNetherBreath`, `NETHER_BREATH`, `NETHER_BREATH_STRENGTH` |
| N3 Cinzas e brasas | Feito — três camadas em `prepare`/`composite`, vento comum |
| N4 Céu Roofed/Open | Feito — `ydNetherRoofSky` / `ydNetherOpenSky`, `NETHER_SKY_MODE` |
| N5 Sussurros de Alma | Feito — máscara de azul do emissivo em `colortex1` mip 5 |
| N10 Sigilos | Feito — P2, só no céu aberto, desligado por padrão |
| Sem buffer/imagem nova | Feito — só `noisetex` e o mip do `colortex1` já existentes |

## N1 — Respiração

```
period = mix(180, 300, hash(7, NETHER_MOOD))
breath = 1 + strength * ((slow*0.75 + detail*0.25) - 0.5) * 0.20
```

`slow` é `ydSlowNoise(t/period)` e `detail` é `ydSlowNoise(t/(period*0.37))`: dois ruídos de
célula, sem senoide. Com força 1 a amplitude máxima é ±10%.

Entra em: densidade do meio (`ydNetherFogFactor`), brilho de horizonte e brasas do céu, taxa das
três camadas de partículas, brilho do Vazio de Brasas. Não entra em direção de luz nem em cor-base.
`NETHER_BREATH_STRENGTH = 0` zera o ciclo sem recompilar.

## N3 — Três camadas

| Camada | Escala | Velocidade | Tamanho | Presença | Onde |
|---|---|---|---|---|---|
| Distante | 50 | 0.55 | 0.22 | `step(0.975)` | `prepare` |
| Média (cinza) | 26 | 0.055 | 0.16 | `smoothstep(0.90, 0.98)` | `composite` |
| Próxima (faísca) | 14 | 0.42 | 0.055 | `step(0.955)` | `composite` |

As três chamam `ydNetherParticleLayer` com o mesmo `ydNetherWind`, então a direção do vento é a
mesma; a camada distante fica presa à direção do céu (parallax de rotação).

Anti-cintilação: `radius = max(size, pixelAngle * scale * 0.75)`. O piso é por camada, então a
partícula nunca vira subpixel sob TAA/FXAA.

Oclusão por profundidade no `composite`: a próxima aparece com `smoothstep(1, 4, distância)` e a
média com `smoothstep(3, 8, distância)`, usando a superfície opaca (`d < 0.9999`). Um bloco a um
palmo da câmera não deixa partícula na frente dele. A cinza escura mistura um véu neutro
(`0.055, 0.045, 0.048` + calor) em vez de somar luz, abaixando o contraste.

Toggles: `NETHER_EMBERS` (próxima + distante), `NETHER_ASH` (média), `NETHER_EMBERS_AMOUNT`,
`NETHER_ASH_DENSITY`.

## N4 — Dois céus

Modo 0 (compat) mantém a base e o brilho antigos e continua com as nuvens/estrelas do Overworld.
Modo 1 (*Open*, Vazio de Brasas) usa `ydNetherOpenSky`: bandas de cinza em `worldDir*3.4` com
vento, aurora de calor no horizonte e brasas distantes; pass no cloud é cortado.
Modo 2 (*Roofed*) usa `ydNetherRoofSky`: rampa de basalto acima do horizonte, estrato em
`worldDir*3.2` e fendas que respiram; sem estrelas e sem nuvens.

Não há detecção automática de teto/bioma: `NETHER_SKY_MODE` é escolha explícita (é `#if`, exige
recarregar). `NETHER_CLOSED = 1` continua tendo precedência e corta tudo (céu, brasas, brilho,
estrelas e nuvens).

`NETHER_SKY_DEPTH` escala bandas, fendas, sigilos e brasas distantes; `NETHER_OPEN_GLOW` é o
brilho do horizonte do modo Open (o modo Roofed tem um brilho quente menor e fixo).

## N5 — Sussurros de Alma

```
soulNeighborhood = textureLod(colortex1, texcoord, 5.0)
soulBlue   = clamp((b - max(r, g)) * 2.5, 0, 1)
soulBright = smoothstep(0.18, 0.70, luma(soulNeighborhood))
soulSignal = soulBlue * soulBright
```

Os wisps nascem perto do azul já renderizado na tela, então não há detecção de bioma, bloco ou ID.
A luz colorida local também já está no `composite`. `NETHER_SOUL_WISPS = 0` corta em compilação.
Como a máscara é de tela, fogo de alma fora do quadro não gera wisp — é o comportamento localizado
pretendido.

## N10 — Sigilos

Grade 3D de `worldDir*22`, `ydHash13` por célula, núcleo com piso de `pixelAngle`, presença
`smoothstep(0.88, 0.985)` e pulso lento. Só é chamado no modo Open. `NETHER_SIGILS` é P2,
desligado por padrão.

## Limites conhecidos

- **Não testado em jogo**: compilação, as três cenas (costa de lava, vale de almas, céu aberto) e
  custo no High (meta ≤ +0,8 ms) ficam pendentes. Nenhum número de ms acima é medido.
- As camadas próximas/médias são de direção, não de posição: reagem a rotação e ao vento, sem
  parallax de translação. A oclusão usa só `depthtex0`; superfícies translúcidas não ocultam.
- `NETHER_SKY_MODE`, `NETHER_BREATH`, `NETHER_SIGILS`, `NETHER_ASH` e `NETHER_SOUL_WISPS` mudam
  condições de compilação (recarregar o pack). Só as forças/brilhos/quantidades são realtime.
- No modo 0 com `NETHER_BREATH=0`, `NETHER_ASH=0` e `NETHER_SOUL_WISPS=0`, a base de céu/névoa é
  a da v0.6; as brasas, quando ligadas, usam o vento comum de N3 em vez da subida vertical pura.
- A máscara de alma lê um mip do próprio render target do `composite`; funciona porque o
  `colortex1` já era mipado e lido no início da passada, mas é o ponto mais sensível a driver.
