#ifdef FOG_ACTIVE
#ifndef FOG_VOLUMETRIC
    #if defined THE_END
        if(isEyeInWater == 0) {
            vec3 ydEndWorldPos = worldPos.xyz + cameraPosition;
            vec3 ydEndDir = normalize(worldPos.xyz + vec3(0.0, 0.0001, 0.0));
            float ydEndAbyss = min(ydEndAbyssFactor(ydEndWorldPos.y), ydEndAbyssFactor(cameraPosition.y));
            vec3 ydEndFog = ydEndFogColor(ydSkyFogColorAt(ydEndDir, cameraPosition.y), ydEndAbyss);
            blockColor.rgb = mix(blockColor.rgb, ydEndFog, frogAdjust);
        }
    #elif defined VOXY_WATER
        if(isEyeInWater == 0) {
            vec3 fog_texture = textureLod(gaux4, gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY), 0.0).rgb;
            blockColor.rgb = mix(blockColor.rgb, fog_texture, frogAdjust);
        }
    #elif defined NETHER
        blockColor.rgb = mix(blockColor.rgb, ydMediumColor(fogColor), frogAdjust);
        blockColor.rgb = ydMediumHeat(blockColor.rgb, fogFragCoord, fogColor);
    #else
        vec3 fog_texture = textureLod(gaux4, gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY), 0.0).rgb;
        blockColor.rgb = mix(blockColor.rgb, fog_texture, frogAdjust);
    #endif
#endif
#endif
