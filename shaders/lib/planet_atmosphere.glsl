










vec3 venusSkyColor(vec3 worldDir, float skyElev, vec3 sunDir, float daylight,
                   vec3 zenith, vec3 horizon, float haze) {
    float up = clamp(skyElev, 0.0, 1.0);


    float path = 1.0 - exp(-haze * 2.2 * pow(1.0 - up, 1.4));
    vec3 sky = mix(zenith, horizon, clamp(path, 0.0, 1.0));


    sky = mix(vec3(luma(sky)), sky, 0.60);


    float cosSun = clamp(dot(worldDir, sunDir), -1.0, 1.0);
    float sunAngle = acos(cosSun);
    float glow = hgPhase(cosSun, 0.80) * 0.10 + exp(-sunAngle * 2.6) * 0.16;
    sky += vec3(1.0, 0.80, 0.46) * (glow * (0.55 + 0.45 * daylight));


    return sky * mix(0.70, 1.0, daylight);
}

float venusSunTransmittance(float sunElev, float opacity) {

    return exp(-opacity * 1.1 / max(sunElev, 0.12));
}

vec3 marsSkyColor(vec3 worldDir, float skyElev, vec3 sunDir, float daylight,
                  vec3 zenith, vec3 horizon, float dustTau, float haze) {
    float up = clamp(skyElev, 0.0, 1.0);


    float path = pow(1.0 - up, 1.7);
    float dust = 1.0 - exp(-dustTau * haze * (0.6 + 1.6 * path));
    vec3 sky = mix(zenith, horizon, clamp(dust, 0.0, 1.0));


    float cosSun = clamp(dot(worldDir, sunDir), -1.0, 1.0);
    float sunAngle = acos(cosSun);
    float aureole = exp(-sunAngle * 7.0) * 0.75 + hgPhase(cosSun, 0.75) * 0.10;
    aureole *= 0.55 + 0.45 * (1.0 - daylight);
    return mix(sky, vec3(0.50, 0.60, 0.82), clamp(aureole, 0.0, 0.85));
}
