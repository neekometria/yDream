

#ifndef YDREAM_WATER_COLOR_INCLUDED
#define YDREAM_WATER_COLOR_INCLUDED


uniform float ydrWaterRain;
uniform float ydrWaterTemp;

vec3 underwaterFogColor(vec3 lightColor, float skyBrightness) {
    float lightLuma = dot(lightColor, vec3(0.2126, 0.7152, 0.0722));
    float dayFactor = clamp(lightLuma * 1.18, 0.0, 1.0);
    float lightLevel = mix(0.10, 1.0, dayFactor);
    float skyLevel = mix(0.45, 1.0, clamp(skyBrightness, 0.0, 1.0));

    vec3 tint = WATER_COLOR * (lightLevel * skyLevel * UNDERWATER_BRIGHTNESS);



    float tintLuma = dot(tint, vec3(0.2126, 0.7152, 0.0722));
    vec3 fog = mix(tint, (tint + vec3(tintLuma)) * 1.6 + vec3(0.02, 0.06, 0.07), 0.75);


    fog *= mix(1.0, 0.55, clamp(ydrWaterRain, 0.0, 1.0));



    float coldMix = clamp((0.2 - ydrWaterTemp) * 1.5, 0.0, 1.0);
    float warmMix = clamp((ydrWaterTemp - 1.0) * 1.2, 0.0, 1.0);
    fog *= mix(vec3(1.0), vec3(0.94, 0.98, 1.18), coldMix)
        * mix(vec3(1.0), vec3(1.04, 1.10, 0.92), warmMix);

    return fog;
}


vec3 underwaterTransmission(float absorbAmount) {
    return mix(vec3(1.0), vec3(0.30, 0.70, 1.0), clamp(absorbAmount, 0.0, 1.0));
}



vec3 ydr_water_underwater_fog_radiance(vec3 lightColor, float skyBrightness, float cameraPosY) {
    vec3 fog = underwaterFogColor(lightColor, skyBrightness);



    fog = mix(fog * vec3(0.90, 1.02, 1.26) * 0.88, fog, clamp((63.0 - cameraPosY) * 0.07, 0.0, 1.0));
    return fog;
}

#endif
