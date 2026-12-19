// Cloud shadows for the real chunks. The shared field lives in
// /lib/cloud_shadow.glsl, which is included at global scope by
// solid_blocks_vertex.glsl so both the chunks and the LOD terrain use exactly
// the same pattern.
vec3 csWorld = (gbufferModelViewInverse * viewPosition).xyz + cameraPosition;
vec3 csLight = normalize((gbufferModelViewInverse * vec4(sunPosition, 0.0)).xyz) * mix(-1.0, 1.0, step(0.5, dayNightMix));

float csShadow = cloud_shadow_amount(csWorld, csLight);
directLightStrength *= 1.0 - csShadow;
// Ambient sky light is partly blocked under the cloud too; candle light stays.
omniLight *= 1.0 - csShadow * 0.35;
