# Water optics

Water is implemented by the shared modules <code>water_color.glsl</code>, <code>water_medium.glsl</code>, <code>water_body.glsl</code>, <code>water_compose.glsl</code>, <code>water_ssr.glsl</code>, <code>water_dh.glsl</code> and <code>water_voxy.glsl</code>, plus the water gbuffer programs.

## Medium and transmittance

<code>ydr_water_absorption_coeff()</code> defines per-channel absorption scaled by <code>WATER_ABSORPTION</code>. <code>ydr_water_transmittance()</code> applies Beer–Lambert decay to a path length. Separate helpers handle a bounded body thickness and a longer column extinction used for distant water/underwater fog. <code>ydr_water_column_extinction_scalar()</code> gives a scalar density for fog and underwater handling.

The submerged path helper accounts for rays that cross the water surface when the camera is below water, so upward rays use the shorter path to the surface instead of the full ray.

## Surface and scene composition

Water gbuffers write surface depth, normals and layer data. The composite water path resolves surface color, reflection and refraction, applies absorption along the estimated water path, and blends with the underwater medium. The surface thickness used for body tint is clamped to a small block range so thick oceans do not become arbitrarily opaque.

Fresnel weighting blends analytic sky/cloud reflection with refracted scene color. Screen-space reflections have quality tiers through <code>WATER_REFLECTIONS</code> and march length/refinement through <code>WATER_REFLECTION_QUALITY</code>. Screen-space refraction strength is controlled by <code>WATER_REFRACTION_STRENGTH</code>; it is a heuristic screen-space lookup with border fallback, not geometric thickness reconstruction.

## Underwater view

When <code>isEyeInWater == 1</code>, the deferred/composite path applies the underwater medium, depth darkening and a Snell-window mix for upward sky pixels. Optional caustics and underwater snow are Overworld-only layers gated by quality. <code>UNDERWATER_FOG_DENSITY</code>, <code>UNDERWATER_DARKNESS</code>, <code>UNDERWATER_BRIGHTNESS</code> and <code>UNDERWATER_DEEP_THRESHOLD</code> tune the look.

## LOD and reflection integration

Distant Horizons water uses <code>water_dh.glsl</code> with DH depth for underwater fog and SSR distance bounds. Voxy water uses <code>water_voxy.glsl</code>. Both reuse the shared medium helpers so near/far values stay close.

Cloud reflections are added when <code>WATER_REFLECTIONS >= 2</code> and <code>CLOUD_REFLECTION</code> is enabled. Rain ripples and wetness are Overworld weather additions. Configuration presets change the base water color, absorption and reflection quality.
