#include "/lib/config.glsl"

#if defined THE_END
    #include "/lib/color_utils_end.glsl"
#elif defined NETHER
    #include "/lib/color_utils_nether.glsl"
#else
    #include "/lib/color_utils.glsl"
#endif

uniform ivec2 eyeBrightnessSmooth;
uniform mat4 dhProjection;
uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
uniform vec3 sunPosition;
uniform int isEyeInWater;
uniform float dayNightMix;
uniform float far;
uniform float rainStrength;
uniform mat4 gbufferProjectionInverse;
uniform float frameTimeCounter;

#ifdef DISTANT_HORIZONS
    uniform int dhRenderDistance;
#endif

#ifdef UNKNOWN_DIM
    uniform sampler2D lightmap;
#endif

#if defined IS_IRIS && defined THE_END && MC_VERSION >= 12109
    uniform float endFlashIntensity;
#endif

varying vec2 texcoord;
varying vec4 tintColor;
varying vec3 directLightColor;
varying vec3 candleColor;
varying float directLightStrength;
varying vec3 omniLight;
varying vec4 position;
varying vec3 fragposition;
varying vec3 tangent;
varying vec3 binormal;
varying vec3 waterNormal;
varying vec3 zenithSkyColor;
varying vec3 horizonSkyColor;
varying vec3 upVector;
varying float visibleSky;
varying vec2 lmcoord;
varying float blockType;
varying float frogAdjust;
varying float fogSunScatter;
varying float dhVisibleSky;
varying float dhSpecialLight;

#if AA_TYPE > 0
    #include "/src/taa_offset.glsl"
#endif

#include "/lib/basic_utils.glsl"
#include "/lib/luma.glsl"

void main() {
    vec2 eyeBrightSmoothFloat = vec2(eyeBrightnessSmooth);

    #include "/src/basiccoords_vertex_dh.glsl"
    #include "/src/position_vertex_dh.glsl"
    
    // ADICIONE ESTAS LINHAS AQUI: Calcula o vertexRain para a água do DH
    float dhWorldY = (gbufferModelViewInverse * gl_ModelViewMatrix * gl_Vertex).y + cameraPosition.y;
    float vertexRain = getTerrainRain(dhWorldY);

    #include "/src/hi_sky.glsl"
    #include "/src/low_sky.glsl"
    #include "/src/light_vertex_dh.glsl"
    #include "/src/fog_vertex_dh.glsl"

    // Mesma posicao pos-shift usada no gl_Position (position.y -= 0.125),
    // para nao desalinhar surfaceDepth/SSR em 0.125 bloco.
    fragposition = (gbufferModelView * position).xyz;

    binormal = normalize(gbufferModelView[2].xyz);
    tangent = normalize(gbufferModelView[0].xyz);
    waterNormal = normal;

    upVector = normalize(gbufferModelView[1].xyz);

    // Sempre define: no ramo "nao agua" o varying ficava indefinido e o
    // fragment shader decidia por lixo.
    blockType = (dhMaterialId == DH_BLOCK_WATER) ? float(DH_BLOCK_WATER) : 0.0;
}