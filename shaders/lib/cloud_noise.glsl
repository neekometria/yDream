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
    // Bounded displacement: enough per-bank wobble without shearing banks into strips.
    return (vec2(a, b) * 1.5 + wobble * 0.25) * CLOUD_WIND_AMP;
}

// Raw two-octave field parts at a horizontal world position (0..1).
// .x is the base octave and .y the rotated detail octave. Returning both lets
// the three generators derive their own structure from the same two fetches.
vec2 cloud_field_parts(vec2 posXZ, float lod) {
    vec2 warp = cloud_warp(posXZ);
    float time = frameTimeCounter;
    vec2 p1 = posXZ * CLOUD_NOISE_SCALE + time * CLOUD_HI_FACTOR + warp;
    vec2 p2 = cloud_noise_uv(posXZ) * (CLOUD_NOISE_SCALE * 1.7) + time * CLOUD_LOW_FACTOR * 1.2 + warp;
    float base = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p1, lod).r;
    float detail = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p2, lod).r;
    return vec2(base, detail);
}

// Smoother selector field for the generator partition: the rotated detail
// octave is higher-frequency, so using less of it here keeps G3 cores coherent
// inside each bank instead of breaking them into small islands.
float cloud_generator_selector(vec2 parts) {
    return mix(parts.x, parts.y, CLOUD_DETAIL_WEIGHT * 0.4);
}

// Generator regions over the 0..100 cloud value. Normalized from the cloud
// threshold to the field ceiling (~0.78), with a floor on the span so a high
// threshold (sparse sky) cannot compress G1/G2/G3 into tiny bands. Wide shared
// transitions keep G3 from splitting into small islands: G1 ~0..48, G2 ~18..78,
// G3 ~40..100. Weights always sum to 1.
vec3 cloud_generator_weights(float field, float umbral) {
    float u = clamp(umbral, 0.0, 0.80);
    float span = max(0.78 - u, 0.12);
    float v = clamp((field - u) / span, 0.0, 1.0) * 100.0;
    float s12 = smoothstep(18.0, 48.0, v);
    float s23 = smoothstep(40.0, 78.0, v);
    vec3 w = vec3(1.0 - s12, s12 * (1.0 - s23), s12 * s23);
    // In a very sparse sky the remaining peaks are tiny wisps, not banks with
    // dense cores: fold G3 into the body so it cannot fragment into specks.
    float keepCore = 1.0 - smoothstep(0.58, 0.72, u);
    w.y += w.z * (1.0 - keepCore);
    w.z *= keepCore;
    return w;
}

// Each generator shapes its own structure from the same two octaves: G1 keeps
// the smooth base for broad heaps, G2 stays balanced like the old field, G3
// leans on the rotated detail for broken, taller cores. The spread between
// generators stays modest so a transition cannot punch holes in the bank.
float cloud_generator_field(vec2 parts, int gen) {
    if (gen == 0) return mix(parts.x, parts.y, CLOUD_DETAIL_WEIGHT * 0.55);
    if (gen == 1) return mix(parts.x, parts.y, CLOUD_DETAIL_WEIGHT);
    return mix(parts.x, parts.y, clamp(CLOUD_DETAIL_WEIGHT * 1.35, 0.0, 1.0));
}

// 3D value noise from the 2D texture: the height is folded into the horizontal
// coordinates, so vertical slices do not repeat. Drift matches the layer's
// world speed (the erosion scale is CLOUD_EROSION_SCALE / CLOUD_NOISE_SCALE
// tiles apart). Returns both taps so each generator gets its own erosion
// pattern without extra fetches.
vec2 cloud_erosion_parts(vec3 p) {
    float drift = frameTimeCounter * CLOUD_HI_FACTOR * 3.0;
    // Gentle vertical slope (~1 tile per 2500 blocks): billows vary with height
    // without shearing a bank into diagonal ribbons in perspective.
    vec2 q = vec2(p.x + p.y * 0.35, p.z + p.y * 0.45) * CLOUD_EROSION_SCALE
        + vec2(drift, drift * 0.6);
    // Mip 1: same two taps, softer billows, so the silhouette is not
    // speckled by high-frequency noise at the march resolution.
    float a = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q, 1.0).r;
    float b = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q * 2.1 + vec2(0.37, 0.71), 1.0).r;
    return vec2(a, b);
}

float cloud_generator_erosion(vec2 er, int gen) {
    if (gen == 0) return er.x;
    if (gen == 1) return er.x * 0.65 + er.y * 0.35;
    return mix(er.x, er.y, 0.75);
}

// Per-generator column: .x coverage (0..1), .y thickness fraction (0.02..1).
// umbral is the raw field threshold (cloud_daily_umbral / CLOUD_BASE_UMBRAL).
// Every layer uses the same rule (the old separate "upper" profile is gone):
// height follows how voluminous the column is, so thin fringes stay thin and
// dense cores grow into tall puffs instead of stretching as flat slabs across
// a band. softCoverage is for the blurred shadow coverage.
vec2 cloud_generator_column(float raw, float umbral, int gen, bool softCoverage) {
    // Wider ramp with a tiny dead band: smooth fringes without wasting the
    // useful field range right after the threshold.
    float edge = softCoverage ? 0.14 : ((gen == 0) ? 0.12 : ((gen == 1) ? 0.11 : 0.10));
    float dead = softCoverage ? 0.004 : 0.008;
    float cov = smoothstep(umbral + dead, umbral + edge, raw);
    float scale = (gen == 0) ? 0.72 : ((gen == 1) ? 0.84 : 0.96);
    // Height follows volume (pow 1.5 instead of cov^3) with a physical floor:
    // once a bank is valid its column has real depth, so low-coverage banks
    // stay soft volumes instead of collapsing into sub-step lines. The floor
    // fades to zero with cov, so the outer edge remains continuous.
    float thickness = pow(cov, 1.5) * scale;
    float minHeight = 0.12 * scale * smoothstep(0.0, 0.02, cov);
    thickness = max(thickness, minHeight);
    // Rain grows thickness gradually so storms fill the space vertically
    // instead of closing coverage only. The coverage ramp keeps the outer
    // fringe from popping into a full-height wall at cov ~= 0. Never reaches
    // 1: the top/bottom stay column-dependent (no flat plane at eye level).
    float rainGrow = cloud_rain_close() * 0.75 * smoothstep(0.0, 0.08, cov);
    thickness = mix(thickness, 0.72, rainGrow);
    if (cov <= 0.001) return vec2(0.0);
    return vec2(cov, clamp(thickness, 0.0, 0.72));
}

// Soft coverage used by the ground cloud shadows (blurred level, same field
// and same generator blend as the sky).
float cloud_coverage_at(vec2 posXZ, float umbral, bool upper) {
    vec2 p = posXZ + (upper ? vec2(4171.0, 2833.0) : vec2(0.0));
    vec2 parts = cloud_field_parts(p, 2.0);
    vec3 w = cloud_generator_weights(cloud_generator_selector(parts), umbral);
    float cov = 0.0;
    if (w.x > 0.0001) cov += w.x * cloud_generator_column(cloud_generator_field(parts, 0), umbral, 0, true).x;
    if (w.y > 0.0001) cov += w.y * cloud_generator_column(cloud_generator_field(parts, 1), umbral, 1, true).x;
    if (w.z > 0.0001) cov += w.z * cloud_generator_column(cloud_generator_field(parts, 2), umbral, 2, true).x;
    return clamp(cov, 0.0, 1.0);
}

// Raw threshold for the optional upper deck: same daily coverage, its own
// sparsity option and its own noise domain. In rain the deck closes up.
float cloud_upper_umbral() {
    float t = cloud_threshold_from_coverage(cloud_daily_coverage());
    t += (CLOUD_UPPER_SPARSITY - 1.0) * 0.12;
    t = mix(t, 0.08, cloud_rain_close());
    return clamp(t, 0.08, 0.90);
}

// Density (0..1) of one generator layer at world point p with a precomputed
// erosion sample. `useErosion` gates the 3D billows so the light march can
// skip them (cheaper, softer self-shadow).
float cloud_density_layer_er(vec3 p, vec2 col, float baseY, float topY, float er, bool useErosion) {
    if (col.x <= 0.001) return 0.0;
    float layerH = topY - baseY;
    float h = layerH * col.y;
    if (!useErosion) er = 0.5;
    // No flat base plane: thin fringes sit a little higher while denser banks
    // anchor lower and grow tall. The offset is bounded so medium coverage
    // keeps a coherent base/top instead of crushing the core into a sheet.
    float off = (0.04 + (1.0 - col.x) * 0.18) * layerH;
    off = min(off, max(layerH - h, 0.0));
    float rel = (p.y - baseY - off) / max(h, 0.001);
    if (rel <= 0.0 || rel >= 1.0) return 0.0;

    // Erosion in rel is bounded and weaker on thin fringes, so billows break
    // the silhouette without collapsing the column or tearing it into lines.
    float erMask = mix(0.55, 1.0, smoothstep(0.05, 0.55, col.x));
    float t = rel;
    t += (er - 0.5) * CLOUD_EROSION_AMOUNT * (0.12 * t + 0.55 * t * t) * erMask;
    float prof = smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.35, 1.0, t));
    // No erosion in the lateral falloff: it carved isolated specks next to
    // the cloud edge. The silhouette follows coverage only.
    float side = smoothstep(0.0, 0.55, col.x);
    return clamp(prof * side, 0.0, 1.0);
}

// Convex blend of the three generators for one layer at world point p.
// All four layers (lower deck + optional upper deck) call this same function;
// there is no separate "upper" profile anymore. The weights partition unity on
// the shared value, so overlapping regions mix structures without saturation.
float cloud_layer_density(vec3 p, float baseY, float topY, float umbral, bool useErosion) {
    if (p.y <= baseY || p.y >= topY) return 0.0;
    vec2 parts = cloud_field_parts(p.xz, 2.0);
    vec3 w = cloud_generator_weights(cloud_generator_selector(parts), umbral);

    vec2 col0 = vec2(0.0);
    vec2 col1 = vec2(0.0);
    vec2 col2 = vec2(0.0);
    if (w.x > 0.0001) col0 = cloud_generator_column(cloud_generator_field(parts, 0), umbral, 0, false);
    if (w.y > 0.0001) col1 = cloud_generator_column(cloud_generator_field(parts, 1), umbral, 1, false);
    if (w.z > 0.0001) col2 = cloud_generator_column(cloud_generator_field(parts, 2), umbral, 2, false);
    if (col0.x <= 0.001 && col1.x <= 0.001 && col2.x <= 0.001) return 0.0;

    vec2 erParts = useErosion ? cloud_erosion_parts(p) : vec2(0.5);
    float d = 0.0;
    if (col0.x > 0.001) d += w.x * cloud_density_layer_er(p, col0, baseY, topY, cloud_generator_erosion(erParts, 0), useErosion);
    if (col1.x > 0.001) d += w.y * cloud_density_layer_er(p, col1, baseY, topY, cloud_generator_erosion(erParts, 1), useErosion);
    if (col2.x > 0.001) d += w.z * cloud_density_layer_er(p, col2, baseY, topY, cloud_generator_erosion(erParts, 2), useErosion);
    return clamp(d, 0.0, 1.0);
}

// Combined density of the lower deck and, when present, the upper deck.
float cloud_density_at(vec3 p, float umbralLower, float umbralUpper, bool useErosion) {
    float d = 0.0;
    if (p.y > CLOUD_PLANE && p.y < CLOUD_LOWER_TOP_Y) {
        d = cloud_layer_density(p, CLOUD_PLANE, CLOUD_LOWER_TOP_Y, umbralLower, useErosion);
    }
    #ifdef YDREAM_CLOUD_UPPER
    if (p.y > CLOUD_UPPER_BASE_Y && p.y < CLOUD_UPPER_TOP_Y) {
        d = max(d, cloud_layer_density(p, CLOUD_UPPER_BASE_Y, CLOUD_UPPER_TOP_Y, umbralUpper, useErosion));
    }
    #endif
    return d;
}

#endif
