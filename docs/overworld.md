# Overworld atmosphere

The Overworld path uses <code>color_utils.glsl</code>, <code>sky.glsl</code>, <code>cloud_*.glsl</code>, <code>water_*.glsl</code> and the shared lighting code.

## Sky and weather

<code>prepare.fsh</code> builds a gradient from horizon to zenith using the configured palette, then adds sun/moon glow, the sun disk when enabled, HDRI-based sun/moon disks, twilight bands, aurora, stars and cloud-compatible sky output. The <code>ATMOSPHERE_LAYER</code> group thins the sky above a configured altitude so high climbs darken toward space while emissive sky elements remain.

Rain strength, wetness, temperature and biome precipitation drive weather effects. <code>shaders.properties</code> supplies computed custom uniforms for day/night mixers, sun elevation, transition smoothing and aurora biome fade. Vanilla clouds are disabled for the procedural cloud path and re-enabled only when the cloud mode selects vanilla rendering.

## Lighting and surfaces

Terrain uses shadow maps, ambient occlusion, optional SSGI, colored block light and emissive material handling. Material IDs in <code>block.properties</code> classify terrain into families such as grass, leaves, ores, water, portals and emissive blocks. PBR controls can supply normal/specular/emission detail from LabPBR or integrated resource data when enabled.

Rain wetness, waving vegetation strength and speed are separate controls. The wave path uses vertex animation driven by the configured strength and time.

## Water and clouds

The shared water optics and procedural cloud systems are documented in [water.md](water.md) and [clouds.md](clouds.md). Overworld-only additions include rain ripples, underwater caustics/snow, SSR cloud reflections and lens flare occlusion by clouds.

## Distance and other dimensions

Distant Horizons uses <code>dh_terrain</code> and <code>dh_water</code> with color matching, normals, shadows and cloud shadows. Voxy uses the <code>solid_voxy</code> and <code>water_voxy</code> paths. The Northstar dimensions reuse the sky/atmosphere framework with their own palettes and sun scales, defined under <code>shaders/northstar_*/</code> and <code>planet_atmosphere.glsl</code>.
