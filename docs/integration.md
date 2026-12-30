# Integrations, properties and configuration

## Iris / OptiFine properties

<code>shaders.properties</code> defines:

- screens and option groups shown in the shader options GUI;
- profiles (<code>Potato</code>, <code>Fast</code>, <code>Fancy</code>, <code>Cinematic</code>) that set bundles of options;
- program enablement, including conditional shadowcomp and SMAA passes;
- custom textures, noise and lookup textures;
- computed custom uniforms (day/night mixers, sun elevation, pixel sizes, TAA offsets and related values);
- the colored-light 3D images <code>ydVoxel</code>, <code>ydField</code> and <code>ydFieldCopy</code>.

Required Iris features are <code>CUSTOM_IMAGES</code> and <code>COMPUTE_SHADERS</code>. Optional features are <code>REVERSED_CULLING</code> and <code>BLOCK_EMISSION_ATTRIBUTE</code>. Functional option annotations such as <code>// [0 1]</code> and buffer directives must remain in shader files.

<code>dimension.properties</code> maps <code>world0</code>, <code>world-1</code>, <code>world1</code> and the <code>northstar_*</code> programs to their dimensions. <code>world-1</code> is the Nether, <code>world1</code> is the End. <code>entity.properties</code>, <code>item.properties</code> and <code>block.properties</code> provide IDs used by the shader programs.

## Screens and language

Screens are declared in <code>shaders.properties</code> and localized in <code>shaders/lang/en_US.lang</code>, <code>pt_BR.lang</code> and <code>ja_JP.lang</code>. New options should be added to the matching screen and to all three language files when their labels are user-facing.

<code>realtime.properties</code> lists options that can be changed without recompiling programs. Compile-time options (moods, palette switches, feature defines) must not be added there unless their effect is runtime-safe.

## Distant Horizons

DH programs (<code>dh_terrain</code>, <code>dh_water</code>) share fog, water and material helpers with vanilla terrain. Controls cover normals, color matching/desaturation/brightness, DH shadows, cloud shadows, sun occlusion and shadow distance.

## Voxy

Voxy bindings and shaders use the <code>solid_voxy</code> and <code>water_voxy</code> paths plus <code>voxy.json</code>. They reuse shared atmosphere/water functions so distant geometry blends with vanilla and DH output. Some bindings are disabled via <code>blend.voxy_*.colortex4 = off</code> in <code>shaders.properties</code>.

## Northstar

Northstar dimensions reuse the sky/atmosphere framework with dimension-specific palettes, sun sizes, cloud heights and atmosphere helpers. Their programs are enabled with the same shadow/shadowcomp rules as vanilla dimensions, and the dimension mappings are declared in <code>dimension.properties</code>.

## QA

<code>qa/color_pipeline_check.py</code> and <code>qa/cloud_generators_check.py</code> validate configuration and generator consistency; <code>qa/cloud_field_telemetry.py</code> inspects cloud field outputs. Static checks cannot replace Iris debug views or in-game visual verification.
