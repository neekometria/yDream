#ifndef YDREAM_CLOUD_COVERAGE_INCLUDED
#define YDREAM_CLOUD_COVERAGE_INCLUDED

// Daily cloud coverage. Each day picks one of 10 patterns; inside the day the
// four period targets (dawn, afternoon, dusk, night) are eased through 6:00,
// 12:00, 18:00 and 0:00. Near dawn (the worldTime wrap) the current and the
// neighbouring day patterns are crossfaded so the change is never a step.
// Caller TUs must declare worldTime and worldDay uniforms at global scope.
// (worldTime 0 = 06:00 in Minecraft, so 6000 = 12:00, 12000 = 18:00, 18000 = 00:00.)

// x = dawn, y = afternoon, z = dusk, w = night (0..1 coverage).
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
    const float blend = 0.0625; // ~1.5h on each side of the dawn wrap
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

// Cloud field threshold before CLOUD_DENSITY, shared by get_cloud and the
// cloud shadows. The curve is calibrated to the noise texture so the target
// percentage is close to the covered sky fraction.
float cloud_daily_umbral() {
#if CLOUD_DAILY_VARIATION == 1
    float coverage = cloud_daily_coverage();
    float x = clamp(1.0 - coverage / 0.62, 0.0, 1.0);
    return 0.99 * x * x;
#else
    return CLOUD_BASE_UMBRAL;
#endif
}
#endif
