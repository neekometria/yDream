#if !defined THE_END && !defined NETHER
    #ifdef FOG_VOLUMETRIC
        fogSunScatter = 0.0;
        frogAdjust = 0.0;
    #else
        float fogIntensityCoeff = max(eyeBrightSmoothFloat.y * 0.004166666666666667, visibleSky);
        float dhFogEnd = (dhRenderDistance > 0) ? float(dhRenderDistance) : max(far, 1.0);
        float fogTau = ydFogDistanceTau(gl_FogFragCoord, dhFogEnd, fogDensityCoeff, fogIntensityCoeff, vertexRain);

        #ifdef GROUND_FOG_ON
            float groundFogY = position.y + cameraPosition.y;
            float groundFogTwilight = 1.0 + 1.1 * (1.0 - smoothstep(0.0, 0.45, abs(sunElevation)));
            float groundFogDensity = ydGroundFogDensity(vertexRain, groundFogTwilight);
            fogTau += ydFogHeightTau(gl_FogFragCoord, cameraPosition.y, groundFogY, groundFogDensity * fogIntensityCoeff * 0.62, 0.055);
        #endif

        #ifdef FOG_NOISE_ON
            fogTau *= mix(0.72, 1.18, ydFogPatchNoise(position.xyz + cameraPosition));
        #endif

        frogAdjust = ydFogFactor(fogTau);



        vec3 fogViewVec = normalize((mat3(gbufferModelView) * position.xyz) + vec3(0.0001));


        vec3 fogLightVec = normalize(sunPosition) * mix(1.0, -1.0, step(0.5, nightSelect));
        float fogLightCos = clamp(dot(fogViewVec, fogLightVec), 0.0, 1.0);
        fogSunScatter = fogLightCos * fogLightCos * (0.35 + 0.65 * fogLightCos * fogLightCos);
    #endif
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