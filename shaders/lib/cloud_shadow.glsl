#ifndef YDREAM_CLOUD_SHADOW_INCLUDED
#define YDREAM_CLOUD_SHADOW_INCLUDED

#include "/lib/cloud_noise.glsl"

#if defined CLOUD_SHADOWS_ON
float cloud_shadow_amount(vec3 worldPos, vec3 lightDir) {
    if (lightDir.y < 0.02) {
        return 0.0;
    }

    float t = (CLOUD_SHADOW_PLANE_CENTER - worldPos.y) / max(lightDir.y, 0.15);
    vec2 pos = worldPos.xz + lightDir.xz * t;

    float umbral = cloud_umbral_with_density(cloud_daily_umbral());

    // Same soft column coverage the sky march uses, so the openings on the
    // ground line up with the openings in the cloud layer.
    float coverage = cloud_coverage_at(pos, umbral, false);
    #ifdef YDREAM_CLOUD_UPPER
        float upperPlaneY = CLOUD_UPPER_BASE_Y;
        float tUpper = (upperPlaneY - worldPos.y) / max(lightDir.y, 0.15);
        if (tUpper > 0.0) {
            vec2 upperPos = worldPos.xz + lightDir.xz * tUpper;
            float upperCov = cloud_coverage_at(upperPos, cloud_umbral_with_density(cloud_upper_umbral()), true)
                * CLOUD_UPPER_DENSITY * 0.75;
            coverage = max(coverage, upperCov);
        }
    #endif
    float amount = coverage * (float(CLOUD_GROUND_SHADOWS) * 0.01) * 1.6 * smoothstep(0.02, 0.22, lightDir.y);

    return clamp(amount, 0.0, 0.9);
}
#endif

#endif
