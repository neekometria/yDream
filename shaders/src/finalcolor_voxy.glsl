#ifdef FOG_ACTIVE
    #if defined VOXY_WATER
        if(isEyeInWater == 0) {
            vec3 fog_texture = textureLod(gaux4, gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY), 0.0).rgb;
            blockColor.rgb = mix(blockColor.rgb, fog_texture, frogAdjust);
        }
    #elif defined NETHER
        blockColor.rgb = mix(blockColor.rgb, ydSkyFogColor(vec3(0.0)), frogAdjust);
        blockColor.rgb = netherHeatFog(blockColor.rgb, gl_FogFragCoord, fogColor);
    #else
        vec3 fog_texture = textureLod(gaux4, gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY), 0.0).rgb;
        blockColor.rgb = mix(blockColor.rgb, fog_texture, frogAdjust);
    #endif
#endif
