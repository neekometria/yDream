# M11 — Céu do End

Validação estática e de fórmula apenas. **Sem rodada em jogo**: percepção, aliasing, A/B e custo
real ficam para a QA do jogador.

| Item do plano | Status |
|---|---|
| E2 Olho v2 | Feito — corona interna/externa, prominências, pupila lenta, anel opcional, pulso |
| E3 Véus | Feito — `endVeilLayer`, cortinas por ruído direcional compartilhado |
| E4 Fendas | Feito — `endRiftLayer`, contorno celular com franja cromática |
| E5 Poeira de Memória | Feito — `endDustLayer`, motes com brilho do Olho |
| E10 Eco | Feito — P2, `END_ECHO` default 0, `final_fragment.glsl` |
| Ordem das camadas | Feito — `prepare` monta `ydSkyFogColorAt` (base) + Olho + véus + fendas + poeira + aura de domínio; não há segundo céu |
| Pupila/anéis não perseguem a câmera | Feito — ancorados em `END_CORE_DIR` e `worldDir`, sem matriz de view |
| Acessibilidade | Feito — pulsos congelam com `ACCESS_REDUCE_MOTION`; eco desliga; tudo lento (≤ ~0.05 Hz) |

## Camadas e custo por fórmula (High = 3)

Todas chamadas no `prepare` (uma vez por pixel de céu; o resto do quadro é coberto pelo early-out
de `facing <= 0` do Olho e pelas condições de camada).

| Camada | Chamadas | Tier |
|---|---|---|
| `endCoreLayer` | 3 `ydNoise3` + 2 `ydEndFbm` (cada 2 `ydNoise3`) + 4 `sin` | Olho em High/4/5; em <3 usa 1 `ydNoise3` e `fine=0.5` no lugar de 2 `ydEndFbm` |
| `endVeilLayer` | 1 `ydEndFbm` + 1 `sin` | ≥2; extra 1 `ydNoise3` em ≥4; escala 0.55 em 2 |
| `endRiftLayer` | 2 `ydEndFbm` | ≥3; early-out por horizonte/olho antes do ruído |
| `endDustLayer` | 0 ruído (hash) | ≥3; early-out por horizonte |
| `endSkyGradient` | 1 `pow` + 1 `exp` | sempre (base) |
| Eco (final) | 2 `ydSlowNoise` + 1 hash | só com `END_ECHO=1` e `!reduce_motion` |

Sem buffer, imagem 3D, passe ou textura nova. Em `YDREAM_QUALITY` 0–1: Olho simplificado, sem véus
(<2), sem fendas/poeira (<3). `SHOWCASE_MODE` (5) só aumenta as amostras do Olho/véus.

## Pulso e acessibilidade

- Olho: pulso `±6%` de intensidade em `ydSlowNoise(t*0.004)` — período > 4 minutos; `reduce motion`
  zera o termo. Pupila usa `ydSlowNoise(t*0.0032)` misturado com 0.5 quando `reduce motion` está
  ligado (abertura fixa).
- Véus: deriva linear lenta (`0.009, 0.003, -0.006` × `END_AURORA_SPEED`); sem pulso rápido.
- Fendas: pulso `0.72..1.0` em `ydSlowNoise(t*0.045)`; com `reduce motion` o pulso é `1.0` fixo.
- Poeira: respiração em `ydSlowNoise(t*0.035)`; com `reduce motion` o termo é congelado.
- Eco: `echoEnable = END_ECHO * (1 - ACCESS_REDUCE_MOTION)`; sem eco quando reduce motion.
- Nenhuma camada usa `sin` com frequência > 0.05 Hz; não há estroboscopia nem flash.

## Domínio e interação com o resto

`endFull *= 1 + clamp((endDomain-1)*0.22, 0, 0.18)`: aura no máximo +18% perto do centro, ausente
fora de `END_DOMAIN_RADIUS`. Véus pegam `0.75+0.25*domain`, fendas `0.80+0.20*domain`, poeira
`0.75+0.25*domain`; o Olho não usa domínio. O domínio também altera a densidade de névoa (até +11%),
coberto no M10.

## Limites conhecidos

- **Poeira (E5)** é direção de céu, sem parallax de translação: ela gira com a câmera e não tem
  profundidade. O plano pedia "motes com parallax"; a implementação usa apenas direção, como as
  camadas do Nether, para não ler depth no `prepare` (sem depth no estágio). Limite registrado: sem
  parallax de posição; trocar quando houver um passe de céu com depth ou um buffer de pontos.
- **Olho** é um disco projetado em plano tangente com tangente limitada por `END_CORE_SIZE`; não
  há auto-oclusão de véu atrás do disco além do `eyeClear` angular.
- O Olho não recebe `END_DOMAIN`, só o resto do céu.
- `END_CORE=0` remove só o Olho v2; véus/fendas/poeira continuam.
- **Custo High ≤ +0,8 ms não medido.** O Olho em High tem ~7 chamadas de `ydNoise3` por pixel de
  céu; o tier 2 tem 3 no Olho + 2 nos véus; tier 0–1 tem 1–2. Se a rodada em jogo estourar, cortar
  `YDREAM_QUALITY >= 3` do `fine`/`cells` do Olho em High (o caminho `>=3` já é otimizado para 1
  `ydNoise3` + 1 `ydEndFbm`; remover o `fine` economiza 1 `ydNoise3`).
- `END_EYE_RING`, `END_EYE_PROMINENCES`, `END_RIFTS`, `END_AURORA`, `END_STAR_SILT` são `#if` de
  compilação (recarregam o pack); forças e velocidades são uniformes.
- A paleta de véus/fendas/poeira vem do mood; `END_SKY_PALETTE`/`END_CORE_PALETTE` continuam sendo
  as bases misturadas por `END_MOOD_STRENGTH`.

## Falta a rodada em jogo

- Olho visível × coberto, FOV alto/baixo, Showcase e High; aliasing de véus/fendas com TAA/FXAA.
- `END_ECHO` ligado/desligado; `ACCESS_REDUCE_MOTION` ligado/desligado.
- Moods 0/1/2 e A/B do mood 0 (com `END_DOMAIN=0` para comparar com a v0.6).
- Custo no High e capturas antes/depois.
