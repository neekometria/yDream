#if !defined THE_END && !defined NETHER
    float fogIntensityCoeff = max(eyeBrightSmoothFloat.y * 0.004166666666666667, visibleSky);
    float dhFogEnd = (dhRenderDistance > 0) ? float(dhRenderDistance) : max(far, 1.0);
    frogAdjust = pow(
        clamp(gl_FogFragCoord / dhFogEnd, 0.0, 1.0) * fogIntensityCoeff,
        mix(fogDensityCoeff * 0.15, 0.5, vertexRain)
    );

    #ifdef GROUND_FOG_ON




        float groundFogY = position.y + cameraPosition.y;
        float groundFogHeight = exp(-max(groundFogY - float(GROUND_FOG_HEIGHT), 0.0) * 0.055);
        float groundFogTwilight = 1.0 + 1.1 * (1.0 - smoothstep(0.0, 0.45, abs(sunElevation)));
        float groundFogDensity = GROUND_FOG_DENSITY * STYLE_FOG_MULT * groundFogTwilight * (1.0 + getTerrainRain(groundFogY) * 1.4) * 0.0032;
        float groundFogAmount = (1.0 - exp(-gl_FogFragCoord * groundFogDensity * groundFogHeight)) * 0.62;
        frogAdjust = 1.0 - (1.0 - frogAdjust) * (1.0 - groundFogAmount * fogIntensityCoeff);
    #endif



    vec3 fogViewVec = normalize((mat3(gbufferModelView) * position.xyz) + vec3(0.0001));


vec3 fogLightVec = normalize(sunPosition) * mix(1.0, -1.0, step(0.5, nightSelect));
    float fogLightCos = clamp(dot(fogViewVec, fogLightVec), 0.0, 1.0);
    fogSunScatter = fogLightCos * fogLightCos * (0.35 + 0.65 * fogLightCos * fogLightCos);
#else


    fogSunScatter = 0.0;
    #include "/src/fog_sight.glsl"


    #ifdef NETHER
        frogAdjust = ydNetherFogFactor(gl_FogFragCoord, sight, position.y + cameraPosition.y, frameTimeCounter);
    #else
        vec3 endFogPosDH = position.xyz + cameraPosition;
        frogAdjust = ydEndFogFactor(gl_FogFragCoord, sight, endFogPosDH.y, ydEndDomainAt(endFogPosDH));
    #endif
#endif