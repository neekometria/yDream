uniform float dayMoment;
uniform float dayMixer;
uniform float nightMixer;

#include "/lib/mythic_common.glsl"

// Contrato de paridade ceu/nevoa do End (M5): mesma cor que o finalcolor ja
// usava, agora em um lugar so. Mood 0 = visual da v0.6.
// shortcut: o finalcolor nao recebe a direcao do raio, entao a nevoa usa o
// zenite; troca quando o End tiver nevoa com densidade propria (M11).
vec3 ydSkyFogColor(vec3 worldDir) {
 return END_SKY_ZENITH;
}

#if YDREAM_COLOR_STYLE == 0
    #define OMNI_TINT 0.45
    #define LIGHT_SUNSET_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)
    #define LIGHT_DAY_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)
    #define LIGHT_NIGHT_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)

    #define ZENITH_SUNSET_COLOR END_SKY_ZENITH
    #define ZENITH_DAY_COLOR END_SKY_ZENITH
    #define ZENITH_NIGHT_COLOR END_SKY_ZENITH

    #define HORIZON_SUNSET_COLOR END_SKY_HORIZON
    #define HORIZON_DAY_COLOR END_SKY_HORIZON
    #define HORIZON_NIGHT_COLOR END_SKY_HORIZON
#elif YDREAM_COLOR_STYLE == 2 || YDREAM_COLOR_STYLE == 3
    #define OMNI_TINT 0.42
    #define LIGHT_SUNSET_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)
    #define LIGHT_DAY_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)
    #define LIGHT_NIGHT_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)

    #define ZENITH_SUNSET_COLOR END_SKY_ZENITH
    #define ZENITH_DAY_COLOR END_SKY_ZENITH
    #define ZENITH_NIGHT_COLOR END_SKY_ZENITH

    #define HORIZON_SUNSET_COLOR END_SKY_HORIZON
    #define HORIZON_DAY_COLOR END_SKY_HORIZON
    #define HORIZON_NIGHT_COLOR END_SKY_HORIZON
#else
    #define OMNI_TINT 0.52
    #define LIGHT_SUNSET_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)
    #define LIGHT_DAY_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)
    #define LIGHT_NIGHT_COLOR (vec3(0.190, 0.095, 0.045) * END_SCENE_LIGHT)

    #define ZENITH_SUNSET_COLOR END_SKY_ZENITH
    #define ZENITH_DAY_COLOR END_SKY_ZENITH
    #define ZENITH_NIGHT_COLOR END_SKY_ZENITH

    #define HORIZON_SUNSET_COLOR END_SKY_HORIZON
    #define HORIZON_DAY_COLOR END_SKY_HORIZON
    #define HORIZON_NIGHT_COLOR END_SKY_HORIZON
#endif


#define CANDLE_BASELIGHT vec3(0.135, 0.175, 0.205)

#include "/lib/day_blend.glsl"

#if VOL_LIGHT == 1 || (VOL_LIGHT == 2 && defined SHADOW_CASTING)
    #define FOG_DENSITY (1.0 * YDREAM_HAZE)
#else
    #define FOG_DAY (1.0 * YDREAM_HAZE)
    #define FOG_SUNSET (1.0 * YDREAM_HAZE)
    #define FOG_NIGHT (1.0 * YDREAM_HAZE)
#endif

#include "/lib/color_conversion.glsl"

#include "/lib/water_color.glsl"
