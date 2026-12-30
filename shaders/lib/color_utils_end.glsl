uniform float dayMoment;
uniform float dayMixer;
uniform float nightMixer;

#include "/lib/mythic_common.glsl"
#include "/lib/end_sky.glsl"




float ydEndDomainAt(vec3 worldPos) {
    vec2 d = worldPos.xz;
    float radial = 1.0 - smoothstep(END_DOMAIN_RADIUS * 0.55, END_DOMAIN_RADIUS, length(d));
    float vertical = 1.0 - smoothstep(96.0, 224.0, abs(worldPos.y - 64.0));
    return 1.0 + float(END_DOMAIN) * END_DOMAIN_STRENGTH * 0.55 * radial * vertical;
}



float ydEndAbyssFactor(float worldY) {
    float start = END_ABYSS_START;
    float depth = max(END_ABYSS_DEPTH * mix(1.0, END_MOOD_ABYSS_MULT, END_MOOD_STRENGTH), 1.0);
    float abyss = smoothstep(start - depth, start, worldY);
    return abyss * abyss;
}



float ydEndMistDensity(float worldY) {
    float thin = smoothstep(END_MIST_HEIGHT - 96.0, END_MIST_HEIGHT, worldY);
    return mix(1.0, 0.12, thin) * END_MIST_DENSITY * mix(1.0, END_MOOD_MIST_MULT, END_MOOD_STRENGTH);
}




vec3 ydSkyFogColorAt(vec3 worldDir, float pointY) {
    vec3 sky = ydSkyBase(worldDir);
    float heat = smoothstep(END_COLD_Y, max(END_HOT_Y, END_COLD_Y + 1.0), pointY);
    vec3 atmosphereTint = mix(vec3(0.86, 0.92, 1.04), END_MIST_HIGH_TINT, heat);
    sky *= mix(vec3(1.0), atmosphereTint, clamp(END_VERTICAL_HEAT * 0.5, 0.0, 1.0));
    return sky;
}


vec3 ydSkyFogColor(vec3 worldDir) {
    return ydSkyFogColorAt(worldDir, 64.0);
}

vec3 ydEndFogColor(vec3 skyFog, float abyss) {
    return mix(END_ABYSS_COLOR, skyFog, clamp(abyss, 0.0, 1.0));
}

vec3 ydMediumExtinction(vec3 worldDir) {
    return vec3(0.0015 * END_MIST_DENSITY * mix(1.0, END_MOOD_MIST_MULT, END_MOOD_STRENGTH));
}

float ydMediumDistanceLimit() {
    return 1.0e9;
}




float ydEndFogFactor(float distance, float sight, float worldY, float domain) {
    float d = clamp(distance / max(sight, 1.0), 0.0, 1.0);
    float base = pow(d, 1.45);
    float density = ydEndMistDensity(worldY) * 1.25;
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
