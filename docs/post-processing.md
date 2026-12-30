# Post-processing, antialiasing and grading

Post-processing is split across deferred, composite, composite1, composite2, composite4/5 and final passes.

## Early composite

<code>deferred.fsh</code> applies AO, cloud/underwater sky handling and outputs scene color/depth plus coverage data. <code>composite.fsh</code> runs cloud integration, thermal shimmer, god rays, reflections, Nether particle layers and water composition.

## Bloom, DOF and lens flare

<code>composite1.fsh</code> reads the mip-mapped scene color and applies depth of field, bloom and, in Overworld-like dimensions, lens flare. Bloom uses the mip chain with configurable threshold, intensity, night boost, radius, saturation and wide bloom. DOF and bloom are compile-time feature blocks. Lens flare is a UV-space ghost/ring/streak set gated by sun visibility and cloud coverage.

## Temporal AA and motion blur

<code>composite2.fsh</code> performs optional motion blur and TAA resolve. TAA uses a jittered current frame, previous UV reconstruction for sky, clouds, DH LOD and opaque geometry, a YCoCg variance clip, Catmull-Rom history sampling, history age tracking and separate validity for underwater history. Cloud pixels use a stronger motion blend and cloud-distance reprojection.

<code>AA_MODE</code> maps to off, temporal variants (1–3, default 2), SMAA only (4) and SMAA+TAA (5). SMAA runs in composite4 (edge detection) and composite5 (blend weights) when enabled. FXAA is applied in final for the appropriate temporal mode, and CAS sharpening is an alternative final sampler.

## Final grade

<code>final.fsh</code> applies the selected AA resolve, exposure, custom sigmoid tone mapping, contrast, warmth/tint, vibrance, saturation, split toning, cool grade, shadow/highlight offsets, gamma, fade, color-filter presets, highlight rolloff, optional cel shading and outlines, vignette, End echo, film grain, letterbox, anti-banding dither, color-blindness correction and debug views.

The pass also owns buffer format/clear directives for the post chain. Those functional directives are part of the shader contract and must be preserved.

## Accessibility and runtime

<code>ACCESS_REDUCE_MOTION</code> disables or reduces temporal/noise motion effects including End echo, star twinkle, rift pulse and Nether shimmer where implemented. <code>COLOR_BLINDNESS</code> selects a correction matrix. <code>PIXELATION</code>, debug TAA modes and <code>DEBUG_MODE</code> split views are available for inspection.
