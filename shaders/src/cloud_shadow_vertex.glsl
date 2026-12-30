



vec3 csWorld = (gbufferModelViewInverse * viewPosition).xyz + cameraPosition;
vec3 csLight = normalize((gbufferModelViewInverse * vec4(sunPosition, 0.0)).xyz) * mix(-1.0, 1.0, step(0.5, dayNightMix));

float csShadow = cloud_shadow_amount(csWorld, csLight);
directLightStrength *= 1.0 - csShadow;

omniLight *= 1.0 - csShadow * 0.35;
