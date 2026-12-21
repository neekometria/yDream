float squarePow(float x) {
    return x * x;
}

float cubePow(float x) {
    return x * x * x;
}

float fourthPow(float x) {
    float temp2 = x * x;
    return temp2 * temp2;
}

float fifthPow(float x) {
    float temp2 = x * x;
    return temp2 * temp2 * x;
}

float sixthPow(float x) {
    float temp2 = x * x;
    return temp2 * temp2 * temp2;
}

// Curva e matiz da luz de bloco compartilhadas entre o terreno vanilla e o
// LOD Distant Horizons, para os dois caminhos não divergirem de cor/alcance.
float ydreamBlockLightCurve(float level) {
    level = clamp(level, 0.0, 1.0);
    float curve = level * sqrt(level) + sixthPow(level * 1.17) + 0.45 * fourthPow(level);
    curve /= 1.0 + BLOCKLIGHT_CONTRAST * (1.0 - level);
    return curve * BLOCKLIGHT_INTENSITY;
}

vec3 ydreamBlockLightTint(float level, vec3 baseColor) {
    vec3 shift = mix(vec3(1.06, 0.92, 0.70), vec3(1.0, 1.04, 1.10), smoothstep(0.85, 1.0, level));
    #if BLOCKLIGHT_TEMP == 4
        shift = vec3(1.0);
    #endif
    return baseColor * shift;
}

vec3 SquarePowVec3(vec3 x) {
    return x * x;
}

vec3 cubePowVec3(vec3 x) {
    return x * x * x;
}

vec3 fourthPowVec3(vec3 x) {
    vec3 temp2 = x * x;
    return temp2 * temp2;
}

vec3 fifthPowVec3(vec3 x) {
    vec3 temp2 = x * x;
    return temp2 * temp2 * x;
}

vec3 sixthPowVec3(vec3 x) {
    vec3 temp2 = x * x;
    return temp2 * temp2 * temp2;
}

vec4 squarePowVec4(vec4 x) {
    return x * x;
}

vec4 cubePowVec4(vec4 x) {
    return x * x * x;
}

vec4 fourthPowVec4(vec4 x) {
    return x * x * x * x;
}

vec4 fifthPowVec4(vec4 x) {
    vec4 temp2 = x * x;
    return temp2 * temp2 * x;
}

vec4 sixthPowVec4(vec4 x) {
    vec4 temp2 = x * x;
    return temp2 * temp2 * temp2;
}
