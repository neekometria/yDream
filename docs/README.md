# yDream technical documentation

yDream is an Iris/OptiFine shaderpack for Minecraft with dimension-specific atmosphere, deferred terrain lighting, procedural clouds, water optics, colored shadows, temporal antialiasing and a configurable final grade.

## Repository layout

| Path | Responsibility |
| --- | --- |
| <code>shaders/</code> | Entry programs, properties, language files and shared implementation |
| <code>shaders/common/</code> | Per-program fragments and vertices shared by dimensions |
| <code>shaders/lib/</code> | Feature modules included by the common programs |
| <code>shaders/src/</code> | Low-level source helpers |
| <code>shaders/world0/</code>, <code>world-1/</code>, <code>world1/</code>, <code>northstar_*/</code> | Dimension overrides and links |
| <code>shaders/textures/</code> | Procedural noise, celestial textures and SMAA lookup tables |
| <code>qa/</code> | Python consistency and telemetry checks |
| <code>docs/</code> | English subsystem documentation |

## Frame pipeline

The pack runs the standard Iris pass order and keeps the actual work in <code>shaders/common/</code>:

1. **Shadow and shadowcomp** — shadow geometry, shadow-map filtering and, on supported non-Nether/non-End paths, the colored-light voxel field. See [shadows.md](shadows.md).
2. **Prepare** — builds the sky/fog pair per dimension. <code>common/prepare_fragment.glsl</code> writes the display sky, the star/cloud sky and the fog sky into separate buffers; End and Nether add their procedural layers here.
3. **Gbuffers** — terrain, water, entities, hand, sky and weather paths write surface data and the scene color. Material IDs from <code>block.properties</code> select terrain behavior.
4. **Deferred** — <code>deferred.fsh</code> performs AO, scene-space cloud composition, underwater horizon handling and related early effects.
5. **Composite** — <code>composite.fsh</code> performs cloud integration, thermal shimmer, reflections, god rays, Nether particles and the water scene composition.
6. **Composite1** — depth of field, bloom and lens flare.
7. **Composite2** — TAA resolve, history storage and optional motion blur.
8. **Composite4 / Composite5** — optional SMAA edge and weight passes.
9. **Final** — resolves AA (SMAA/CAS/FXAA depending on selected mode), tonemaps, grades, applies outlines/cel shading, vignette, grain, letterbox, anti-banding and color-blind corrections.

Distant Horizons and Voxy replace or supplement the terrain/water paths with LOD programs. They call the same shared fog, material and water helpers so the near/far border stays coherent.

## Configuration model

All user controls live in <code>shaders/lib/config.glsl</code> and are exposed through <code>shaders/shaders.properties</code> screens. Options with a bracketed value list are Iris sliders/selectors. Preprocessor switches such as moods, quality presets and feature toggles are compile-time; runtime-safe sliders are listed in <code>shaders/realtime.properties</code>.

Program enablement, custom uniforms, texture bindings, profiles and screen layout are defined in <code>shaders.properties</code>. Dimension mapping is in <code>dimension.properties</code>.

## Dimension notes

- [Overworld](overworld.md)
- [Nether](nether.md)
- [End](end.md)
- [Water](water.md)
- [Clouds](clouds.md)
- [Shadows and colored light](shadows.md)
- [Post-processing and AA](post-processing.md)
- [Integrations and Iris properties](integration.md)

## Validation

<code>qa/</code> contains Python checks for color and cloud consistency. GLSL stages can be preprocessed or compiled with <code>glslangValidator</code> where supported, but Iris patching, buffer bindings, custom images and GPU behavior still require an in-game check in Minecraft with Iris.
