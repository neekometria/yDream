# yDream v0.6.2 — release notes

Texto curado para colar no release do GitHub e no Modrinth (o workflow gera sozinho um changelog de
commits; estas notas substituem esse texto). Versão assumida: a que o workflow criar no push para
`main` (`v0.6.1` é o último tag, então sai `v0.6.2`). Rascunho montado a partir de `v0.6.1..HEAD`:
confira as duas primeiras linhas de Nether/End (elas vêm só das mensagens de commit) antes de publicar.

---

yDream v0.6 closes the **Water & Sky Overhaul**: reworked underwater rendering, a colored voxel light
field and an optional Iris Additions layer. Requires **Iris 1.8.1+**; no OptiFine support.

## Nether and End

- Colored block light works in the Nether and End again: the voxelizer picks emitter blocks back up.
- Nether roof handling restored (open/closed variant), with the matching option entries and lang
  strings in en/ja/pt-BR.
- End sky uses the pack palette with Distant Horizons installed instead of failing to compile.

## Water and clouds

- Water color/medium tuning plus volumetric cloud and fog changes from the v0.6 cycle.

## Fixes

- **End + DH crashed the whole shader pack.** `world1/dh_terrain.fsh` referenced `ZENITH_DAY_COLOR`
  without including the End color utils (`C1503`); Iris disconnected the pack with *The shaderpack
  failed to load!*. It now uses the End palette macro the config already defines.
- **TAA kept the old scene after a teleport.** The reprojected history had no camera discontinuity
  test, so a jump reused the previous screen for a few frames. History is now discarded when the
  camera moves more than 16 blocks in one frame.

## Performance

- Colored light field: with the camera standing still the propagation kernel now runs at half rate
  (the odd frame replicates the ping-pong buffer), which removes most of the compute cost when
  nothing moves.
- Voxel stamp pass: one atlas fetch per pixel instead of two.

## Iris Additions (optional)

- New `shaders/realtime.properties`: 29 curated sliders across water, sky, Nether and End that apply
  while the world renders, with no pack reload. Options that switch a layer stay out of that list.
- The pack is complete without the mod: the file is ignored, and nothing in the shaders requires it.

## Known issues

- **Waterline transition is binary.** `isEyeInWater` is used directly, so crossing the surface swaps
  the underwater medium in one frame (no smooth band yet).
- **Indoor colored light can bleed through walls** where the voxelizer has no solidity mask beyond
  depth.
- **Nether lava light is applied twice** (emitter seed and light base), so lava sources read hotter
  than intended.
- **Underwater TAA** has no dedicated history rejection.
- **Fog sun sign diverges** between the vanilla and Distant Horizons fog paths near twilight.

## Compatibility

- Minecraft 1.21.x per Iris 1.8.1+ support; tested on 1.21.1 NeoForge.
- Iris 1.8.14-beta.1, Sodium 0.8.14-beta.3, Distant Horizons 3.3.3, Iris Additions 1.1.0 (optional).
- Reference GPU: GTX 750 Ti.