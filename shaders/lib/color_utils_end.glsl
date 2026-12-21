uniform float dayMoment;
uniform float dayMixer;
uniform float nightMixer;

#include "/lib/mythic_common.glsl"
#include "/lib/end_sky.glsl"

// Contrato de paridade ceu/nevoa do End (M5/M10/M11). Terreno vanilla, agua,
// LOD do DH e Voxy chamam estas funcoes com a mesma direcao e altura; o alvo
// da nevoa e exatamente a cor do ceu atras do pixel (sem o Olho).
float ydEndDomainAt(vec3 worldPos) {
    vec2 d = worldPos.xz;
    float radial = 1.0 - smoothstep(END_DOMAIN_RADIUS * 0.55, END_DOMAIN_RADIUS, length(d));
    float vertical = 1.0 - smoothstep(96.0, 224.0, abs(worldPos.y - 64.0));
    return 1.0 + float(END_DOMAIN) * END_DOMAIN_STRENGTH * 0.55 * radial * vertical;
}

// E6: 1 acima de END_ABYSS_START, 0 depois de END_ABYSS_DEPTH abaixo dele.
// A nevoa satura em preto e o horizonte some, sem tela preta de um instante.
float ydEndAbyssFactor(float worldY) {
    float start = END_ABYSS_START;
    float depth = max(END_ABYSS_DEPTH * mix(1.0, END_MOOD_ABYSS_MULT, END_MOOD_STRENGTH), 1.0);
    return smoothstep(start - depth, start, worldY);
}

// E1: nevoa/eter por altitude. Em Y=64 com densidade 1 devolve a curva antiga;
// acima de END_MIST_HEIGHT a densidade cai para ~0.12 (quase vacuo).
float ydEndMistDensity(float worldY) {
    float thin = smoothstep(END_MIST_HEIGHT - 96.0, END_MIST_HEIGHT, worldY);
    return mix(1.0, 0.12, thin) * END_MIST_DENSITY * mix(1.0, END_MOOD_MIST_MULT, END_MOOD_STRENGTH);
}

// Inclinacao vertical propria do End: frio embaixo, mais claro/frio em cima.
// Usa END_MIST_HIGH_TINT (definido no config) em vez de um tom quente fixo, para
// nao lavar o ceu com ambar; o calor fica so nos acentos do mood 2.
vec3 ydSkyFogColorAt(vec3 worldDir, float pointY) {
    vec3 sky = ydSkyBase(worldDir);
    float heat = smoothstep(END_COLD_Y, max(END_HOT_Y, END_COLD_Y + 1.0), pointY);
    vec3 atmosphereTint = mix(vec3(0.86, 0.92, 1.04), END_MIST_HIGH_TINT, heat);
    sky *= mix(vec3(1.0), atmosphereTint, clamp(END_VERTICAL_HEAT * 0.5, 0.0, 1.0));
    return sky;
}

// Compat: chamadas genericas sem altura usam o plano da ilha (Y=64).
vec3 ydSkyFogColor(vec3 worldDir) {
    return ydSkyFogColorAt(worldDir, 64.0);
}

vec3 ydMediumExtinction(vec3 worldDir) {
    return vec3(0.0015 * END_MIST_DENSITY * mix(1.0, END_MOOD_MIST_MULT, END_MOOD_STRENGTH));
}

float ydMediumDistanceLimit() {
    return 1.0e9;
}

// Fator de nevoa do End. Mesma formula no vanilla, DH e Voxy. Em Y=64 e
// densidade 1 isto e pow(d,1.6), igual ao End da v0.6; abaixo de Y=0 a
// opacidade vai a 1 (abismo) e o alvo da nevoa vai a preto.
float ydEndFogFactor(float distance, float sight, float worldY, float domain) {
    float d = clamp(distance / max(sight, 1.0), 0.0, 1.0);
    float base = pow(d, 1.6);
    float density = ydEndMistDensity(worldY);
    density *= mix(1.0, clamp(domain, 1.0, 2.0), 0.20);
    float mist = 1.0 - pow(clamp(1.0 - base, 0.0, 1.0), max(density, 0.0));
    float abyss = ydEndAbyssFactor(worldY);
    return mix(1.0, mist, abyss);
}

#if YDREAM_COLOR_STYLE == 0
    #define OMNI_TINT 0.45
    #define LIGHT_SUNSET_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)
    #define LIGHT_DAY_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)
    #define LIGHT_NIGHT_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)

    #define ZENITH_SUNSET_COLOR END_SKY_ZENITH
    #define ZENITH_DAY_COLOR END_SKY_ZENITH
    #define ZENITH_NIGHT_COLOR END_SKY_ZENITH

    #define HORIZON_SUNSET_COLOR END_SKY_HORIZON
    #define HORIZON_DAY_COLOR END_SKY_HORIZON
    #define HORIZON_NIGHT_COLOR END_SKY_HORIZON
#elif YDREAM_COLOR_STYLE == 2 || YDREAM_COLOR_STYLE == 3
    #define OMNI_TINT 0.42
    #define LIGHT_SUNSET_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)
    #define LIGHT_DAY_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)
    #define LIGHT_NIGHT_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)

    #define ZENITH_SUNSET_COLOR END_SKY_ZENITH
    #define ZENITH_DAY_COLOR END_SKY_ZENITH
    #define ZENITH_NIGHT_COLOR END_SKY_ZENITH

    #define HORIZON_SUNSET_COLOR END_SKY_HORIZON
    #define HORIZON_DAY_COLOR END_SKY_HORIZON
    #define HORIZON_NIGHT_COLOR END_SKY_HORIZON
#else
    #define OMNI_TINT 0.52
    #define LIGHT_SUNSET_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)
    #define LIGHT_DAY_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)
    #define LIGHT_NIGHT_COLOR (END_LIGHT_COLOR * END_SCENE_LIGHT * END_LIGHT_TINT)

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
