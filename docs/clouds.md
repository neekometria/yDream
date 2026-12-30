# Procedural clouds and shadows

Clouds are implemented by <code>cloud_noise.glsl</code>, <code>cloud_coverage.glsl</code>, <code>cloud_palette.glsl</code>, <code>cloud_shadow.glsl</code> and <code>volumetric_clouds.glsl</code>. The system is shared by sky preparation, deferred depth-aware cloud composition, water reflection and distance paths.

## Density field and layers

<code>cloud_natural_512_R_8bit.png</code> (bound as <code>gaux2</code>) supplies the base noise texture. The cloud field blends generator regimes, applies a detail erosion layer and uses a bounded lower cloud deck with an optional upper layer (<code>CLOUD_UPPER_LAYER</code>, gap, thickness, sparsity, density and brightness). Lower-layer bounds come from <code>CLOUD_PLANE</code>/<code>CLOUD_PLANE_SUP</code> around the configured center height.

<code>cloud_coverage.glsl</code> derives daily coverage from the ten-day configuration table and the current world day/time. <code>CLOUD_TYPE</code>, density, sparsity, pattern scale and detail strength adjust the field. The Nether has a separate lower cloud-height control for compatible cloud mode.

## Marching and lighting

<code>cloud_layer_entry()</code> intersects the layer and returns the occupied ray segment; integration is bounded by <code>CLOUD_MARCH_MAX</code> and scene/DH depth. Step counts are scaled by quality and <code>PERF_CLOUDS</code>. Phase lighting uses a Henyey–Greenstein lobe mixed with an isotropic term via <code>CLOUD_PHASE_G</code> and <code>CLOUD_PHASE_STRENGTH</code>. Light marches sample density along the sun direction with extinction and sun extinction constants, and palette code applies day/night color and haze.

The output stores coverage and a distance code in <code>colortex6</code>. Composite2 reads this for cloud-aware TAA reprojection, and the lens-flare path uses coverage to fade the flare behind clouds.

## Cloud shadows and reflections

<code>cloud_shadow.glsl</code> projects the same coverage field onto the ground for terrain cloud shadows; strength is controlled by <code>CLOUD_GROUND_SHADOWS</code> and <code>CLOUD_SHADOW_STRENGTH</code>. Distant Horizons can apply cloud shadows through <code>DH_CLOUD_SHADOWS</code>. Water can sample the cloud field for reflections when cloud reflection is enabled.

## Known limits

Cloud marching is single-scattering with a small light march, not a multiscatter volume. Temporal reuse is handled indirectly through the scene TAA history rather than a dedicated cloud history buffer. The Nether and End do not use the full Overworld cloud system except for compatible-mode sky behavior.
