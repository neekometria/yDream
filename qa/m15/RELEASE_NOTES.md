# yDream v0.7 — release notes

Texto curado para colar no release do GitHub e no Modrinth (o workflow gera sozinho um changelog
de commits; estas notas substituem esse texto). Versão do documento: `v0.7.0`. Atenção: o workflow atual
(`.github/workflows/build.yml`) ainda escolhe o próximo `v0.6.x` (`v0.6.2` é o último tag, então um
push hoje sairia como `v0.6.3`); ele precisa ser atualizado para `v0.7.x` antes de publicar a v0.7.

> **Antes de publicar:** falta a rodada em jogo (matriz §16, p95 no High, capturas e teste do
> Additions real). O código desta release foi validado por compilação estática e fórmula, não em
> jogo. Ver `qa/m8`–`qa/m15`.

---

yDream v0.7 closes the **End & Nether Overhaul**: a shared mythic atmosphere foundation, four
Nether moods, three End moods, reworked fog/sky parity across vanilla, Distant Horizons and Voxy,
and material/lighting passes. Requires **Iris 1.8.1+**; no OptiFine support. Iris Additions stays
optional.

## Nether

- **Four Nether moods** with a strength slider: 0 Cinder Cathedral (compat look), 1 Soulfrost,
  2 Crimson Choir and 3 Warped Veil. Moods tint fog, ember palette, glow, density, heat and light
  without adding passes.
- **Two-layer height fog** (heavy below ~30, thin and dry above ~64) with the same `ydNetherFogFactor`
  and fog color contract across vanilla chunks, Distant Horizons and Voxy.
- **Heat mist** became a medium term with its own opacity (no second color pass); thermal shimmer
  near lava is a low-strength composite UV offset, off with Reduce motion.
- **Sky modes:** compatibility (v0.6 open sky with clouds), *Roofed* basalt ceiling and *Open*
  ember void; `NETHER_CLOSED` still removes sky, stars, embers and volumetric clouds.
- **Particles:** three shared-wind layers (near sparks, mid ash, far embers) with pixel-angle
  floors against TAA/FXAA shimmer, soul wisps keyed to rendered soul blue, and optional P2 sigils
  in the open sky (off by default).
- **Materials:** slow lava/magma pulse (0.85–1.15), cold basalt/blackstone sheen, obsidian and
  soul-soil tint, netherrack warmth; lava/magma/portal are emissive and tinted by the mood through
  the light field, without a second light.
- Quality gates: embers start at tier 2, ash/wisps/shimmer at tier 3.

## The End

- **Three End moods** with a strength slider: 0 Silent Abyss (compat look), 1 Shattered Aurora and
  2 Molten Genesis.
- **Ether sea and abyssal horizon:** density falls toward near-vacuum above ~160, and fog collapses
  to black below Y=0. Configurable mist density/height and abyss start/depth.
- **Sky layers:** the Silent Eye v2 (corona, prominences, slow pupil, optional accretion ring and
  pulse), magnetic veils, thin chromatic rifts and Eye-lit memory dust. Layers scale with quality
  and are removed below tier 2/3.
- **Materials and arena:** sheen on End stone, purpur, obsidian, chorus and End frame; softer End
  rods; End portal/gateway and frame get localized star-dust bloom; a subtle central-island domain
  multiplier; optional P2 final-image echo (off by default).
- **Fog parity:** vanilla terrain/water, Distant Horizons and Voxy share `ydEndFogFactor` and the
  direction/height-aware `ydSkyFogColorAt`; the sky without the Eye is the fog target.

## Accessibility

- New **Reduce motion** option (`ACCESS_REDUCE_MOTION`, in the Accessibility screen) freezes the
  Eye pupil/pulse, rift pulse, dust breath, echo, lava/magma pulse and disables thermal shimmer.
- All new pulses are slow (well under 3 Hz); no strobe, no full-screen flash. The vanilla End
  flash is unchanged.
- Soul wisps, sigils and echo are conservative defaults (sigils/echo off).

## Iris Additions (optional)

- `shaders/realtime.properties` now lists **58** runtime-safe sliders/switches across water, sky,
  Nether, End and accessibility. Layer switches, mood presets and structural toggles stay out, so a
  realtime change never recompiles a program.
- The pack is complete without the mod: the file is ignored and no shader requires it. DH Textures
  are not included in this release (no supported integration in the current Iris path).

## Fixes

- **End sky crash / wrong fog path:** End `gbuffers` called the Nether fog function; End now calls
  `ydEndFogFactor` in vanilla, DH and Voxy.
- **Invalid `#ifdef A || defined B` in composite shaders** broke static compilation in world and
  Northstar composites; fixed to `#if defined A || defined B`.
- **`textureLod` in GLSL 120** in the Nether composite failed on strict compilers; switched to
  `texture2DLod`.
- **`END_CORE` was a valueless define** (toggle had no effect); it is now a `0/1` option. The dead
  `END_CORE_SCREEN_CENTER` option was removed.
- **Lava/magma/portal emission** was lost when lava moved off ID `10090`; emissive IDs were
  re-audited in `block.properties` and the shader tint table.
- **Mood strength** now applies to palette, tints, layer strengths and light, not only to a few
  multipliers.

- **Distant Horizons, water and reflections (post-v0.7):** fixed DH depth validity guards and
  `dhRenderDistance == 0` fallbacks; DHCP refraction/fallback depth; single underwater fog owner
  (DH terrain no longer treated as sky in `deferred`); SSR camera/edge/range/thickness fixes; SSR
  quality steps monotonic and mapped to all `WATER_REFLECTION_QUALITY` levels; crystal sun glint
  uses `1.0 - hitValid`; submerged cloud reflections disabled in DH water; colour clamp on DH
  write buffers; DH terrain Night Vision, synthetic noise, rain-only darkening and twilight shadow
  fade fixes; DH water parity (sun glow, night dim, SSS, Snell clouds, Fresnel, sun_reflection
  fade, 0.125 fragposition alignment, opaque-only caustics on vanilla targets); root `dh_*`
  wrappers for unknown dimensions (`UNKNOWN_DIM`); dead `deferred5`/`composite6`/`reflection`
  passes and orphan `WATER_FOAM`/`DH_SHADOW_REACH`/`DH_SHADOW_SOFTNESS` options removed.
- **Second cloud layer (Alta+):** optional upper cloud deck with its own controls, shared single
  cloud march, shadow/water/horizon consistency and opaque-interior fix.

## Compatibility

- Minecraft 1.21.x per Iris 1.8.1+ support; tested on 1.21.1 NeoForge (v0.6 era; v0.7 validation
  is static only).
- Iris 1.8.1+ required; Distant Horizons and Voxy supported through the shared fog contract;
  Iris Additions 1.1.x optional.
- Reference GPU: GTX 750 Ti.

## Known issues

- **v0.7 not yet run in game.** QA matrix, p95 measurements, Additions log test and screenshots
  are still pending; see `qa/m15/NOTES.md`.
- **End mood 0 in altitude:** tier E1 reduces mist above Y≈96; exact v0.6 match is only at Y=64
  with `END_DOMAIN=0` (and no threshold crossing).
- **N7 smoke columns, N9 ember storm, DH Textures, Voxy dedicated pass and named mood profiles**
  are not in this release.
- **End sky dust (E5) has no translation parallax** (sky-direction only).
- **Voxy has no block IDs**, so lava pulse and material sheen do not apply to Voxy LOD.
- **Old palette configs** (`END_SKY_PALETTE`, `END_CORE_PALETTE`, `NETHER_EMBER_COLOR_MODE`
  aliases) are re-based on the mood system; old palette configs reset to defaults (shaders cannot
  read old configs). `NETHER_EMBER_COLOR_MODE` 1–4 still override the mood ember palette.
- **Pre-existing lang gaps:** ja_JP lacks 15 cloud/underwater/DH keys; pt_BR has one extra
  pre-existing key. All new v0.7 strings exist in en/pt/ja.
- **Pre-existing validator failures** (150 baseline, 130 left) are environment/legacy symbols
  (`get_cloud`, `isnan`, `dhMaterialId`, `MC_RENDER_STAGE_*`, etc.), not new regressions.

## Rollback

Install `yDream-v0.6.2.zip` (last v0.6 tag) and revert the v0.7 commit. No shader-side config
migration exists, so old options return to their defaults.
