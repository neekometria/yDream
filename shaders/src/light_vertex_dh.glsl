tintColor = gl_Color;

#if defined THE_END || defined NETHER
    vec2 illumination = vec2(lmcoord.x, 1.0);
#else
    vec2 illumination = lmcoord;
#endif

illumination.y = max(illumination.y - 0.065, 0.0) * 1.06951871657754;
visibleSky = clamp(illumination.y, 0.0, 1.0);

#if defined UNKNOWN_DIM
    visibleSky = (visibleSky * 0.6) + 0.4;
#endif

dhVisibleSky = visibleSky;
dhSpecialLight = 0.0;

float blockLightLevel = clamp(illumination.x, 0.0, 1.0);
candleColor = ydreamBlockLightTint(blockLightLevel, CANDLE_BASELIGHT) * ydreamBlockLightCurve(blockLightLevel);
#ifdef NETHER
    // Mesmo reforco de luz de bloco do terreno vanilla: sem ele o LOD fica
    // visivelmente mais escuro que os chunks ao lado.
    candleColor *= NETHER_LAVA_LIGHT * vec3(1.0, 1.55, 0.75);
#endif
candleColor = clamp(candleColor, vec3(0.0), vec3(4.0));

#if defined THE_END
    vec3 astroVector = normalize(gbufferModelView * vec4(normalize(END_LIGHT_DIR), 0.0)).xyz;
#elif defined NETHER
    vec3 astroVector = normalize(gbufferModelView * vec4(0.0, 0.89442719, 0.4472136, 0.0)).xyz;
#else
    vec3 astroVector = normalize(sunPosition);
#endif

vec3 normal = gl_NormalMatrix * gl_Normal;
float astroLightStrength;

if (dot(normal, normal) > 0.0001) {
    normal = normalize(normal);
    astroLightStrength = dot(normal, astroVector);
} else {
    normal = vec3(0.0, 1.0, 0.0);
    astroLightStrength = 1.0;
}

#if defined THE_END || defined NETHER
    directLightStrength = astroLightStrength;
#else
    directLightStrength = mix(-astroLightStrength, astroLightStrength, dayNightMix);
#endif

float omniStrength = ((directLightStrength + 1.0) * 0.25) + 0.75;

#ifdef UNKNOWN_DIM
    directLightColor = texture2D(lightmap, vec2(0.0, lmcoord.y)).rgb;
#else
    directLightColor = dayBlend(LIGHT_SUNSET_COLOR, LIGHT_DAY_COLOR, LIGHT_NIGHT_COLOR);
    #if defined IS_IRIS && defined THE_END && MC_VERSION >= 12109
        directLightColor += (endFlashIntensity * endFlashIntensity * 0.1);
    #endif
#endif

directLightStrength = clamp(directLightStrength, 0.0, 1.0);

#if defined THE_END || defined NETHER
    omniLight = LIGHT_DAY_COLOR * omniStrength;

    #ifdef NETHER
        // Mesma luz ambiente que src/light_vertex.glsl usa no Nether, para o LOD
        // nao ficar mais escuro que o chunk vanilla ao lado.
        float netherHemisphere = dot(normal, normalize(gbufferModelView[1].xyz)) * 0.5 + 0.5;
        omniLight = (LIGHT_DAY_COLOR * omniStrength + ZENITH_DAY_COLOR * 0.6) * mix(1.15, 0.85, netherHemisphere);
        omniLight += netherLightHue(fogColor) * (NETHER_FILL * (1.0 - netherHemisphere));
    #endif
#else
    // USANDO O VERTEX RAIN DO BLOCO DO DH (mesmo fator 0.72 do terreno vanilla)
    directLightColor = mix(directLightColor, ZENITH_SKY_RAIN_COLOR * luma(directLightColor) * 0.4, vertexRain * 0.72);

    vec3 omniColor = mix(ZenithSkyColorRGB, directLightColor * 0.45, OMNI_TINT);
    float omniColorLuma = colorAverage(omniColor);

    float lumaRatio = AVOID_DARK_LEVEL / max(omniColorLuma, 0.0001);

    vec3 omniColorMin = omniColor * lumaRatio;
    omniColor = max(omniColor, omniColorMin);

    float hemisphere = dot(normal, normalize(gbufferModelView[1].xyz)) * 0.5 + 0.5;
    omniLight = mix(omniColorMin, omniColor, visibleSky) * omniStrength * mix(0.86, 1.05, hemisphere) * (AMBIENT_STRENGTH * STYLE_AMBIENT_MULT);
#endif

if (isEyeInWater == 0) {

    float visSky2 = visibleSky * visibleSky;
    float visSky4 = visSky2 * visSky2;
    float visSky8 = visSky4 * visSky4;
    float vis_sky_10 = visSky8 * visSky2;
    directLightStrength = mix(0.0, directLightStrength, vis_sky_10);
} else {
    directLightStrength = mix(0.0, directLightStrength, visibleSky);
}

if (dhMaterialId == DH_BLOCK_ILLUMINATED) {
    directLightStrength = 10.0;
    dhSpecialLight = 1.0;
} else if (dhMaterialId == DH_BLOCK_LAVA) {
    directLightStrength = 1.0;
    dhSpecialLight = 1.0;
}