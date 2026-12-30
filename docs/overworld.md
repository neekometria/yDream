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

## Fog and aerial perspective

<code>fog_atmosphere.glsl</code> provides analytic distance and height fog shared by vanilla, Distant Horizons and Voxy. Distance fog builds a Beer–Lambert factor from a normalized range, <code>FOG_ADJUST</code>, sky visibility and rain, starting after <code>FOG_START_DISTANCE</code>. Rain pulls the fog start distance to a quarter, raises the near-field density and triples the distance fog density in both the analytic and volumetric paths. When ground fog is enabled, its density is integrated analytically from the camera height to the surface height instead of using a per-vertex height sample. Fog color comes from the horizon-aware sky buffer, and <code>AERIAL_PERSPECTIVE</code> blends distant terrain toward it using <code>AERIAL_PERSPECTIVE_DISTANCE</code> and <code>AERIAL_PERSPECTIVE_STRENGTH</code>. <code>YDREAM_HAZE</code> controls the horizon-to-zenith sky blend that feeds the fog color.

The quality tiers layer the fog systems. Low (<code>YDREAM_QUALITY</code> 0–1) uses the analytic distance and ground-height fog. Medium (2) adds static world-space noise and aerial perspective. High (3) switches the overworld to System B: <code>world0/composite3</code> renders a half-resolution raymarched volumetric pass into <code>colortex12</code> using analytic distance and height density, optional noise, Henyey–Greenstein directional scattering and sky-derived fog color. Ultra (4–5) adds System C: temporal reprojection with previous-frame matrices, blue-noise jitter, shadow-map visibility and a multiple-scattering approximation. The final pass performs depth-aware 4-tap bilateral upsampling from the half-resolution buffer and composites premultiplied in-scatter/transmittance over non-water, non-sky scene pixels before exposure and tone mapping. Non-overworld dimensions keep their existing fog, and the analytic System A path remains the Low/Medium fallback.

## Distance and other dimensions

Distant Horizons uses <code>dh_terrain</code> and <code>dh_water</code> with color matching, normals, shadows and cloud shadows. Voxy uses the <code>solid_voxy</code> and <code>water_voxy</code> paths. The Northstar dimensions reuse the sky/atmosphere framework with their own palettes and sun scales, defined under <code>shaders/northstar_*/</code> and <code>planet_atmosphere.glsl</code>.
