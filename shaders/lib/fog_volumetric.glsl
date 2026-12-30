#ifndef YD_FOG_VOLUMETRIC
#define YD_FOG_VOLUMETRIC

float ydFogHash13(vec3 point) {
    point = fract(point * 0.1031);
    point += dot(point, point.zyx + 31.32);
    return fract((point.x + point.y) * point.z);
}

float ydFogValueNoise(vec3 point) {
    vec3 cell = floor(point);
    vec3 local = fract(point);
    local = local * local * (3.0 - 2.0 * local);

    float n000 = ydFogHash13(cell);
    float n100 = ydFogHash13(cell + vec3(1.0, 0.0, 0.0));
    float n010 = ydFogHash13(cell + vec3(0.0, 1.0, 0.0));
    float n110 = ydFogHash13(cell + vec3(1.0, 1.0, 0.0));
    float n001 = ydFogHash13(cell + vec3(0.0, 0.0, 1.0));
    float n101 = ydFogHash13(cell + vec3(1.0, 0.0, 1.0));
    float n011 = ydFogHash13(cell + vec3(0.0, 1.0, 1.0));
    float n111 = ydFogHash13(cell + vec3(1.0, 1.0, 1.0));

    float x00 = mix(n000, n100, local.x);
    float x10 = mix(n010, n110, local.x);
    float x01 = mix(n001, n101, local.x);
    float x11 = mix(n011, n111, local.x);
    return mix(mix(x00, x10, local.y), mix(x01, x11, local.y), local.z);
}

float ydFogPatchNoise(vec3 worldPos) {
    float coarse = ydFogValueNoise(worldPos * 0.045);
    float fine = ydFogValueNoise(worldPos * 0.11 + vec3(13.7, 4.1, 9.2));
    return clamp(coarse * 0.7 + fine * 0.3, 0.0, 1.0);
}

float ydFogPhaseHG(float cosTheta, float g) {
    float g2 = g * g;
    return (1.0 - g2) / pow(max(1.0 + g2 - 2.0 * g * cosTheta, 0.001), 1.5);
}

#endif