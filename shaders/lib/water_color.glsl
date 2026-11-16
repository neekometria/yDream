// Unified water fog/inscatter color helpers.
// Depends on config uniforms/macros (WATER_COLOR, UNDERWATER_BRIGHTNESS, ...).
#ifndef YDREAM_WATER_COLOR_INCLUDED
#define YDREAM_WATER_COLOR_INCLUDED

// Preenchidos em shaders.properties a partir de rainStrength / temperature.
uniform float ydrWaterRain;
uniform float ydrWaterTemp;

vec3 underwaterFogColor(vec3 lightColor, float skyBrightness) {
    float lightLuma = dot(lightColor, vec3(0.2126, 0.7152, 0.0722));
    float dayFactor = clamp(lightLuma * 1.18, 0.0, 1.0);
    float lightLevel = mix(0.10, 1.0, dayFactor);
    float skyLevel = mix(0.45, 1.0, clamp(skyBrightness, 0.0, 1.0));

    vec3 tint = WATER_COLOR * (lightLevel * skyLevel * UNDERWATER_BRIGHTNESS);
    // Olhando para cima o inscatter e a luz do ceu espalhada em poucos metros,
    // nao a cor do volume: sem dessaturar, a superficie vista de baixo saia
    // azul-marinho chapada em vez do ciano luminoso de agua rasa.
    float tintLuma = dot(tint, vec3(0.2126, 0.7152, 0.0722));
    vec3 fog = mix(tint, (tint + vec3(tintLuma)) * 1.6 + vec3(0.02, 0.06, 0.07), 0.75);

    // Chuva: o ambiente escurece e a névoa ficava clara demais, destoando.
    fog *= mix(1.0, 0.55, clamp(ydrWaterRain, 0.0, 1.0));

    // Bioma: frio puxa para o azul, quente para o verde-água. Só a cor da
    // névoa muda; opacidade/alcance continuam iguais.
    float coldMix = clamp((0.2 - ydrWaterTemp) * 1.5, 0.0, 1.0);
    float warmMix = clamp((ydrWaterTemp - 1.0) * 1.2, 0.0, 1.0);
    fog *= mix(vec3(1.0), vec3(0.94, 0.98, 1.18), coldMix)
        * mix(vec3(1.0), vec3(1.04, 1.10, 0.92), warmMix);

    return fog;
}

// Legacy tint used by simplified/fallback underwater paths.
vec3 underwaterTransmission(float absorbAmount) {
    return mix(vec3(1.0), vec3(0.30, 0.70, 1.0), clamp(absorbAmount, 0.0, 1.0));
}

// Base inscatter/fog radiance for a submerged camera, before per-path
// darkening (vertical depth / view distance) is applied by the caller.
vec3 ydr_water_underwater_fog_radiance(vec3 lightColor, float skyBrightness, float cameraPosY) {
    vec3 fog = underwaterFogColor(lightColor, skyBrightness);
    // Água rasa puxava um verde forte (G 1.35 > B 1.20), que é o verde
    // estranho visto de fora da água perto da superfície. Azul e mais fraco:
    // água rasa = véu leve, não uma placa esverdeada.
    fog = mix(fog * vec3(0.90, 1.02, 1.26) * 0.88, fog, clamp((63.0 - cameraPosY) * 0.07, 0.0, 1.0));
    return fog;
}

#endif
