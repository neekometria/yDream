# M3 — Camada opcional Iris Additions

Regra do plano (§6.1, §6.3): sem o mod o pack é completo; a camada só adiciona conforto. Aqui está
o que entrou, a auditoria que sustentou a lista e o que ficou de fora com o motivo.

## Entrou

1. **`shaders/realtime.properties`** — 29 opções de água, céu, Nether e End que aplicam sem recarregar
   o pack. Formato `NOME=tipo` (`float` em 28, `int` em `WATER_REFRACTION_STRENGTH`, bate com o tipo do
   `#define` em `lib/config.glsl`).
2. **`shaders/lib/additions.glsl`** — helper `ydFeetInWater()` no padrão do §6.4, sob
   `IRIS_ADDITIONS_UNIFORM_FEET_IN_WATER`, com fallback constante `0.0`. Ninguém chama ainda: a faixa de
   transição da linha d'água é o B-01 do M1, e um sinal binário ali trocaria o pop por outro pop.
3. **README** — seção `Iris Additions (optional)` com realtime, presets em screenshot e tooltip curto.

## Auditoria (o que garante a lista)

Varri `lib/config.glsl`: 403 opções numéricas com lista de valores permitidos. Dessas, **310 não são
lidas por nenhuma condição de preprocessador** — nem direto, nem via macro que tenha a opção no corpo e
entre num `#if`/`#elif`/`#ifdef`. É exatamente a regra que o próprio mod confere ao carregar (ele varre
as diretivas e avisa `Treating X as a normal option instead of a realtime option: ...`).

Escolhidas 29, todas marcadas `ok` nessa varredura:

- **Água/submerso:** `WATER_ABSORPTION`, `WATER_DEPTH_TINT`, `WATER_FLOW_STRENGTH`,
  `WATER_REFRACTION_STRENGTH` (int), `UNDERWATER_FOG_DENSITY`, `UNDERWATER_DARKNESS`,
  `UNDERWATER_BRIGHTNESS`, `SUN_GLINT_STRENGTH`.
- **Céu:** `YDREAM_HAZE`, `SKY_SATURATION`, `TWILIGHT_INTENSITY`, `SUN_GLOW`, `SUN_HALO_STRENGTH`,
  `MOON_GLOW`, `STAR_BRIGHTNESS`, `STAR_TWINKLE`, `NIGHT_SKY_GLOW`, `AURORA_INTENSITY`,
  `GODRAY_STRENGTH`.
- **Nether:** `NETHER_HAZE_GLOW`, `NETHER_LAVA_BRIGHTNESS`, `NETHER_LAVA_YELLOW`, `NETHER_LAVA_LIGHT`,
  `NETHER_HEAT_FOG`, `NETHER_EMBERS_AMOUNT`.
- **End:** `END_SCENE_LIGHT`, `END_HORIZON_GLOW`, `END_SKY_DEPTH`, `END_VERTICAL_HEAT`.

## Achados

- **12 candidatas do plano não existem no pack.** `NETHER_FOG_AMOUNT`, `NETHER_BREATH_STRENGTH`,
  `NETHER_HEAT_SHIMMER_STRENGTH`, `NETHER_ASH_DENSITY`, `NETHER_EMBER_AMOUNT` (o pack tem
  `NETHER_EMBERS_AMOUNT`), `NETHER_SOUL_WISP_STRENGTH`, `END_EYE_SIZE`, `END_EYE_INTENSITY`,
  `END_AURORA_INTENSITY`, `END_RIFT_BRIGHTNESS`, `END_ABYSS_DEPTH`, `END_DOMAIN_STRENGTH`. A lista
  acima usa as opções reais que cobrem os mesmos grupos — a aurora, por exemplo, é `AURORA_INTENSITY`.
- **Excluídas por princípio:** `WATER_CAUSTICS` (entra em `#if`), presets de humor (`NETHER_MOOD`,
  `END_MOOD`), estrutura (`END_CORE_*`, `SUN_OCCLUSION_*`) e tudo que o `shaders.properties` usa para
  escolher programa/buffer. Opções de material (`WATER_REFRACTION_STRENGTH`) entraram porque só mudam
  o offset, não o programa.
- **Sem o mod nada muda:** `realtime.properties` é lido só pelo Additions; o pack não referencia o
  arquivo em lugar nenhum e o helper tem fallback constante.

## Verificado no jogo (com o mod)

Com `doDebugLogging = true` em `config/irisAdditionsSettings.toml` e o pack aberto num mundo:

- `[RealtimeSettings] Realtime options of this pack: [...]` listou **29 opções**, exatamente as do
  arquivo — logo o `shaders/realtime.properties` é lido e todas passaram na validação do mod.
- Uma linha falsa de propósito (`YD_BOGUS_SHADERS_DIR=float`) gerou
  `Treating ... as a normal option instead of a realtime option: it is not a #define option with a list
  of allowed values`. Uma cópia do arquivo na raiz do pack (ao lado de `shaders/`) foi ignorada — o
  caminho certo é `shaders/realtime.properties`.
- Com o debug desligado (default) o mod fica silencioso: "nenhum `Treating` no log" sozinho não prova
  nada. A evidência é a lista acima.

## Sua verificação

1. Arrastar um slider de água e outro do Nether com o mundo aberto: deve aplicar na hora, sem
   "Reloading shader pack".
2. Arrastar `WATER_CAUSTICS` (ou qualquer opção fora da lista): deve recarregar como hoje.
3. Remover o Additions e abrir o mundo: mesmo visual, nenhum erro novo no log.

A imagem sem o mod eu não comparei em A/B — o helper tem fallback constante e nada mais no pack cita
o arquivo, mas o A/B visual é seu.