# Shadows and colored light

Shadow handling combines the vanilla shadow map with optional colored-light voxel transport and screen-space sun occlusion.

## Shadow map

<code>shadow.fsh/vsh</code> render casters into the configured shadow map. <code>SHADOW_CASTING</code> enables the pass; <code>SHADOW_RESOLUTION</code>, <code>SHADOW_DISTANCE</code>, <code>SHADOW_BIAS</code>, <code>SHADOW_FILTER</code> and <code>SHADOW_BLUR</code> control quality and filtering. <code>shadow.culling = reversed</code> is set in <code>shaders.properties</code>, and player casting is enabled with <code>shadowPlayer = true</code>.

<code>shadowcomp.csh</code> runs after shadow rendering when quality is above 0. The pack requires Iris custom images and compute shaders. The colored-light field uses 96³ 3D images: <code>ydVoxel</code> (occupancy/material codes), <code>ydField</code> and <code>ydFieldCopy</code> (ping-pong RGB radiance). Occupancy distinguishes transparent, opaque and colored emitter levels; radiance propagates with exponential loss per block.

The voxel path is enabled for Overworld-like dimensions. <code>YDREAM_RSM_GI</code>, <code>SS_GI</code> and related options expose screen-space GI/reflection variants where supported.

## Sun occlusion and distance

<code>SUN_OCCLUSION</code> blends shadow-map visibility with a limited screen-space trace near the shadow boundary. Fade start/end, steps, reach, softness, bias and angular gates are separate controls. Distant Horizons terrain uses <code>DH_SHADOWS</code>, <code>DH_SHADOW_DISTANCE</code>, <code>DH_SHADOW_STRENGTH</code> and normal bias, with optional cloud shadows and sun-effect occlusion.

## Dimension interaction

Nether and End use their own light colors and do not enable the Overworld colored-light voxel path. Nether light is derived from the fog hue and mood palette. End light is a cold vertical directional term; it has no raking shadow direction. See [nether.md](nether.md) and [end.md](end.md).

## Cost

Shadow resolution, shadow distance, voxel light radius, GI mode and screen-space occlusion steps are the main costs. Profiles reduce or disable shadow casting and SSGI on lower presets.
