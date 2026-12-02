# M0 — Baseline e guardrails

Registro do M0 do [`PLANO_v0.6_v0.7.md`](../../PLANO_v0.6_v0.7.md).
Este diretório não entra no zip do pack (ver `.github/workflows/build.yml`): baseline mora no
repositório/PR, nunca no artefato entregue.

## 1. Snapshot

| Campo | Valor |
|---|---|
| Data | 2026-12-02 |
| Commit | `7cc320e` (`v0.6.1-4-g7cc320e`), árvore limpa |
| Pack | 3,15 MB · 1083 arquivos |
| Programas | 431 `.vsh` + 431 `.fsh`, 14 `.csh`, 161 `.glsl` |
| GLSL fonte | 1037 arquivos, 19 039 linhas, 1224 `#include` |
| Settings | 688 linhas, 119 telas, perfis Potato / Fast / Fancy / Cinematic |
| Ambiente de referência | MC 1.21.1 + NeoForge, Iris 1.8.1, GTX 750 Ti, 1080p |
| Perfil | `Fancy` = `YDREAM_QUALITY=3` (padrão) |
| Cliente | render distance 12, FOV 70, HUD oculto (F1), TAA estabilizado 3 s |
| Pastas de dimensão | `world` Overworld, `world1` End, `world-1` Nether |

Os oito primeiros campos saem dos arquivos e se recalculam a qualquer momento. Frame time,
VRAM e tempo de compilação só existem na máquina de referência; a tabela da seção 4 fica vazia
até alguém medi-la — preencher, não estimar.

## 2. Mundo congelado

1. Mundo novo, criativo, cheats ligados. **Seed anotada aqui na primeira sessão:** `<pendente>`.
2. Copiar `qa/m0/world/datapacks/yd_m0` para `<mundo>/datapacks/`.
3. `/function ydm0:setup` fixa hora, clima e gamerules do Apêndice A.
4. Cliente: render distance 12, FOV 70, `Fancy`, TAA ligado, sem mod que substitua céu/névoa.

Cenas do Apêndice A como funções:

| Cena | Função | Cobre |
|---|---|---|
| A.1 dia | `ydm0:s1_overworld_day` | Overworld dia |
| A.1 noite | `ydm0:s2_overworld_night` | Overworld noite |
| A.2 submerso | `ydm0:s3_water_under` | água profunda |
| A.2 linha | `ydm0:s3_water_line` | transição d'água |
| A.2 acima | `ydm0:s3_water_above` | superfície |
| A.3 baixo | `ydm0:s4_nether_low` | Nether baixo, aberto |
| A.3 alto | `ydm0:s5_nether_high` | Nether alto |
| A.4 centro | `ydm0:s6_end_center` | ilha central / olho |
| A.4 externa | `ydm0:s7_end_outer` | ilha externa |
| A.4 abismo | `ydm0:s8_end_abyss` | vazio abaixo de Y=0 |
| A.4 alto | `ydm0:s9_end_high` | alto, céu e poeira |

Biomas de Nether (soul sand / crimson / warped) não têm função: a coordenada vem de
`/locate biome`, então teleportar com `s4_nether_low` depois de localizar.

Pendência única: as três cenas de água usam Y=40/62/66 como palpite. Depois de achar o oceano
do seed, trocar o Y nas três funções (uma linha cada), anotar a superfície aqui e revisar o
Apêndice A se as coordenadas mudarem.

## 3. Coleta

1. Aquecer: carregar a cena, andar 5 s, parar 3 s — nenhuma medição com chunk carregando ou
   shader compilando.
2. Frame time, 3 × 60 s por cena (PresentMon, medida em `msBetweenPresents`):

   ```
   presentmon --process_name javaw.exe --output_file m0_<cena>_r<n>.csv --timed 60
   ```

   Reportar média, p95 e 1% low das três execuções.
3. VRAM: pico de *Dedicated Memory Used* (GPU-Z) ao fim dos 60 s.
4. Compilação: carregar o pack do zero e ler o tempo no `logs/latest.log` — confirmar o texto
   da linha do Iris na primeira execução e anotar aqui.
5. Tamanho do pack: zip gerado pelo CI (`dist/*.zip`), não a árvore.

Gate: variação < 5% no p95 entre as três execuções. Se estourar, descartar a execução com
chunk carregando ou shader compilando; se persistir, a cena não é reproduzível.

## 4. Resultado

| Cena | Perfil | p95 run 1/2/3 | Média | 1% low | VRAM pico |
|---|---|---|---|---|---|
| Overworld dia | 3 | | | | |
| Overworld noite | 3 | | | | |
| Água submerso | 3 | | | | |
| Água linha | 3 | | | | |
| Água superfície | 3 | | | | |
| Nether baixo | 3 | | | | |
| Nether alto | 3 | | | | |
| End ilha | 3 | | | | |
| End externa | 3 | | | | |
| End abismo | 3 | | | | |
| End alto | 3 | | | | |
| Compilação (ms) | — | | | | — |
| Zip (MB) | — | | | | — |

Metas herdadas do plano (§15.2): Nether e End ≤ Overworld dia + 5%; água −8% no p95 na v0.6;
VRAM +0 MB na v0.6; compilação ≤ +20%.

## 5. Tolerância de screenshot diff

Comparar só entre 1080p, mesma janela, mesma cena, mesmo perfil, HUD oculto, parado há ≥ 3 s.

| Métrica | Aprova (sem mudança visual) | Ferramenta |
|---|---|---|
| MAE (média por canal) | ≤ 1,0/255 | `magick compare -metric MAE a.png b.png null:` |
| p99 do erro local 5×5 | ≤ 4/255 | o comando acima, erro filtrado |
| SSIM | ≥ 0,995 | `magick compare -metric SSIM a.png b.png null:` |
| Pixels com Δ > 8/255 | ≤ 0,5% | tolera bordas/TAA |

Faixa de ruído esperada: jitter de TAA e ruído temporal. Mudança intencional (mood, camada
nova) não passa nesse gate: vai para revisão humana com o diff, e nenhum pixel pode mudar fora
da região pretendida.

## 6. Pendências deste M0

- [x] Árvore suja commitada (`7cc320e`).
- [ ] Seed do mundo e Y das cenas de água.
- [ ] Texto exato da linha de tempo de compilação do Iris.
- [ ] As 12 linhas da tabela da seção 4, medidas na 750 Ti.
- [ ] Antes/depois por screenshot na primeira cena aprovada (calibra a seção 5).
