# Nether atmosphere

The Nether path is selected by the <code>NETHER</code> define and uses <code>color_utils_nether.glsl</code>, <code>nether_fog.glsl</code> and <code>nether_atmosphere.glsl</code>.

## Fog and visibility

Nether fog is built from a normalized fog hue derived from <code>fogColor</code>, then tinted by <code>NETHER_FOG_TINT</code>. <code>netherFog()</code> mixes toward the hue by 80 percent and applies a fixed luma target so the dimension stays dark. Light and ambient colors use weaker hue mixes through <code>netherLightHue()</code> and <code>netherAmbientHue()</code>.

<code>ydNetherFogFactor()</code> combines distance, sight range, a two-layer height density (<code>ydNetherDensity</code>) and the slow breathing multiplier. <code>NETHER_FOG_DISTANCE</code> either uses the render far plane or a capped sight distance. <code>ydMediumHeat()</code> desaturates distant color toward a warm gray when heat fog is enabled. The same helpers feed vanilla, Distant Horizons and Voxy paths so LOD borders keep matching opacity.

## Moods and colors

<code>NETHER_MOOD</code> selects a preset: 0 Cinder Cathedral, 1 Basalt Vein, 2 Soul Fen, 3 Crimson Forge. <code>NETHER_MOOD_STRENGTH</code> blends the mood palette, fog tint, light tint, density and heat multipliers over the base. <code>NETHER_EMBER_COLOR_MODE</code> overrides ember and glow colors independently.

## Sky modes

<code>NETHER_SKY_MODE</code> selects the generated sky:

- 0 — compatible sky using the standard gradient/horizon glow, with optional custom dimension stars.
- 1 — Ember Void: noisy horizontal ash bands, horizon heat glow and optional ember sigils.
- 2 — basalt roof: layered dark strata with sparse glowing cracks, no stars.

<code>NETHER_CLOSED</code> removes sky, stars, clouds and the volumetric cloud pass, using one fog color for sky and fog. <code>NETHER_SKY_DEPTH</code>, <code>NETHER_OPEN_GLOW</code>, <code>NETHER_HAZE_GLOW</code> and <code>NETHER_STAR_BRIGHTNESS</code> tune the generated layers.

## Motion and particles

<code>ydNetherBreath()</code> runs a slow 180–300 second noise cycle affecting density, glow and ember brightness; it never changes light direction. <code>ydNetherWind()</code> provides a slow gusting direction for sky particles.

Sky embers are analytic cells in direction space (<code>ydNetherParticleLayer</code>) with a pixel-angle floor so they do not alias below one pixel. Composite adds near embers, ash and soul wisps; these are screen-space effect layers gated by the emissive scene, not full volumetric simulation. <code>NETHER_EMBERS</code>, <code>NETHER_ASH</code>, <code>NETHER_SOUL_WISPS</code> and their density controls gate the layers, with quality requirements in <code>config.glsl</code>.

## Heat, lava and materials

<code>NETHER_HEAT_SHIMMER</code> applies a small screen-space displacement in composite, masked by warm scene color and height and disabled by Reduce Motion. <code>NETHER_LAVA_BRIGHTNESS</code>, <code>NETHER_LAVA_YELLOW</code>, <code>NETHER_LAVA_LIGHT</code> and <code>NETHER_LAVA_PULSE</code> control lava/magma emission and lighting. <code>NETHER_MATERIAL_SHEEN</code> adds a viewer-angle sheen to selected Nether materials.

## Current limitations

The baseline has no biome uniform wiring; all Nether biomes share the mood palette. Glowstone, shroomlight and ancient debris use the generic emissive path rather than per-block pulsing.
