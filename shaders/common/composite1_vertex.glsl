#include "/lib/config.glsl"

varying vec2 texcoord;

#if YDREAM_LENS_FLARE == 1 && !defined THE_END && !defined NETHER && !defined UNKNOWN_DIM
    uniform mat4 gbufferProjection;
    uniform mat4 gbufferModelView;
    uniform vec3 sunPosition;
    uniform vec3 cameraPosition;
    uniform float rainStrength;
    uniform sampler2D depthtex0;
    uniform int isEyeInWater;

    #if defined DISTANT_HORIZONS && DH_OCCLUDE_SUN_EFFECTS == 1
        uniform sampler2D dhDepthTex0;
    #endif

    varying vec2 flareSunUV;
    varying float flareVisibility;

    float flare_sky(vec2 uv) {
        float sky = step(0.9999, texture2DLod(depthtex0, uv, 0.0).r);
        #if defined DISTANT_HORIZONS && DH_OCCLUDE_SUN_EFFECTS == 1
            float dhD = texture2DLod(dhDepthTex0, uv, 0.0).r;
            if (dhD > 0.000001 && dhD < 0.999999) sky = 0.0;
        #endif
        return sky;
    }
#endif

void main() {
    gl_Position = gl_ModelViewProjectionMatrix * gl_Vertex;
    texcoord = gl_MultiTexCoord0.xy;

    #if YDREAM_LENS_FLARE == 1 && !defined THE_END && !defined NETHER && !defined UNKNOWN_DIM
        vec3 sunView = normalize(sunPosition);
        vec4 sunClip = gbufferProjection * vec4(sunView, 0.0);
        float sunFront = step(0.001, sunClip.w);
        flareSunUV = sunClip.xy / max(sunClip.w, 0.001) * 0.5 + 0.5;

        float sunUp = smoothstep(-0.02, 0.10, dot(sunView, normalize(gbufferModelView[1].xyz)));
        vec2 tapCenter = clamp(flareSunUV, vec2(0.02), vec2(0.98));

        float skyTaps = flare_sky(tapCenter);
        skyTaps += flare_sky(tapCenter + vec2(0.012, 0.0));
        skyTaps += flare_sky(tapCenter - vec2(0.012, 0.0));
        skyTaps += flare_sky(tapCenter + vec2(0.0, 0.012));
        skyTaps += flare_sky(tapCenter - vec2(0.0, 0.012));

        float screenEdge = smoothstep(-0.30, 0.04, min(min(flareSunUV.x, 1.0 - flareSunUV.x), min(flareSunUV.y, 1.0 - flareSunUV.y)));
        // Um lens flare é um efeito atmosférico. Conforme a atmosfera afina com
        // a altitude ele deve desaparecer, em vez de "explodir" contra o céu
        // escuro do espaço. O disco do sol continua sendo preservado em prepare.
        float flareAtmosphere = 1.0 - smoothstep(float(ATMOSPHERE_START), float(ATMOSPHERE_END), max(cameraPosition.y, 0.0));
        flareVisibility = sunFront * sunUp * (skyTaps * 0.2) * screenEdge * mix(0.12, 1.0, flareAtmosphere);
        // O lens flare é um efeito atmosférico: sob a água ele deve ser
        // ocluído completamente (a água não escreve depth no depthtex0).
        flareVisibility *= float(isEyeInWater == 0);
    #endif
}