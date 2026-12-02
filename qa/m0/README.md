# M0 — Baseline e guardrails

Registro do M0 do [`PLANO_v0.6_v0.7.md`](../../PLANO_v0.6_v0.7.md).
Este diretório não entra no zip do pack (ver `.github/workflows/build.yml`): baseline mora no
repositório/PR, nunca no artefato entregue.

## 1. Snapshot

| Campo | Valor |
|---|---|
| Data | 2026-12-02 |
| Commit | `m0/baseline` (HEAD), árvore limpa |
| Pack | 3,15 MB · 1083 arquivos |
| Programas | 431 `.vsh` + 431 `.fsh`, 14 `.csh`, 161 `.glsl` |
| GLSL fonte | 1037 arquivos, 19 039 linhas, 1224 `#include` |
| Settings | 688 linhas, 119 telas, perfis Potato / Fast / Fancy / Cinematic |
| Ambiente | MC 1.21.1 · NeoForge 21.1.265 · Iris 1.8.14-beta.1 · Sodium 0.8.14-beta.3 · DH 3.3.3 |
| GPU | GTX 750 Ti, driver 582.66, OpenGL 4.6 |
| Perfil | `YDREAM_QUALITY=3` (High, padrão do pack) |
| Cliente | render distance 12, FOV 70, TAA estabilizado 3 s, janela 854×480 |
| Pastas de dimensão | `world` Overworld, `world1` End, `world-1` Nether |

Os oito primeiros campos saem dos arquivos e se recalculam a qualquer momento. Frame time,
VRAM e tempo de compilação só existem na máquina de referência; a tabela da seção 4 fica vazia
até alguém a medi-la — preencher, não estimar.

O Iris imprime `Profile: Custom (+0 options changed by user)` neste estado: nenhum perfil
nomeado casa com os defaults do pack, e `YDREAM_QUALITY=3` é justamente o default. Citar o
baseline como "quality 3 (defaults)" é mais fiel que citar `Fancy`.

## 2. Mundo congelado

1. Mundo novo, criativo, cheats ligados. Seed: **`ydream`** (gerado pelo servidor vanilla 1.21.1).
2. Copiar `qa/m0/world/datapacks/yd_m0` para `<mundo>/datapacks/` e rodar `/reload` depois de editar.
3. `/function ydm0:setup` fixa hora, clima e gamerules do Apêndice A.
4. Cliente: render distance 12, FOV 70, quality 3, TAA ligado, sem mod que substitua céu/névoa.

Cenas do Apêndice A como funções (coordenadas vindas de `/locate biome` na seed `ydream`):

| Cena | Função | Coordenada (x y z · yaw pitch) | Cobre |
|---|---|---|---|
| A.1 dia | `ydm0:s1_overworld_day` | `-672 72 680 · 0 0` | Overworld dia, margem de lago em plains |
| A.1 noite | `ydm0:s2_overworld_night` | idem, hora 18000 | Overworld noite |
| A.2 submerso | `ydm0:s3_water_under` | `32 48 -408 · 0 15` | água profunda (superfície no Y 63) |
| A.2 linha | `ydm0:s3_water_line` | `32 63 -408 · 0 0` | transição d'água |
| A.2 acima | `ydm0:s3_water_above` | `32 67 -408 · 0 -10` | superfície |
| A.3 baixo | `ydm0:s4_nether_low` | `32 40 33 · 0 0` | Nether baixo, crimson forest (**dentro de rocha, pendente**) |
| A.3 alto | `ydm0:s5_nether_high` | `0 100 1 · 0 0` | Nether alto, nether wastes |
| A.4 centro | `ydm0:s6_end_center` | `0 75 8 · 0 10` | ilha central / olho |
| A.4 externa | `ydm0:s7_end_outer` | `300 75 0 · 0 0` | ilha externa |
| A.4 abismo | `ydm0:s8_end_abyss` | `0 0 0 · 0 30` | vazio abaixo de Y=0 |
| A.4 alto | `ydm0:s9_end_high` | `0 160 0 · 0 -20` | alto, céu e poeira |

Superfície da água confirmada em Y 63 (nível do mar); submerso 15 blocos abaixo, acima 4 acima.
Biomas de Nether localizados na mesma seed: soul sand valley `224 67 193`, crimson `32 67 33`,
warped `32 67 1`, nether wastes `0 67 1`. O End fica em `0 67 8`.

## 3. Coleta

Driver de cliente (teclado/mouse/chat/F2, coordenadas em % da área do cliente):

```
\qa\m0\mc.ps1 -Cmd chat -Text "/function ydm0:s1_overworld_day"
\qa\m0\mc.ps1 -Cmd shot     # salva screenshot e imprime o caminho
```

1. Aquecer: carregar a cena, andar 5 s, parar 3 s — nenhuma medição com chunk carregando ou
   shader compilando.
2. Frame time, 3 × 60 s por cena (PresentMon, medida em `msBetweenPresents`):

   ```
   presentmon --process_name javaw.exe --output_file m0_<cena>_r<n>.csv --timed 60
   ```

   Reportar média, p95 e 1% low das três execuções.
3. VRAM: pico de *Dedicated Memory Used* (GPU-Z) ao fim dos 60 s.
4. Compilação: o Iris 1.8.14-beta.1 não imprime tempo de compilação — só
   `Creating pipeline for dimension <dim>`. Medir pelo delta entre essa linha e o primeiro frame
   (ou `--timed` curto), não por linha pronta.
5. Tamanho do pack: zip gerado pelo CI (`dist/*.zip`), não a árvore.

Gate: variação < 5% no p95 entre as três execuções. Se estourar, descartar a execução com
chunk carregando ou shader compilando; se persistir, a cena não é reproduzível.

**Não medido nesta rodada.** A etapa 2 depende de PresentMon + GPU-Z em sessão controlada; a
máquina usada para validar as cenas é a de desenvolvimento (750 Ti / i7-3770) e não foi
instrumentada. Nenhum número da seção 4 foi estimado.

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

## 6. O que a execução real encontrou

Log de referência: `latest.log` de 2026-12-02, sessão com Iris 1.8.14-beta.1 + Sodium 0.8.14-beta.3
+ DH 3.3.3 na 750 Ti. Contagens por carregamento:

| Sintoma | Ocorrências | Leitura |
|---|---|---|
| `Unknown texture stage` para `world0\|world1\|world-1/composite`, `composite4`, `composite5`, `dh_terrain`, `world*/prepare` | 28 | diretivas `texture.<stage>.<sampler>` do pack são ignoradas nessas passagens |
| `Type is VERTEX` / `Type is FRAGMENT` | 16 | warning de declaração em `shaders.properties`; não bloqueia |
| `Unable to resolve shader pack option menu element` (`IMAGE_SHARPENING`, `COLORED_GODRAYS`) | 4 | elemento de tela aponta para opção inexistente |
| `Ignoring ambiguous boolean option IMAGE_SHARPENING` | 2 | opção booleana duplicada no pack |
| `PBRTextureManager` mixin ClassNotFound | 4 | mod de PBR ausente; ruído, não afeta o frame |
| `ERROR … somehow the Opaque + Translucent pass ran with shaders on` | 3 | **investigar**: estado de passe inconsistente, pode custar frame em cenas com água |
| Erro de compilação de programa | 0 | os 876 programas compilam |

Automação: o Prism injeta os argumentos de jogo por stdin (`org.prismlauncher.EntryPoint`),
então `WrapperCommand` não recebe argumentos e `--quickPlaySingleplayer` nunca chega ao jogo.
Clicar/teclar no cliente funciona (`qa/m0/mc.ps1`); atalhos do Iris: `R` recarrega, `K` liga/desliga,
`O` abre a lista de packs.

## 7. Pendências deste M0

- [x] Árvore suja commitada (`7cc320e`); coordenadas reais e seed registradas.
- [ ] `s4_nether_low` cai dentro de rocha (frame preto): achar ponto aberto em crimson forest e
      refazer a função.
- [ ] As 12 linhas da tabela da seção 4, medidas na máquina de referência.
- [ ] Antes/depois por screenshot na primeira cena aprovada (calibra a seção 5).
- [ ] Texto/token de tempo de compilação: o Iris não imprime — decidir se o gate usa delta de log.
- [ ] Investigar o `ERROR` de Opaque + Translucent (seção 6).