// Shared cloud noise helpers.
//
// The cloud is a real density field now, not a height map: a column has a
// coverage (0..1) and a thickness, and the 3D density inside the column is a
// flat base + rounded top modulated by 3D erosion noise. Every consumer (sky
// march, light march, cloud shadows) reads this same field, so the shadows and
// the lit shape match.
#ifndef YDREAM_CLOUD_NOISE_INCLUDED
#define YDREAM_CLOUD_NOISE_INCLUDED

#include "/lib/cloud_coverage.glsl"

// Sampler do ruído de nuvem. Usa o alias gaux2 (colortex5): desde que o
// reflexo da água saiu do composite6, o c5 não é mais registro de superfície,
// e o binding por TEXTURA (texture.<stage>.gaux2) é o caminho comprovado nesta
// versão do Iris. Nomes arbitrários (ex.: cloudNoise) não renderizaram as
// nuvens do céu no deferred. Cada programa que usa este include declara gaux2.
#ifndef YDREAM_CLOUD_NOISE_TEX
#define YDREAM_CLOUD_NOISE_TEX gaux2
#endif

vec2 cloud_noise_uv(vec2 p) {
    return vec2(p.x * 0.8 - p.y * 0.6, p.x * 0.6 + p.y * 0.8);
}

// Bounded per-bank variation: a displacement of the noise coordinates, not a
// speed, so the layer keeps advecting as one coherent field.
vec2 cloud_warp(vec2 posXZ) {
    vec2 q = posXZ * CLOUD_WIND_SCALE;
    float a = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q + vec2(0.37, 0.71), 0.0).r - 0.5;
    float b = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q + vec2(0.83, 0.19), 0.0).r - 0.5;
    float phase = frameTimeCounter * CLOUD_WIND_TIME + a * 6.2831853;
    vec2 wobble = vec2(sin(phase), cos(phase * 0.73 + b * 6.2831853));
    return (vec2(a, b) * 2.0 + wobble * 0.5) * CLOUD_WIND_AMP;
}

// Raw two-octave field at a horizontal world position (0..1). The second
// octave is rotated and scaled to break the diagonal symmetry of the tile.
float cloud_field_raw(vec2 posXZ, float lod) {
    vec2 warp = cloud_warp(posXZ);
    float time = frameTimeCounter;
    vec2 p1 = posXZ * CLOUD_NOISE_SCALE + time * CLOUD_HI_FACTOR + warp;
    vec2 p2 = cloud_noise_uv(posXZ) * (CLOUD_NOISE_SCALE * 1.7) + time * CLOUD_LOW_FACTOR * 1.2 + warp;
    float base = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p1, lod).r;
    float detail = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p2, lod).r;
    return mix(base, detail, CLOUD_DETAIL_WEIGHT);
}

// 3D value noise from the 2D texture: the height is folded into the horizontal
// coordinates, so vertical slices do not repeat. Drift matches the layer's
// world speed (the erosion scale is CLOUD_EROSION_SCALE / CLOUD_NOISE_SCALE
// tiles apart).
float cloud_erosion(vec3 p) {
    float drift = frameTimeCounter * CLOUD_HI_FACTOR * 3.0;
    // Vertical slope ~1 tile per 800 blocks: a 200-block tower spans a
    // meaningful part of the noise, so billows vary with height instead of
    // being a constant 2D silhouette extruded upward.
    vec2 q = vec2(p.x + p.y * 1.4, p.z + p.y * 1.9) * CLOUD_EROSION_SCALE
        + vec2(drift, drift * 0.6);
    float a = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q, 0.0).r;
    float b = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q * 2.1 + vec2(0.37, 0.71), 0.0).r;
    return a * 0.65 + b * 0.35;
}

// Column at posXZ: .x coverage (0..1), .y thickness fraction (0.10..1).
// umbral is the raw field threshold (cloud_daily_umbral / CLOUD_BASE_UMBRAL).
// Bigger banks grow taller than small puffs, which is what makes flat cumulus
// read as individual heaps instead of a slab.
vec2 cloud_column(vec2 posXZ, float umbral, bool upper) {
    vec2 p = posXZ + (upper ? vec2(4171.0, 2833.0) : vec2(0.0));
    float raw = cloud_field_raw(p, 2.0);
    float cov = smoothstep(umbral, umbral + 0.035, raw);
    float thick = smoothstep(umbral, umbral + (upper ? 0.16 : 0.25), raw);
    // The upper deck starts thicker; rain grows the minimum thickness of both
    // decks gradually so storms fill the space vertically instead of closing
    // coverage only.
    float thickMin = mix(upper ? 0.35 : 0.10, 1.0, thick);
    return vec2(cov, mix(thickMin, 1.0, cloud_rain_close() * 0.75));
}

// Soft coverage used by the ground cloud shadows (blurred level, same field).
float cloud_coverage_at(vec2 posXZ, float umbral, bool upper) {
    vec2 p = posXZ + (upper ? vec2(4171.0, 2833.0) : vec2(0.0));
    return smoothstep(umbral, umbral + 0.06, cloud_field_raw(p, 2.0));
}

// Raw threshold for the optional upper deck: same daily coverage, its own
// sparsity option and its own noise domain. In rain the deck closes up.
float cloud_upper_umbral() {
    float t = cloud_threshold_from_coverage(cloud_daily_coverage());
    t += (CLOUD_UPPER_SPARSITY - 1.0) * 0.12;
    t = mix(t, 0.08, cloud_rain_close());
    return clamp(t, 0.08, 0.90);
}

// Density (0..1) of one layer at world point p. `erosion` gates the 3D billows
// so the light march can skip them (cheaper, softer self-shadow).
float cloud_density_layer(vec3 p, vec2 col, float baseY, float topY, float jitter, bool useErosion) {
    if (col.x <= 0.001) return 0.0;
    float h = (topY - baseY) * col.y;
    float rel = (p.y - baseY) / max(h, 0.001);
    if (rel <= 0.0 || rel >= 1.0) return 0.0;

    float er = useErosion ? cloud_erosion(p + vec3(jitter, 0.0, jitter * 0.61)) : 0.5;
    // Per-column condensation level: erosion lifts the base by 0.03..0.28 of
    // the thickness and the profile starts at zero there, so the underside
    // undulates smoothly instead of sitting on a plane (no hard step at rel=0).
    float lift = 0.03 + 0.25 * er;
    float t = (rel - lift) / max(1.0 - lift, 0.001);
    if (t <= 0.0) return 0.0;
    t += (er - 0.5) * CLOUD_EROSION_AMOUNT * (0.20 * t + 1.25 * t * t);
    float prof = smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.45, 1.0, t));
    float side = smoothstep(0.0, 0.40, col.x - (0.5 - er) * 0.65);
    return clamp(prof * side, 0.0, 1.0);
}

// Combined density of the lower deck and, when present, the upper deck.
float cloud_density_at(vec3 p, float umbralLower, float umbralUpper, bool useErosion) {
    float d = 0.0;
    if (p.y > CLOUD_PLANE && p.y < CLOUD_LOWER_TOP_Y) {
        vec2 col = cloud_column(p.xz, umbralLower, false);
        d = cloud_density_layer(p, col, CLOUD_PLANE, CLOUD_LOWER_TOP_Y, 0.0, useErosion);
    }
    #ifdef YDREAM_CLOUD_UPPER
    if (p.y > CLOUD_UPPER_BASE_Y && p.y < CLOUD_UPPER_TOP_Y) {
        vec2 col = cloud_column(p.xz, umbralUpper, true);
        d = max(d, cloud_density_layer(p, col, CLOUD_UPPER_BASE_Y, CLOUD_UPPER_TOP_Y, 0.0, useErosion));
    }
    #endif
    return d;
}

#endif
