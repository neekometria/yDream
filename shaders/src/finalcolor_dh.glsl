#if defined THE_END
    if(isEyeInWater == 0 && FOG_ADJUST < 15.0) {
        vec3 ydEndWorldPos = position.xyz + cameraPosition;
        vec3 ydEndDir = normalize(position.xyz + vec3(0.0, 0.0001, 0.0));
        float ydEndAbyss = min(ydEndAbyssFactor(ydEndWorldPos.y), ydEndAbyssFactor(cameraPosition.y));
        vec3 ydEndFog = ydSkyFogColorAt(ydEndDir, cameraPosition.y) * ydEndAbyss;
        blockColor.rgb = mix(blockColor.rgb, ydEndFog, frogAdjust);
    }
#elif defined NETHER
    #ifdef FOG_ACTIVE
        if(isEyeInWater == 0 && FOG_ADJUST < 15.0) {
            blockColor.rgb = mix(blockColor.rgb, ydMediumColor(fogColor), frogAdjust);
            blockColor.rgb = ydMediumHeat(blockColor.rgb, gl_FogFragCoord, fogColor);
        }
    #endif
#else
    #ifdef FOG_ACTIVE
        #if MC_VERSION >= 11900
            vec3 fog_texture;
            if(darknessFactor > .01) {
                fog_texture = vec3(0.0);
            } else {
                fog_texture = texture2D(colortex7, gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY)).rgb;
            }
        #else
            vec3 fog_texture = texture2D(colortex7, gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY)).rgb;
        #endif

        // Identical colour grade to the vanilla terrain pass, so the DH distance
        // does not show a different fog colour than the near render distance.
        float fogGoldenHour = 1.0 - abs(dayNightMix * 2.0 - 1.0);
        fog_texture = mix(fog_texture, fog_texture * vec3(1.18, 0.90, 0.74) + vec3(0.025, 0.012, 0.0), clamp(fogGoldenHour * (0.55 * FOG_GOLDEN_TINT), 0.0, 1.0));
        fog_texture = ydreamFogColor(fog_texture, fogSunScatter, fogGoldenHour, rainStrength, abs(dayNightMix * 2.0 - 1.0));
        fog_texture = mix(vec3(dot(fog_texture, vec3(0.2126, 0.7152, 0.0722))), fog_texture, FOG_SATURATION) * FOG_BRIGHTNESS;

        if(isEyeInWater == 0) {
            blockColor.rgb = mix(blockColor.rgb, fog_texture, frogAdjust);
        }
        // Fog subaquatica e aplicada uma unica vez no composite_fragment.glsl
        // para vanilla e DH juntos (evita dupla extincao e preserva a janela de Snell no dh_water).

        #ifdef AERIAL_PERSPECTIVE_ON
            if (isEyeInWater == 0) {
                float aerialAmount = (1.0 - exp(-gl_FogFragCoord * (0.0026 * AERIAL_PERSPECTIVE_DISTANCE))) *
                    (AERIAL_PERSPECTIVE_STRENGTH * 0.36) * (1.0 + 0.55 * fogSunScatter * FOG_SUN_SCATTER) * (1.0 - frogAdjust);
                blockColor.rgb = mix(blockColor.rgb, fog_texture, aerialAmount);
            }
        #endif
    #endif
#endif

#if MC_VERSION >= 11900
    if(blindness > .01 || darknessFactor > .01) {
        blockColor.rgb = mix(blockColor.rgb, vec3(0.0), max(blindness, darknessLightFactor) * gl_FogFragCoord * 0.24);
    }
#else
    if(blindness > .01) {
        blockColor.rgb = mix(blockColor.rgb, vec3(0.0), blindness * gl_FogFragCoord * 0.24);
    }
#endif
