#if !defined THE_END && !defined NETHER
    #ifdef FOG_VOLUMETRIC
        fogSunScatter = 0.0;
        frogAdjust = 0.0;
    #else
        #if (VOL_LIGHT == 1 && !defined NETHER) || (VOL_LIGHT == 2 && defined SHADOW_CASTING && !defined NETHER) || defined UNKNOWN_DIM
            float fogDensityCoeff = FOG_DENSITY * FOG_ADJUST;
        #else
            float fogDensityCoeff = dayBlendFloat(
                FOG_SUNSET,
                FOG_DAY,
                FOG_NIGHT
            ) * FOG_ADJUST;
        #endif

        float fogIntensityCoeff = max(eyeBrightSmoothFloat.y * 0.004166666666666667, visibleSky);

        #ifdef DISTANT_HORIZONS
            float fogRange = (dhRenderDistance > 0) ? float(dhRenderDistance) : max(far, 1.0);
        #elif defined VOXY
            float fogRange = vxRenderDistance * 16.0;
        #else
            float fogRange = max(far, 1.0);
        #endif
        float fogTau = ydFogDistanceTau(gl_FogFragCoord, fogRange, fogDensityCoeff, fogIntensityCoeff, vertexRain);

        vec3 fogViewVec = normalize((gl_ModelViewMatrix * gl_Vertex).xyz);
        vec3 fogLightVec = normalize(sunPosition) * mix(1.0, -1.0, step(0.5, nightSelect));
        float fogLightCos = clamp(dot(fogViewVec, fogLightVec), 0.0, 1.0);
        fogSunScatter = fogLightCos * fogLightCos * (0.35 + 0.65 * fogLightCos * fogLightCos);

        #ifdef GROUND_FOG_ON
            float groundFogTwilight = 1.0 + 1.1 * (1.0 - smoothstep(0.0, 0.45, abs(sunElevation)));
            float groundFogDensity = ydGroundFogDensity(vertexRain, groundFogTwilight);
            fogTau += ydFogHeightTau(gl_FogFragCoord, cameraPosition.y, worldY, groundFogDensity * fogIntensityCoeff * 0.62, 0.055);
        #endif

        #ifdef FOG_NOISE_ON
            vec3 fogNoiseWorld = cameraPosition + (gbufferModelViewInverse * gl_ModelViewMatrix * gl_Vertex).xyz;
            fogTau *= mix(0.72, 1.18, ydFogPatchNoise(fogNoiseWorld));
        #endif

        frogAdjust = ydFogFactor(fogTau);
    #endif

#else
    fogSunScatter = 0.0;
    #include "/src/fog_sight.glsl"
    vec4 dimensionFogView = gl_ModelViewMatrix * gl_Vertex;
    vec3 dimensionFogRel = (gbufferModelViewInverse * dimensionFogView).xyz;
    float dimensionFogY = dimensionFogRel.y + cameraPosition.y;
    #ifdef NETHER
        frogAdjust = ydNetherFogFactor(gl_FogFragCoord, sight, dimensionFogY, frameTimeCounter);
    #else
        vec3 endFogPos = dimensionFogRel + cameraPosition;
        frogAdjust = ydEndFogFactor(gl_FogFragCoord, sight, endFogPos.y, ydEndDomainAt(endFogPos));
    #endif
#endif