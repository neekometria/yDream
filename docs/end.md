# End atmosphere

The End path is selected by <code>THE_END</code> and uses <code>color_utils_end.glsl</code> and <code>end_sky.glsl</code>.

## Sky stack

<code>prepare_fragment.glsl</code> separates the fog sky from the full sky:

- <code>endSkyGradient()</code> builds the vertical gradient from <code>END_SKY_HORIZON</code> through <code>END_SKY_MID</code> to zenith, darkening toward <code>END_SKY_VOID</code> below the horizon, with a horizon glow controlled by <code>END_HORIZON_GLOW</code>.
- <code>endNebulaLayer()</code> adds a tilted, warped nebula band above the horizon. Quality 2 enables the layer and quality 3 adds domain warping and far-haze detail.
- <code>endStarLayer()</code> renders dense fine stars and rare hero stars with density, brightness, silver-violet color variation and optional twinkle. <code>ACCESS_REDUCE_MOTION</code> disables twinkle.
- <code>endGalaxyRingLayer()</code> adds a black-hole shadow with an anti-aliased core, thin photon rim and tilted noisy galaxy ring at quality 2+. It returns an occlusion mask and additive singularity color; <code>prepare_fragment.glsl</code> applies the mask to all earlier sky layers before adding the ring. The swirl and pulse hold still with <code>ACCESS_REDUCE_MOTION</code>.
- <code>endVeilLayer()</code> adds drifting indigo/violet vertical veils at quality 2+.
- <code>endRiftLayer()</code> adds optional thin high-sky rifts at quality 3+.
- <code>endDustLayer()</code> adds optional drifting star silt at quality 3+.

All analytic sky layers use the pixel angle to widen point features and avoid sub-pixel aliasing.

## Domain, fog and abyss

<code>ydEndDomainAt()</code> computes a radial/vertical boost around the camera for sky intensity and haze. <code>ydEndFogColor()</code> blends between <code>END_ABYSS_COLOR</code> and the vertical sky fog so the lower void closes into dark indigo instead of pure black. <code>ydEndAbyssFactor()</code> squares the smoothstep ramp below <code>END_ABYSS_START</code> over <code>END_ABYSS_DEPTH</code>, making abyss fog close faster. <code>ydEndMistDensity()</code> thins density above <code>END_MIST_HEIGHT</code>, while <code>ydSkyFogColorAt()</code> blends a cold-to-warm vertical tint between <code>END_COLD_Y</code> and <code>END_HOT_Y</code>.

<code>ydEndFogFactor()</code> combines a steeper distance falloff, increased mist density, domain boost and abyss masking. Shared helpers are used by terrain, LOD, water and Voxy callers.

## Palettes and moods

<code>END_SKY_PALETTE</code> selects the base palette (0 Cosmic Indigo, 1 Violet Abyss, 2 Ash and Ember). Palette 0 uses deep indigo zenith and mid tones, violet nebula and purple horizon glow. <code>END_MOOD</code> selects Cosmic Indigo (base), Violet Expanse or Ash Horizon and blends sky, nebula, veil, rift, mist, light tint, abyss and layer strengths over the base through <code>END_MOOD_STRENGTH</code>.

## Materials and light

<code>END_MATERIAL_SHEEN</code> adds viewer-angle Fresnel sheen and tuned gloss: glassy obsidian and portal frames, chalky desaturated End stone, and softer purpur/chorus highlights. <code>END_PORTAL_BLOOM</code> adds star-dust bloom around portal surfaces. Terrain materials for chorus, purpur and emissive blocks (including end rods) receive an additive cool ethereal glow with a slow pulse that holds still with Reduce Motion. Entity glow adds pulsing cool emission on ender pearls, eyes of ender, end crystal and bright enderman eye pixels.

<code>END_LIGHT_COLOR</code> is a silver-violet directional light scaled by <code>END_SCENE_LIGHT</code>, and <code>END_AMBIENT_FILL</code> adds a hemisphere-aware ambient fill so shadowed faces keep violet detail without flattening lit stone. <code>END_ECHO</code> adds a subtle slow luminance/grain effect in final, disabled by Reduce Motion.

The End directional light points straight up (<code>END_LIGHT_DIR = vec3(0.0, 1.0, 0.0)</code>) to match the vertical shadow-map orientation. End shadows use a tighter blur radius than the other dimensions for sharper falls, but block lighting still shows mostly top-down contrast rather than raking shadows.

## Current limitations

The black-hole ring is an analytic sky layer with noise swirl rather than a simulated lensing field, and it is fixed in world direction so it appears in one region of the sky. Light direction is fixed to vertical because changing it without changing shadow-map orientation would break shadow alignment. Visual appearance and Iris GPU behavior were not verified in-game.
