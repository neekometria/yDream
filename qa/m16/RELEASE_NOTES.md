# yDream v0.7.1 — release notes

Texto curado para colar no release do GitHub e no Modrinth (o workflow gera sozinho um changelog
de commits; estas notas substituem esse texto). Notas montadas a partir de `v0.7.0..HEAD`
(`main..m0/baseline`, 15 commits). O workflow ainda usa a série `v0.7.x`: com `v0.7.0` como último
tag, o próximo push para `main` sai como `v0.7.1`. Se o roadmap for seguido à risca (`v0.8 — Fog
Overhaul`), troque o título antes de publicar.

> **Antes de publicar:** esta versão foi validada só por compilação estática e checagens numéricas,
> não em jogo. Ver `qa/sombras/NOTES.md`, `qa/m11/NOTES.md` e `qa/color_pipeline_check.py`.

---

yDream v0.7.1 is a follow-up to the v0.7 release: reworked clouds and rain, a stable SSR water
pass, a new color-grade pipeline, a rebuilt End sky and a consolidated shadow system that removes
the Distant Horizons phantom shadow. Requires **Iris 1.8.1+**; no OptiFine support.

## Clouds and rain

- **Continuous volumetric march:** clouds are now a real density field (coverage/thickness per
  column) integrated with Beer-Lambert, with the sun's light carried through the march. The march
  fade and aerial perspective follow hit distance, so the 14 km cutoff no longer becomes a band or
  ring at the horizon.
- **Irregular cloud base:** the condensation level is offset per column with a smooth profile,
  and height/light march/shadow read a filtered field (mip LOD 3) to remove spikes on the cloud tops.
- **Editable daily variation:** new `CLOUD_DAILY_VARIATION` cycles 10 coverage patterns day by day,
  easing between dawn, afternoon, dusk and night. Each day has four coverage sliders
  (`CLOUD_DAY1..10` × `DAWN/AFTERNOON/DUSK/NIGHT`, 0–100%).
- **Upper layer and space aurora:** the optional upper cloud deck has its own span/adaptive
  sampling and an aligned LOD field; it follows precipitation during rain. Aurora was added to
  space.
- **Rain:** close-cloud coverage now ramps with rain intensity (thickness, extinction and alpha all
  increase, upper deck follows), the rain floor uses XZ noise and depends on intensity, and rain
  uses a dedicated streak texture (`textures/rain_streaks.png`, `customTexture.ydRainTex`) with a
  fragment-altitude fade.
- **Near-cloud TAA:** cloud pixels over terrain reproject at the cloud distance (two 8-bit channels
  in `colortex6`, error ≤0.12 blocks up to 25 blocks), and the cloud light direction interpolates
  through the zenith at dawn/dusk instead of snapping between sun and anti-sun.
- **Shared deck density:** both decks use `CLOUD_DECK_DENSITY=3.0`, so the lower deck no longer
  looks translucent up close.
- **Cloud shadows for DH:** `customTexture.ydCloudNoise` feeds the LOD cloud shadow the same noise
  field as the sky clouds.
- **Removed:** `RAIN_CLOUD_OFFSET`, `CLOUD_TOWERS` and `CLOUD_UPPER_BRIGHTNESS` (cloud screen and
  lang entries cleaned up).
- **New defaults:** `CLOUD_HEIGHT_OVERWORLD=400`, `PERF_CLOUDS=150`, `CLOUD_GROUND_SHADOWS=100`.

## Water and reflections

- **Stable SSR:** hits are detected by depth crossing with binary refinement and the final sample
  is reused; this removes popping/gaps on water edges and distant waves.
- **Real compile-time gating:** `WATER_REFLECTIONS=0` compiles out SSR, sun glint and cloud
  reflections entirely (no cost for the pass when reflections are off).
- **Cheaper cloud reflection:** water uses a cheap cloud-reflection getter, and duplicated
  depth/refraction reads were removed; the flow is restricted to water fragments.

## Color

- **Reworked tone mapping and grade order:** `color_utils.glsl`, `tone_maps.glsl` and
  `final_fragment.glsl` now apply a single grade chain (contrast → white balance → color →
  split-tone → tonal adjustments → gamma/fade → filter → rolloff), so each slider acts once.
  Split-tone is multiplicative and no longer lifts blacks or washes highlights.
- **Palettes:** refreshed yDream palettes (including `STYLE_WATER_COLOR` and split-tone values) and
  aligned `cloud_palette.glsl`.
- **Autocheck:** new `qa/color_pipeline_check.py` validates the tone-map/grade math numerically.

## Lighting

- **Block light centralized:** `lib/basic_utils.glsl` now owns block-light evaluation; Distant
  Horizons, Voxy and Nether vertex paths (`light_vertex*.glsl`, `voxy_position_light.glsl`,
  `day_blend.glsl`) use the same helper, fixing block-light mismatches between vanilla, DH and
  Voxy and adding block light to Voxy water/solid fragments.

## The End

- **Rebuilt sky, atmosphere and void:** three-stop sky gradient plus a void color below the
  horizon, a tilted nebula river with filaments and a dark dust lane, and a dedicated End star field
  (faint stars plus rare bright stars, slow twinkle).
- **New options:** `END_NEBULA`, `END_NEBULA_STRENGTH`, `END_STARS`, `END_STAR_DENSITY`,
  `END_STAR_BRIGHTNESS`, `END_STAR_TWINKLE`.
- **New defaults:** `END_RIFTS=0`, `END_STAR_SILT=0` (the new sky already carries the visual weight).
- **Removed the planetary core:** all `END_CORE*` and `END_EYE_*` options and the core/line
  rendering are gone. End moods are now 0 = Cyan Veil (default), 1 = Violet Expansion and
  2 = Ash Horizon, with explicit `END_BASE_*` / `END_MOOD_*` palettes. The End light color is
  `vec3(0.100, 0.130, 0.180)` and fog uses the cool high-mist tint; vanilla/DH/Voxy fog parity is
  preserved. Material sheen now derives from `END_CORE_RIM` mixed with violet; existing material
  IDs are unchanged.
- See `qa/m11/NOTES.md` and `qa/m11/IN_GAME_VALIDATION.md` for the static validation and the
  in-game 12-scenario checklist.

## Shadows

- **Single shadow block:** `lib/config.glsl` now exposes `SHADOW_CASTING`, `SHADOW_RESOLUTION`
  (512–4096), `SHADOW_DISTANCE` (up to 512), `SHADOW_FILTER`, `SHADOW_BIAS` and `SHADOW_BLUR`;
  `SHADOW_QUALITY`/`SHADOW_DIST` are derived from resolution and distance. `SHADOW_TYPE`,
  `SHADOW_QTY_SLIDER`, `SHADOW_DISTANCE_SLIDER` and `SHADOW_LOCK` were removed.
- **Shared shadow math:** new `lib/shadow_math.glsl` centralizes distortion/clip and bias for
  casters, receivers and volumetric passes.
- **Shadow × block light:** new `SHADOW_BLOCKLIGHT_COUPLING` makes emitters lift a tinted floor in
  shadow instead of punching through; applied once on receivers.
- **No self-shadow on half slabs and plates:** block ID `10216` (`ENTITY_NO_SHADOW_SMALL`) excludes
  half slabs, plates and similar thin blocks from casting their own shadow.
- **DH phantom shadow fixed:** `world0/world1 dh_shadow.vsh/.fsh` no longer reposition vertices;
  the caster applies the same clip as the receiver and discards LOD inside the vanilla render
  distance (`< far`) and outside `min(DH_SHADOW_DISTANCE, SHADOW_DISTANCE)`. This removes the snow
  blobs/bands and the shadow cast into the void.
- **LOD shadow kept visible:** defaults changed to `SHADOW_DISTANCE=256` and
  `DH_SHADOW_DISTANCE=512`, and the `SHADOW_DISTANCE` slider now reaches 512 (guard 32–512), so the
  LOD shadow band stays visible after the vanilla cutoff. Fast/Fancy/Cinematic profiles updated to
  `SHADOW_RESOLUTION`/`SHADOW_DISTANCE`.
- **Sky fix:** `lib/sky.glsl` no longer uses an integer `min()` that broke prepare under GLSL 120.

## Options and upgrade notes

- **New options:** `SHADOW_RESOLUTION`, `SHADOW_DISTANCE`, `SHADOW_FILTER`, `SHADOW_BIAS`,
  `SHADOW_BLOCKLIGHT_COUPLING`, `CLOUD_DAILY_VARIATION`, `CLOUD_DAY1..10_*`, `END_NEBULA`,
  `END_NEBULA_STRENGTH`, `END_STARS`, `END_STAR_DENSITY`, `END_STAR_BRIGHTNESS`,
  `END_STAR_TWINKLE`.
- **Removed options:** `END_CORE`, `END_CORE_SIZE`, `END_CORE_INTENSITY`, `END_CORE_PALETTE`,
  `END_CORE_LINE_STRENGTH`, `END_CORE_LINE_COUNT`, `END_CORE_LINE_PALETTE`, `END_EYE_PUPIL`,
  `END_EYE_PROMINENCES`, `END_EYE_RING`, `END_EYE_PULSE`, `RAIN_CLOUD_OFFSET`, `SHADOW_TYPE`,
  `SHADOW_QTY_SLIDER`, `SHADOW_DISTANCE_SLIDER`, `SHADOW_LOCK`, `CLOUD_TOWERS`,
  `CLOUD_UPPER_BRIGHTNESS`.
- **Old configs:** shaders cannot read removed options; they fall back to defaults. Saved
  `SHADOW_TYPE`/`SHADOW_QTY_SLIDER`/`SHADOW_DISTANCE_SLIDER` values are ignored, so pick
  `SHADOW_RESOLUTION` and `SHADOW_DISTANCE` again (old `SHADOW_QTY_SLIDER=1` maps roughly to
  `SHADOW_RESOLUTION=1024`, `SHADOW_DISTANCE=80`). The End range/EYE options reset with the new sky.
- **Lang parity:** new strings exist in en_US, pt_BR and ja_JP; removed keys were cleaned from all
  three.

## Compatibility

- Minecraft 1.21.x per Iris 1.8.1+ support; tested on 1.21.1 NeoForge in earlier cycles.
- Iris 1.8.1+ required; Distant Horizons and Voxy supported; Iris Additions (realtime.properties)
  updated for the End option changes and stays optional.
- Reference GPU: GTX 750 Ti.

## Known issues

- **`world0/world1 dh_shadow.vsh` do not compile standalone** in the validator because they rely on
  `dhMaterialId`, which Iris/Distant Horizons injects; the rest of the file follows the original
  path. This is not a regression in the pack.
- **LOD shadow range:** if the vanilla render distance exceeds ~256 blocks, raise `SHADOW_DISTANCE`
  to 384/512 so the LOD shadow band after the vanilla cutoff remains visible.
- **End dust (E5)** has no translation parallax (sky direction only).
- **Voxy has no block IDs**, so per-block material effects do not apply to Voxy LOD.
- **Pre-existing lang gaps:** ja_JP still lacks older cloud/underwater/DH keys; all new v0.7.1
  strings are present in en/pt/ja.

