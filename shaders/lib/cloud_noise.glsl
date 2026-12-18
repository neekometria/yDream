// Shared cloud noise helpers.
//
// The two base octaves used to be the same texture sampled at posXZ and at
// posXZ.yx. Swapping the axes mirrors the field about the x = z diagonal, so
// the whole sky (and the cloud shadows on the ground) showed the same diagonal
// pattern repeating. Rotating the second octave by ~37 degrees and giving it a
// different scale removes that symmetry, which is what makes the default cloud
// layout read as separate banks instead of a regular grid.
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

// Bounded per-bank variation. This is a displacement of the noise coordinates,
// not a speed: it does not get multiplied by time, so it never accumulates and
// the layer keeps advecting as one coherent field. Each bank is nudged a little
// differently and wobbles slowly around its path. The previous version scaled
// the drift by a spatially varying wind, which stretched and sheared the noise
// over time and produced the odd shapes and the broken horizon.
// Depends only on posXZ, so every ray, shadow sample and light sample agrees.
vec2 cloud_warp(vec2 posXZ) {
    vec2 q = posXZ * CLOUD_WIND_SCALE;
    float a = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q + vec2(0.37, 0.71), 0.0).r - 0.5;
    float b = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q + vec2(0.83, 0.19), 0.0).r - 0.5;
    float phase = frameTimeCounter * CLOUD_WIND_TIME + a * 6.2831853;
    vec2 wobble = vec2(sin(phase), cos(phase * 0.73 + b * 6.2831853));
    return (vec2(a, b) * 2.0 + wobble * 0.5) * CLOUD_WIND_AMP;
}

// Shaped 0..1 cloud field at a horizontal world position. `warp` is passed in
// so callers that also sample the column field pay for cloud_warp only once.
// `lod` > 0 samples the blurred mip chain, which is what the height map uses.
float cloud_field_lod(vec2 posXZ, vec2 warp, float lod) {
    float time = frameTimeCounter;
    vec2 p1 = posXZ * CLOUD_NOISE_SCALE + time * CLOUD_HI_FACTOR + warp;
    vec2 p2 = cloud_noise_uv(posXZ) * (CLOUD_NOISE_SCALE * 1.7) + time * CLOUD_LOW_FACTOR * 1.2 + warp;

    float base = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p1, lod).r;
    float detail = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p2, lod).r;

    // Combine them smoothly
    float value = mix(base, detail, CLOUD_DETAIL_WEIGHT);

    // Sharpen the contrast for distinct cloud shapes
    float rainAmount = clamp(rainStrength, 0.0, 1.0);
    float low = mix(0.45, 0.15, rainAmount);
    float high = mix(0.85, 0.65, rainAmount);
    #if CLOUD_DAILY_VARIATION == 1
    // High targets need the raw cutoff lowered too, otherwise the smoothstep
    // saturates at ~64% covered sky even with umbral 0.
    low = mix(low, 0.0, smoothstep(0.55, 1.0, cloud_daily_coverage()));
    #endif

    return smoothstep(low, high, value);
}

float cloud_field_with_warp(vec2 posXZ, vec2 warp) {
    return cloud_field_lod(posXZ, warp, 0.0);
}

// Height map sample: the crisp texel-level noise drives the full vertical
// displacement and turns cloud tops into needles/spikes. Blurring it through
// the mip chain keeps the same banks and openings with soft rounded tops.
float cloud_height_field_with_warp(vec2 posXZ, vec2 warp) {
    return cloud_field_lod(posXZ, warp, 3.0);
}

float cloud_field(vec2 posXZ) {
    return cloud_field_with_warp(posXZ, cloud_warp(posXZ));
}

float cloud_height_field(vec2 posXZ) {
    return cloud_height_field_with_warp(posXZ, cloud_warp(posXZ));
}

// Low-frequency cloud column field. One sample of the same noise drives the
// old storm tower masks and the optional upper deck.
// .x = storm anvil/broad bank (0..1), .y = storm core (0..1),
// .z = upper deck coverage (0..1).
vec3 cloud_column_field_with_warp(vec2 posXZ, vec2 warp) {
    float time = frameTimeCounter;
    vec2 p = posXZ * (CLOUD_NOISE_SCALE * 0.085) + time * CLOUD_LOW_FACTOR * 0.5 + warp;
    float n = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p, 0.0).r;
    float rainAmount = clamp(rainStrength, 0.0, 1.0);
    // Mais frequente com chuva: o sistema de clima "convoca" as torres.
    float rare = 0.955 - rainAmount * 0.035;
    float broad = smoothstep(rare - 0.075, rare + 0.015, n);
    float core = smoothstep(rare + 0.010, rare + 0.045, n);

    float upper = 0.0;
    #ifdef YDREAM_CLOUD_UPPER
        // Mesmo campo detalhado da camada inferior, com deslocamento proprio e
        // a cobertura diaria: bancos separados, bordas erodidas e sem a forma
        // esticada que o ruido de baixa frequencia + warp produzia.
        float upperCoverage = 0.5;
        #if CLOUD_DAILY_VARIATION == 1
        upperCoverage = clamp(cloud_daily_coverage() * CLOUD_SPARSITY, 0.0, 1.0);
        #endif
        vec2 upPos = posXZ + vec2(4171.0, 2833.0);
        vec2 up1 = upPos * CLOUD_NOISE_SCALE + time * CLOUD_HI_FACTOR * 0.9 + warp * 1.3;
        vec2 up2 = cloud_noise_uv(upPos) * (CLOUD_NOISE_SCALE * 1.7) + time * CLOUD_LOW_FACTOR * 0.8 + warp * 1.3;
        float upValue = mix(texture2DLod(YDREAM_CLOUD_NOISE_TEX, up1, 3.0).r,
            texture2DLod(YDREAM_CLOUD_NOISE_TEX, up2, 3.0).r, CLOUD_DETAIL_WEIGHT);
        float cut = mix(0.95, 0.12, upperCoverage) * CLOUD_UPPER_SPARSITY - rainAmount * 0.08;
        upper = smoothstep(cut, cut + mix(0.12, 0.26, upperCoverage), upValue);
        // Na chuva a camada superior fecha o céu inteiro, como um segundo deck.
        upper = mix(upper, 1.0, smoothstep(0.10, 0.70, rainAmount));
    #endif

    return vec3(broad, core, upper);
}

vec3 cloud_column_field(vec2 posXZ) {
    return cloud_column_field_with_warp(posXZ, cloud_warp(posXZ));
}

#endif
