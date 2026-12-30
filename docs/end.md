# End atmosphere

The End path is selected by <code>THE_END</code> and uses <code>color_utils_end.glsl</code> and <code>end_sky.glsl</code>.

## Sky stack

<code>prepare_fragment.glsl</code> separates the fog sky from the full sky:

- <code>endSkyGradient()</code> builds the vertical gradient from <code>END_SKY_HORIZON</code> through <code>END_SKY_MID</code> to zenith, darkening toward the void below the horizon, with a horizon glow controlled by <code>END_HORIZON_GLOW</code>.
- <code>endNebulaLayer()</code> adds a tilted, warped nebula band above the horizon. Quality 2 enables the layer and quality 3 adds domain warping and far-haze detail.
- <code>endStarLayer()</code> renders two analytic star scales (fine and hero stars) with density, brightness, color variation and optional twinkle. <code>ACCESS_REDUCE_MOTION</code> disables twinkle.
- <code>endVeilLayer()</code> adds drifting cyan/violet vertical veils at quality 2+.
- <code>endRiftLayer()</code> adds optional thin high-sky rifts at quality 3+.
- <code>endDustLayer()</code> adds optional drifting star silt at quality 3+.

All analytic sky layers use the pixel angle to widen point features and avoid sub-pixel aliasing.

## Domain, fog and abyss

<code>ydEndDomainAt()</code> computes a radial/vertical boost around the camera for sky intensity and haze. <code>ydEndAbyssFactor()</code> ramps fog toward full opacity below <code>END_ABYSS_START</code> over <code>END_ABYSS_DEPTH</code>. <code>ydEndMistDensity()</code> thins density above <code>END_MIST_HEIGHT</code>, while <code>ydSkyFogColorAt()</code> blends a cold-to-warm vertical tint between <code>END_COLD_Y</code> and <code>END_HOT_Y</code>.

<code>ydEndFogFactor()</code> combines distance falloff, mist density, domain boost and abyss masking. Shared helpers are used by terrain, LOD and water callers.

## Palettes and moods

<code>END_SKY_PALETTE</code> selects the base palette (0 Cyan Veil, 1 Violet Abyss, 2 Ash and Ember). <code>END_MOOD</code> selects Cyan Veil, Violet Expanse or Ash Horizon and blends sky, nebula, veil, rift, mist, light tint, abyss and layer strengths over the base through <code>END_MOOD_STRENGTH</code>.

## Materials and light

<code>END_MATERIAL_SHEEN</code> adds viewer-angle sheen on selected End materials. <code>END_PORTAL_BLOOM</code> adds star-dust bloom around portal surfaces. <code>END_SCENE_LIGHT</code> scales the cold directional light, and <code>END_ECHO</code> adds a subtle slow luminance/grain effect in final, disabled by Reduce Motion.

The End directional light currently points straight up (<code>END_LIGHT_DIR = vec3(0.0, 1.0, 0.0)</code>) to match the vertical shadow-map orientation. Block lighting therefore shows mostly top-down contrast rather than raking shadows.

## Current limitations

There is no explicit black-hole or galaxy ring layer, and the sky nebula is procedural noise rather than a simulated lensing field. Light direction is fixed to vertical because changing it without changing shadow-map orientation would break shadow alignment.
