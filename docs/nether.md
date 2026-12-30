# Nether atmosphere

The Nether path is selected by the <code>NETHER</code> define and uses <code>color_utils_nether.glsl</code>, <code>nether_fog.glsl</code> and <code>nether_atmosphere.glsl</code>.

## Fog and visibility

Nether fog is built from a normalized fog hue derived from <code>fogColor</code>, passed through <code>netherBiomeHue()</code>, then tinted by <code>NETHER_FOG_TINT</code>. <code>netherFog()</code> mixes toward the hue by 80 percent and applies a fixed luma target so the dimension stays dark. Light and ambient colors use weaker hue mixes through <code>netherLightHue()</code> and <code>netherAmbientHue()</code>. <code>NETHER_BIOME_GRADING</code> enables the biome tint, density and soul-wisp/ash weights; <code>NETHER_FILL</code> and the light/ambient luma targets are kept low to deepen shadow contrast.

<code>ydNetherFogFactor()</code> combines distance, sight range, a two-layer height density (<code>ydNetherDensity</code>), the slow breathing multiplier and <code>netherBiomeDensity()</code>. <code>NETHER_FOG_DISTANCE</code> either uses the render far plane or a capped sight distance. <code>ydMediumHeat()</code> desaturates distant color toward a warm gray when heat fog is enabled. The same helpers feed vanilla, Distant Horizons and Voxy paths so LOD borders keep matching opacity.

## Biome grading

<code>shaders.properties</code> derives four smoothed float uniforms from the Iris <code>biome</code> uniform using the 1.21.1 vanilla biome registration IDs: Warped Forest 55, Crimson Forest 56, Soul Sand Valley 57 and Basalt Deltas 58. With <code>NETHER_BIOME_GRADING</code> on:

- Basalt Deltas: ashy grey fog and light, denser fog and stronger ash.
- Warped Forest: turquoise fog/light and denser fog.
- Crimson Forest: deep red dust fog/light.
- Soul Sand Valley: cold ghostly blue fog/light, denser fog and stronger soul wisps.
- Nether Wastes: keeps the tuned <code>fogColor</code> hue.

The weights blend into <code>netherBiomeHue()</code> (used by fog, light and ambient) and fade over 3 seconds through Iris <code>smooth()</code>. Modded biomes take the base palette, and the numeric IDs follow registry load order; if a mod or future Minecraft version changes that order, the weights fall back to the default Nether palette because unmatched IDs produce zero weights.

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

<code>NETHER_HEAT_SHIMMER</code> applies a small screen-space displacement in composite, masked by warm scene color and height and disabled by Reduce Motion. <code>NETHER_LAVA_BRIGHTNESS</code>, <code>NETHER_LAVA_YELLOW</code>, <code>NETHER_LAVA_LIGHT</code> and <code>NETHER_LAVA_PULSE</code> control lava/magma emission and lighting. <code>NETHER_MATERIAL_SHEEN</code> adds a viewer-angle wet sheen to basalt, blackstone, obsidian, soul soil, netherrack and quartz; Renderer block IDs 10464–10466 classify glowstone/shroomlight, ancient debris and quartz separately in <code>block.properties</code>. Glowstone and shroomlight (10464) pulse their emission and emitter tint; ancient debris (10465) gets a warm ember tint and pulse; quartz uses <code>ENTITY_NETHER_QUARTZ</code> for its sheen. Pulsing listens to Reduce Motion to hold steady. These block-level pulses apply to the vanilla terrain shader, not the Distant Horizons or Voxy LOD paths.

## Current limitations

Biome grading reads only the biome at the player position through Iris's <code>biome</code> uniform, so transitions are screen-wide rather than per-vertex. Voxy colored-light/voxel and Distant Horizons paths do not run the dedicated per-block pulse or sheen code. Heat shimmer and particle layers remain analytic screen-space effects, not volumetric simulation.
