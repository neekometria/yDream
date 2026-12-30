#ifndef YDREAM_CLOUD_COVERAGE_INCLUDED
#define YDREAM_CLOUD_COVERAGE_INCLUDED









vec4 cloud_variation_targets(int variation) {
    if (variation == 0) return vec4(CLOUD_DAY1_DAWN, CLOUD_DAY1_AFTERNOON, CLOUD_DAY1_DUSK, CLOUD_DAY1_NIGHT) * 0.01;
    if (variation == 1) return vec4(CLOUD_DAY2_DAWN, CLOUD_DAY2_AFTERNOON, CLOUD_DAY2_DUSK, CLOUD_DAY2_NIGHT) * 0.01;
    if (variation == 2) return vec4(CLOUD_DAY3_DAWN, CLOUD_DAY3_AFTERNOON, CLOUD_DAY3_DUSK, CLOUD_DAY3_NIGHT) * 0.01;
    if (variation == 3) return vec4(CLOUD_DAY4_DAWN, CLOUD_DAY4_AFTERNOON, CLOUD_DAY4_DUSK, CLOUD_DAY4_NIGHT) * 0.01;
    if (variation == 4) return vec4(CLOUD_DAY5_DAWN, CLOUD_DAY5_AFTERNOON, CLOUD_DAY5_DUSK, CLOUD_DAY5_NIGHT) * 0.01;
    if (variation == 5) return vec4(CLOUD_DAY6_DAWN, CLOUD_DAY6_AFTERNOON, CLOUD_DAY6_DUSK, CLOUD_DAY6_NIGHT) * 0.01;
    if (variation == 6) return vec4(CLOUD_DAY7_DAWN, CLOUD_DAY7_AFTERNOON, CLOUD_DAY7_DUSK, CLOUD_DAY7_NIGHT) * 0.01;
    if (variation == 7) return vec4(CLOUD_DAY8_DAWN, CLOUD_DAY8_AFTERNOON, CLOUD_DAY8_DUSK, CLOUD_DAY8_NIGHT) * 0.01;
    if (variation == 8) return vec4(CLOUD_DAY9_DAWN, CLOUD_DAY9_AFTERNOON, CLOUD_DAY9_DUSK, CLOUD_DAY9_NIGHT) * 0.01;
    if (variation == 9) return vec4(CLOUD_DAY10_DAWN, CLOUD_DAY10_AFTERNOON, CLOUD_DAY10_DUSK, CLOUD_DAY10_NIGHT) * 0.01;
    return vec4(CLOUD_DAY1_DAWN, CLOUD_DAY1_AFTERNOON, CLOUD_DAY1_DUSK, CLOUD_DAY1_NIGHT) * 0.01;
}

float cloud_pattern_coverage(vec4 targets, float dayFrac) {
    if (dayFrac < 0.25) return mix(targets.x, targets.y, smoothstep(0.0, 0.25, dayFrac));
    if (dayFrac < 0.50) return mix(targets.y, targets.z, smoothstep(0.25, 0.50, dayFrac));
    if (dayFrac < 0.75) return mix(targets.z, targets.w, smoothstep(0.50, 0.75, dayFrac));
    return mix(targets.w, targets.x, smoothstep(0.75, 1.0, dayFrac));
}

float cloud_daily_coverage() {
#if CLOUD_DAILY_VARIATION == 1
    float dayFrac = fract(float(worldTime) / 24000.0);
    int day = int(mod(float(worldDay), 10.0));
    const float blend = 0.0625;
    float coverage;
    if (dayFrac < blend) {
        int prev = day == 0 ? 9 : day - 1;
        float w = 0.5 + 0.5 * smoothstep(0.0, blend, dayFrac);
        coverage = mix(
            cloud_pattern_coverage(cloud_variation_targets(prev), dayFrac),
            cloud_pattern_coverage(cloud_variation_targets(day), dayFrac), w);
    } else if (dayFrac > 1.0 - blend) {
        int next = day == 9 ? 0 : day + 1;
        float w = 0.5 + 0.5 * smoothstep(0.0, blend, 1.0 - dayFrac);
        coverage = mix(
            cloud_pattern_coverage(cloud_variation_targets(next), dayFrac),
            cloud_pattern_coverage(cloud_variation_targets(day), dayFrac), w);
    } else {
        coverage = cloud_pattern_coverage(cloud_variation_targets(day), dayFrac);
    }
    return clamp(coverage / CLOUD_SPARSITY, 0.0, 1.0);
#else
    return -1.0;
#endif
}




float cloud_threshold_from_coverage(float coverage) {
    coverage = clamp(coverage, 0.0, 1.0);
    if (coverage < 0.25) return mix(0.72, 0.585, coverage / 0.25);
    if (coverage < 0.50) return mix(0.585, 0.484, (coverage - 0.25) / 0.25);
    if (coverage < 0.75) return mix(0.484, 0.415, (coverage - 0.50) / 0.25);
    return mix(0.415, 0.27, (coverage - 0.75) / 0.25);
}



float cloud_rain_close() {


    return pow(clamp(rainStrength, 0.0, 1.0), 0.8);
}



float cloud_daily_umbral() {
#if CLOUD_DAILY_VARIATION == 1
    float t = cloud_threshold_from_coverage(cloud_daily_coverage());
#else
    float t = cloud_threshold_from_coverage(clamp(0.62 / CLOUD_SPARSITY, 0.0, 1.0));
#endif



    return mix(t, 0.42, cloud_rain_close());
}




float cloud_umbral_with_density(float umbral) {
    return clamp(umbral - (CLOUD_DENSITY - 1.0) * 0.04, 0.05, 0.84);
}
#endif
