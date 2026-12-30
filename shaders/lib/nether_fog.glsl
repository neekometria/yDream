#ifndef YDREAM_NETHER_FOG_INCLUDED
#define YDREAM_NETHER_FOG_INCLUDED

uniform float ydBiomeWarpedForest;
uniform float ydBiomeCrimsonForest;
uniform float ydBiomeSoulSandValley;
uniform float ydBiomeBasaltDeltas;

#if YDREAM_COLOR_STYLE == 0
    #define NETHER_FOG_LUMA 0.060
#elif YDREAM_COLOR_STYLE == 2 || YDREAM_COLOR_STYLE == 3
    #define NETHER_FOG_LUMA 0.062
#else
    #define NETHER_FOG_LUMA 0.080
#endif

vec3 netherHue(vec3 rawFog) {
    float rawLuma = max(dot(rawFog, vec3(0.2126, 0.7152, 0.0722)), 0.004);
    return clamp(rawFog / rawLuma, vec3(0.20), vec3(4.0));
}

vec3 netherBiomeHue(vec3 baseHue) {
    float basalt = clamp(ydBiomeBasaltDeltas, 0.0, 1.0);
    float warped = clamp(ydBiomeWarpedForest, 0.0, 1.0);
    float crimson = clamp(ydBiomeCrimsonForest, 0.0, 1.0);
    float soul = clamp(ydBiomeSoulSandValley, 0.0, 1.0);
    float total = clamp(basalt + warped + crimson + soul, 0.0, 1.0);
    vec3 target = baseHue * (1.0 - total)
        + vec3(0.90, 0.93, 0.96) * basalt
        + vec3(0.30, 1.00, 0.84) * warped
        + vec3(1.00, 0.22, 0.18) * crimson
        + vec3(0.38, 0.64, 1.00) * soul;
    return mix(baseHue, target, NETHER_BIOME_GRADING);
}

float netherBiomeDensity() {
    return 1.0 + NETHER_BIOME_GRADING * (
        0.20 * ydBiomeBasaltDeltas
        + 0.10 * ydBiomeSoulSandValley
        + 0.12 * ydBiomeWarpedForest
        + 0.08 * ydBiomeCrimsonForest
    );
}

vec3 netherFog(vec3 rawFog) {
    return mix(vec3(1.0), netherBiomeHue(netherHue(rawFog)), 0.80) * NETHER_FOG_LUMA * NETHER_FOG_TINT;
}

#endif
