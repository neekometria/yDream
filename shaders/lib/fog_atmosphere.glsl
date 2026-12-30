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

float ydFogDistanceTau(float dist, float range, float densityCoeff, float intensity, float rain) {
    float start = min(float(FOG_START_DISTANCE), range * 0.5);
    float span = clamp((dist - start) / max(range - start, 1.0), 0.0, 1.0);
    float strength = 12.0 / max(densityCoeff, 0.1);
    return strength * span * span * intensity * mix(1.0, 1.5, rain);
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
