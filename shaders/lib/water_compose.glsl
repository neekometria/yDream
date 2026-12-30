





#ifndef YDREAM_WATER_COMPOSE_INCLUDED
#define YDREAM_WATER_COMPOSE_INCLUDED

#include "/lib/water_body.glsl"

vec3 ydr_water_compose(
    vec3 fragpos,
    vec3 normal,
    vec3 surfaceColor,
    vec3 skyReflect,
    vec3 bedColor,
    float thickness,
    float fresnel,
    float visibleSky,
    vec3 lightColor
) {
    vec3 result = water_body(surfaceColor, bedColor, thickness);

    #if defined UNDERWATER_FX && !defined NETHER && !defined THE_END
        if (isEyeInWater == 1) {





            vec3 geometricUp = normalize(vec3(gbufferModelViewInverse[0].y,
                gbufferModelViewInverse[1].y, gbufferModelViewInverse[2].y));
            float cosIncident = clamp(abs(dot(geometricUp, normalize(-fragpos))), 0.0, 1.0);
            float sinTransmitted = sqrt(max(0.0, 1.0 - cosIncident * cosIncident)) / 1.333;
            float cosTransmitted = sqrt(max(0.0, 1.0 - sinTransmitted * sinTransmitted));


            float windowMask = smoothstep(0.06, 0.28, cosTransmitted);




            float camDepth = length(fragpos) * cosIncident;



            float windowDepth = exp(-max(camDepth - UNDERWATER_DEEP_THRESHOLD, 0.0) *
                0.05 * UNDERWATER_DARKNESS);
            float skyDepthDark = exp(-camDepth * 0.015 * UNDERWATER_DARKNESS);
            windowMask *= windowDepth;

            vec2 screenUV = gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY);



            float wobbleT = frameTimeCounter * 0.35;
            vec2 hazeA = texture2D(noisetex, screenUV * vec2(6.0, 8.0) + vec2(wobbleT, -wobbleT)).rg - 0.5;
            vec2 hazeB = texture2D(noisetex, screenUV * vec2(3.0, 4.0) - vec2(wobbleT * 0.7, wobbleT * 0.4)).gb - 0.5;
            vec2 windowUV = clamp(screenUV + normal.xy * 0.03 + (hazeA + hazeB * 1.4) * 0.018,
                vec2(pixelSizeX, pixelSizeY), vec2(1.0) - vec2(pixelSizeX, pixelSizeY));



            vec3 windowWorldDir = normalize(mat3(gbufferModelViewInverse) *
                normalize((gbufferProjectionInverse * vec4(windowUV * 2.0 - 1.0, 1.0, 1.0)).xyz));
            vec3 transmittedSky = texture2D(gaux4, windowUV).rgb * vec3(0.62, 0.83, 1.0);



            float shimmerPos = frameTimeCounter * 0.45;
            float shimmerA = texture2D(noisetex, windowUV * vec2(14.0, 20.0) + vec2(shimmerPos, -shimmerPos)).g;
            float shimmerB = texture2D(noisetex, windowUV * vec2(9.0, 13.0) - vec2(shimmerPos * 0.7, shimmerPos * 0.5)).g;
            transmittedSky *= 1.0 + (shimmerA * shimmerB - 0.42) * 0.55;




            vec3 astroWorld = normalize(mat3(gbufferModelViewInverse) *
                mix(moonPosition, sunPosition, step(0.5, dayNightMix)));
            float astroVisible = smoothstep(-0.05, 0.12, dot(astroWorld, geometricUp)) * (1.0 - rainStrength);
            float sunAlign = max(dot(windowWorldDir, astroWorld), 0.0);
            float sunGlow = pow(sunAlign, 40.0) * 0.15 + pow(sunAlign, 400.0) * 0.85;
            transmittedSky += lightColor * (sunGlow * astroVisible * skyDepthDark);




            #ifdef YDR_WATER_WINDOW_CLOUDS
                float windowCloudCoverage;
                float windowCloudDistance;
                transmittedSky = max(get_cloud(windowWorldDir,
                    transmittedSky, 0.0, rDither(gl_FragCoord.xy), cameraPosition,
                    int(CLOUD_STEPS_AVG * 0.5), umbral, cloudColor, darkCloudColor,
                    normalize((gbufferModelViewInverse * vec4(sunPosition, 0.0)).xyz) *
                        mix(-1.0, 1.0, step(0.5, dayNightMix)), 1e9, 1.0,
                    windowCloudCoverage, windowCloudDistance), vec3(0.0));
            #endif





            bool windowHasTerrain = texture2D(depthtex1, windowUV).r < 0.9999;
            #ifdef DISTANT_HORIZONS


                float windowDHDepth = texture2D(dhDepthTex1, windowUV).r;
                if (!(windowDHDepth > 0.000001 && windowDHDepth < 0.999999)) {
                    windowDHDepth = texture2D(dhDepthTex0, windowUV).r;
                }
                windowHasTerrain = windowHasTerrain ||
                    (windowDHDepth > 0.000001 && windowDHDepth < 0.999999);
            #endif
            if (windowHasTerrain) {
                transmittedSky = texture2D(gaux1, windowUV).rgb * vec3(0.62, 0.83, 1.0);
            }

            transmittedSky *= skyDepthDark;

            vec3 tirRadiance = underwaterFogColor(lightColor, visibleSky) * 0.42 + WATER_COLOR * 0.18;

            tirRadiance *= ydr_water_depth_darkening(camDepth);

            result = mix(tirRadiance, transmittedSky, clamp(windowMask, 0.0, 1.0));
            return result;
        }
    #endif




    if (isEyeInWater == 0) {


        vec3 reflectColor = skyReflect * visibleSky;

        #if YDREAM_WATER_SSR_STEPS > 0
            vec2 screenUV = gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY);
            vec4 ssr = ydr_water_ssr(screenUV, fragpos, normal, reflectColor);
            reflectColor = mix(reflectColor, ssr.rgb, ssr.a);
        #endif

        #if WATER_REFLECTIONS == 0


            const float surfaceStrength = 0.35;
        #else
            const float surfaceStrength = WATER_REFLECT_STRENGTH;
        #endif

        result = mix(result, reflectColor, clamp(fresnel * surfaceStrength, 0.0, 1.0));
        return result;
    }

    return result;
}

#endif
