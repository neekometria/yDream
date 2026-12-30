#ifndef YD_FOG_ATMOSPHERE
#define YD_FOG_ATMOSPHERE

float ydFogHeightAverage(float y0, float y1, float baseY, float falloff) {
    float lo = min(y0, y1);
    float hi = max(y0, y1);
    if (hi <= baseY) return 1.0;
    float span = hi - lo;
    if (span < 0.001) return exp(-max(y0 - baseY, 0.0) * falloff);
    float below = clamp((min(hi, baseY) - lo) / span, 0.0, 1.0);
    float aboveStart = max(lo, baseY);
    float aboveAverage = (exp(-falloff * (aboveStart - baseY)) - exp(-falloff * (hi - baseY))) / (falloff * span);
    return below + aboveAverage;
}

float ydFogStartDistance(float range, float rain) {
    return min(float(FOG_START_DISTANCE), range * 0.5) * mix(1.0, 0.25, clamp(rain, 0.0, 1.0));
}

float ydFogDensityProfile(float span, float rain) {
    return pow(span, mix(2.0, 1.0, clamp(rain, 0.0, 1.0)));
}

float ydFogDensityGradient(float span, float rain) {
    if (span <= 0.0) return 0.0;
    float amount = clamp(rain, 0.0, 1.0);
    float exponent = mix(2.0, 1.0, amount);
    return exponent * pow(span, exponent - 1.0);
}

float ydFogRainDensity(float rain) {
    return mix(1.0, 3.0, clamp(rain, 0.0, 1.0));
}

float ydFogDistanceTau(float dist, float range, float densityCoeff, float intensity, float rain) {
    float start = ydFogStartDistance(range, rain);
    float span = clamp((dist - start) / max(range - start, 1.0), 0.0, 1.0);
    float strength = 12.0 / max(densityCoeff, 0.1);
    return strength * ydFogDensityProfile(span, rain) * intensity * ydFogRainDensity(rain);
}

float ydFogHeightTau(float dist, float y0, float y1, float density, float falloff) {
    return dist * density * ydFogHeightAverage(y0, y1, float(GROUND_FOG_HEIGHT), falloff);
}

float ydGroundFogDensity(float rain, float twilight) {
    return GROUND_FOG_DENSITY * STYLE_FOG_MULT * twilight * (1.0 + rain * 1.4) * 0.0032;
}

float ydFogFactor(float tau) {
    return 1.0 - exp(-max(tau, 0.0));
}

#endif
