




#ifndef YD_MYTHIC_COMMON
#define YD_MYTHIC_COMMON

#if defined NETHER
 #define YD_MOOD NETHER_MOOD
#elif defined THE_END
 #define YD_MOOD END_MOOD
#else
 #define YD_MOOD 0
#endif



float ydHash12(vec2 point) {
    vec3 p3 = fract(vec3(point.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float ydHash13(vec3 point) {
    point = fract(point * 0.1031);
    point += dot(point, point.zyx + 31.32);
    return fract((point.x + point.y) * point.z);
}

float ydNoise3(vec3 point) {
    vec3 cell = floor(point);
    vec3 f = fract(point);
    f = f * f * (3.0 - 2.0 * f);

    float n000 = ydHash13(cell);
    float n100 = ydHash13(cell + vec3(1.0, 0.0, 0.0));
    float n010 = ydHash13(cell + vec3(0.0, 1.0, 0.0));
    float n110 = ydHash13(cell + vec3(1.0, 1.0, 0.0));
    float n001 = ydHash13(cell + vec3(0.0, 0.0, 1.0));
    float n101 = ydHash13(cell + vec3(1.0, 0.0, 1.0));
    float n011 = ydHash13(cell + vec3(0.0, 1.0, 1.0));
    float n111 = ydHash13(cell + vec3(1.0, 1.0, 1.0));

    return mix(
        mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
        mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y),
        f.z
    );
}


float ydSlowNoise(float time, float seed) {
    float cell = floor(time);
    float f = fract(time);
    f = f * f * (3.0 - 2.0 * f);
    return mix(ydHash12(vec2(cell, seed)), ydHash12(vec2(cell + 1.0, seed)), f);
}

#endif