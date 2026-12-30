






#ifndef YDREAM_CLOUD_NOISE_INCLUDED
#define YDREAM_CLOUD_NOISE_INCLUDED

#include "/lib/cloud_coverage.glsl"






#ifndef YDREAM_CLOUD_NOISE_TEX
#define YDREAM_CLOUD_NOISE_TEX gaux2
#endif

vec2 cloud_noise_uv(vec2 p) {
    return vec2(p.x * 0.8 - p.y * 0.6, p.x * 0.6 + p.y * 0.8);
}



vec2 cloud_warp(vec2 posXZ) {
    vec2 q = posXZ * CLOUD_WIND_SCALE;
    float a = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q + vec2(0.37, 0.71), 0.0).r - 0.5;
    float b = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q + vec2(0.83, 0.19), 0.0).r - 0.5;
    float phase = frameTimeCounter * CLOUD_WIND_TIME + a * 6.2831853;
    vec2 wobble = vec2(sin(phase), cos(phase * 0.73 + b * 6.2831853));

    return (vec2(a, b) * 1.5 + wobble * 0.25) * CLOUD_WIND_AMP;
}




vec2 cloud_field_parts(vec2 posXZ, float lod) {
    vec2 warp = cloud_warp(posXZ);
    float time = frameTimeCounter;
    vec2 p1 = posXZ * CLOUD_NOISE_SCALE + time * CLOUD_HI_FACTOR + warp;
    vec2 p2 = cloud_noise_uv(posXZ) * (CLOUD_NOISE_SCALE * 1.7) + time * CLOUD_LOW_FACTOR * 1.2 + warp;
    float base = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p1, lod).r;
    float detail = texture2DLod(YDREAM_CLOUD_NOISE_TEX, p2, lod).r;
    return vec2(base, detail);
}




float cloud_generator_selector(vec2 parts) {
    return mix(parts.x, parts.y, CLOUD_DETAIL_WEIGHT * 0.4);
}






vec3 cloud_generator_weights(float field, float umbral) {
    float u = clamp(umbral, 0.0, 0.80);
    float span = max(0.78 - u, 0.12);
    float v = clamp((field - u) / span, 0.0, 1.0) * 100.0;
    float s12 = smoothstep(18.0, 48.0, v);
    float s23 = smoothstep(40.0, 78.0, v);
    vec3 w = vec3(1.0 - s12, s12 * (1.0 - s23), s12 * s23);


    float keepCore = 1.0 - smoothstep(0.58, 0.72, u);
    w.y += w.z * (1.0 - keepCore);
    w.z *= keepCore;
    return w;
}





float cloud_generator_field(vec2 parts, int gen) {
    if (gen == 0) return mix(parts.x, parts.y, CLOUD_DETAIL_WEIGHT * 0.55);
    if (gen == 1) return mix(parts.x, parts.y, CLOUD_DETAIL_WEIGHT);
    return mix(parts.x, parts.y, clamp(CLOUD_DETAIL_WEIGHT * 1.35, 0.0, 1.0));
}






vec2 cloud_erosion_parts(vec3 p) {
    float drift = frameTimeCounter * CLOUD_HI_FACTOR * 3.0;


    vec2 q = vec2(p.x + p.y * 0.35, p.z + p.y * 0.45) * CLOUD_EROSION_SCALE
        + vec2(drift, drift * 0.6);


    float a = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q, 1.0).r;
    float b = texture2DLod(YDREAM_CLOUD_NOISE_TEX, q * 2.1 + vec2(0.37, 0.71), 1.0).r;
    return vec2(a, b);
}

float cloud_generator_erosion(vec2 er, int gen) {
    if (gen == 0) return er.x;
    if (gen == 1) return er.x * 0.65 + er.y * 0.35;
    return mix(er.x, er.y, 0.75);
}







vec2 cloud_generator_column(float raw, float umbral, int gen, bool softCoverage) {


    float edge = softCoverage ? 0.14 : ((gen == 0) ? 0.12 : ((gen == 1) ? 0.11 : 0.10));
    float dead = softCoverage ? 0.004 : 0.008;
    float cov = smoothstep(umbral + dead, umbral + edge, raw);
    float scale = (gen == 0) ? 0.72 : ((gen == 1) ? 0.84 : 0.96);




    float thickness = pow(cov, 1.5) * scale;
    float minHeight = 0.12 * scale * smoothstep(0.0, 0.02, cov);
    thickness = max(thickness, minHeight);




    float rainGrow = cloud_rain_close() * 0.75 * smoothstep(0.0, 0.08, cov);
    thickness = mix(thickness, 0.72, rainGrow);
    if (cov <= 0.001) return vec2(0.0);
    return vec2(cov, clamp(thickness, 0.0, 0.72));
}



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



float cloud_upper_umbral() {
    float t = cloud_threshold_from_coverage(cloud_daily_coverage());
    t += (CLOUD_UPPER_SPARSITY - 1.0) * 0.12;
    t = mix(t, 0.08, cloud_rain_close());
    return clamp(t, 0.08, 0.90);
}




float cloud_density_layer_er(vec3 p, vec2 col, float baseY, float topY, float er, bool useErosion) {
    if (col.x <= 0.001) return 0.0;
    float layerH = topY - baseY;
    float h = layerH * col.y;
    if (!useErosion) er = 0.5;



    float off = (0.04 + (1.0 - col.x) * 0.18) * layerH;
    off = min(off, max(layerH - h, 0.0));
    float rel = (p.y - baseY - off) / max(h, 0.001);
    if (rel <= 0.0 || rel >= 1.0) return 0.0;



    float erMask = mix(0.55, 1.0, smoothstep(0.05, 0.55, col.x));
    float t = rel;
    t += (er - 0.5) * CLOUD_EROSION_AMOUNT * (0.12 * t + 0.55 * t * t) * erMask;
    float prof = smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.35, 1.0, t));


    float side = smoothstep(0.0, 0.55, col.x);
    return clamp(prof * side, 0.0, 1.0);
}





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
