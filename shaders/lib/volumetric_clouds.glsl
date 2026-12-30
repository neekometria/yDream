#include "/lib/cloud_noise.glsl"






float cloud_layer_entry(float baseY, float topY, vec3 origin, vec3 dir, float maxDist,
    out float tEnter, out float tExit) {
    float t0 = (baseY - origin.y) / dir.y;
    float t1 = (topY - origin.y) / dir.y;
    tEnter = max(min(t0, t1), 0.0);


    tExit = min(min(max(t0, t1), maxDist), CLOUD_MARCH_MAX);
    return tExit - tEnter;
}



float cloud_phase(float cosTheta) {
    float g = CLOUD_PHASE_G;
    float hg = (1.0 - g * g) / pow(1.0 + g * g - 2.0 * g * cosTheta, 1.5);
    return mix(0.25, hg, CLOUD_PHASE_STRENGTH) * 0.25;
}

vec3 get_cloud(vec3 eyeDirection, vec3 blockColor, float bright, float dither, vec3 base_pos, int samples, float umbral, vec3 cloudColor, vec3 darkCloudColor, vec3 lightDir, float maxDist, float atmosphereFade, out float cloudCoverage, out float cloudDistance) {
    cloudCoverage = 0.0;
    cloudDistance = 0.0;

    #if VOL_LIGHT == 0
    if (maxDist > 1e8) blockColor.rgb *= clamp(bright + ((dither - .5) * .1), 0.0, 1.0) * .3 + 1.0;
    #endif

    float umbralLower = cloud_umbral_with_density(umbral);
    #ifdef YDREAM_CLOUD_UPPER
    float umbralUpper = cloud_umbral_with_density(cloud_upper_umbral());
    #else
    float umbralUpper = 1.0;
    #endif




    float tEnterLower, tExitLower, tEnterUpper, tExitUpper;
    float lenLower = 0.0;
    float lenUpper = 0.0;
    if (abs(eyeDirection.y) > 0.0001) {
        lenLower = cloud_layer_entry(CLOUD_PLANE, CLOUD_LOWER_TOP_Y, base_pos, eyeDirection, maxDist, tEnterLower, tExitLower);
        #ifdef YDREAM_CLOUD_UPPER
        lenUpper = cloud_layer_entry(CLOUD_UPPER_BASE_Y, CLOUD_UPPER_TOP_Y, base_pos, eyeDirection, maxDist, tEnterUpper, tExitUpper);
        #endif
    } else {
        tEnterLower = 0.0; tExitLower = 0.0; tEnterUpper = 0.0; tExitUpper = 0.0;
    }


    if (base_pos.y > CLOUD_PLANE && base_pos.y < CLOUD_LOWER_TOP_Y && abs(eyeDirection.y) <= 0.0001) {
        tEnterLower = 0.0; tExitLower = CLOUD_MARCH_MAX; lenLower = CLOUD_MARCH_MAX;
    }
    #ifdef YDREAM_CLOUD_UPPER
    if (base_pos.y > CLOUD_UPPER_BASE_Y && base_pos.y < CLOUD_UPPER_TOP_Y && abs(eyeDirection.y) <= 0.0001) {
        tEnterUpper = 0.0; tExitUpper = CLOUD_MARCH_MAX; lenUpper = CLOUD_MARCH_MAX;
    }
    #endif



    bool upperClipped = false;
    #ifdef YDREAM_CLOUD_UPPER
    float upperSpanMax = CLOUD_UPPER_THICKNESS_Y * CLOUD_UPPER_SPAN;
    if (lenUpper > upperSpanMax) {
        tExitUpper = tEnterUpper + upperSpanMax;
        lenUpper = upperSpanMax;
        upperClipped = true;
    }
    #endif

    bool lowerValid = lenLower > 0.001;
    bool upperValid = lenUpper > 0.001;




    float camDensity = cloud_density_at(base_pos, umbralLower, umbralUpper, true);
    float interiorMask = smoothstep(0.08, 0.45, camDensity);

    if (!lowerValid && !upperValid) {
        if (interiorMask > 0.0) {
            cloudCoverage = interiorMask;
            cloudDistance = 8.0;
            blockColor = mix(blockColor, cloudColor * CLOUD_BRIGHTNESS, cloudCoverage);
        }
        return blockColor;
    }



    float cosTheta = dot(eyeDirection, lightDir);
    float phase = cloud_phase(cosTheta);

    vec3 accumLight = vec3(0.0);
    float transmittance = 1.0;
    float cloudCoverageRaw = 0.0;
    float weightedDist = 0.0;
    bool lowerFirst = !upperValid || !lowerValid || tEnterLower <= tEnterUpper;



    float upperBaseY = 0.0;
    float upperTopY = 0.0;
    #ifdef YDREAM_CLOUD_UPPER
        upperBaseY = CLOUD_UPPER_BASE_Y;
        upperTopY = CLOUD_UPPER_TOP_Y;
    #endif

    int passCount = (lowerValid && upperValid) ? 2 : 1;

    for (int pass = 0; pass < passCount; pass++) {
        #ifdef YDREAM_CLOUD_UPPER
        bool useUpper = upperValid && (!lowerValid || (passCount == 2 && ((pass == 0) ? !lowerFirst : lowerFirst)));
        #else
        bool useUpper = false;
        #endif
        float tA = tEnterLower;
        float tB = tExitLower;
        if (useUpper) {
            tA = tEnterUpper;
            tB = tExitUpper;
        }
        if (!useUpper && !lowerValid) continue;

        float span = tB - tA;
        if (span <= 0.001) continue;

        float layerTop = CLOUD_LOWER_TOP_Y;
        float layerBase = CLOUD_PLANE;
        #ifdef YDREAM_CLOUD_UPPER
        if (useUpper) { layerTop = upperTopY; layerBase = upperBaseY; }
        #endif
        float layerHeight = max(layerTop - layerBase, 1.0);





        int segSamples = samples;
        #ifdef YDREAM_CLOUD_UPPER
        if (useUpper) {
            int need = int(ceil(span / max(layerHeight * 0.25, 1.0)));
            if (need > 64) need = 64;
            if (need > segSamples) segSamples = need;
        }
        #endif
        if (segSamples < 4) segSamples = 4;
        if (segSamples > 96) segSamples = 96;





        float densScale = CLOUD_DECK_DENSITY * CLOUD_DENSITY;
        #ifdef YDREAM_CLOUD_UPPER
        if (useUpper) densScale = CLOUD_UPPER_DENSITY * CLOUD_DECK_DENSITY * CLOUD_DENSITY;
        #endif


        float jitter = fract(dither + 0.5);

        for (int i = 0; i < segSamples; i++) {
            float f = (float(i) + jitter) / float(segSamples);


            float fDist = mix(f, pow(f, CLOUD_STEP_POW), clamp(1.0 - abs(eyeDirection.y) * 1.5, 0.0, 1.0));
            float t = tA + span * fDist;
            vec3 p = base_pos + eyeDirection * t;
            float stepLen = span / float(segSamples) * mix(1.0, CLOUD_STEP_POW * pow(max(f, 0.001), CLOUD_STEP_POW - 1.0), clamp(1.0 - abs(eyeDirection.y) * 1.5, 0.0, 1.0));
            stepLen = min(stepLen, span);

            float dens = cloud_layer_density(p, CLOUD_PLANE, CLOUD_LOWER_TOP_Y, umbralLower, true);
            #ifdef YDREAM_CLOUD_UPPER
            if (useUpper) {
                dens = cloud_layer_density(p, upperBaseY, upperTopY, umbralUpper, true);
            }
            #endif
            dens *= densScale;
            if (dens <= 0.001) continue;



            float sunDepth = 0.0;
            if (lightDir.y > 0.02) {
                float toSunTop = (layerTop - p.y) / lightDir.y;
                float cap = min(toSunTop, 300.0);
                const int LIGHT_STEPS = 4;
                for (int j = 0; j < LIGHT_STEPS; j++) {
                    float fj = (float(j) + 0.5) / float(LIGHT_STEPS);
                    vec3 lp = p + lightDir * (cap * fj);
                    if (lp.y < layerBase) break;
                    float ld = cloud_layer_density(lp, CLOUD_PLANE, CLOUD_LOWER_TOP_Y, umbralLower, false);
                    #ifdef YDREAM_CLOUD_UPPER
                    if (useUpper) {
                        ld = cloud_layer_density(lp, upperBaseY, upperTopY, umbralUpper, false);
                    }
                    #endif
                    sunDepth += ld * densScale * (cap / float(LIGHT_STEPS));
                }
                #ifdef YDREAM_CLOUD_UPPER

                if (!useUpper && CLOUD_UPPER_BASE_Y > p.y) {
                    float tUp = (CLOUD_UPPER_BASE_Y - p.y) / lightDir.y;
                    if (tUp > 0.0 && tUp < 9000.0) {
                        vec3 upEntry = p + lightDir * tUp;
                        float upTopT = (CLOUD_UPPER_TOP_Y - p.y) / lightDir.y;
                        float upLen = min(upTopT - tUp, 400.0);
                        if (upLen > 0.0) {

                            float u0 = cloud_layer_density(upEntry, CLOUD_UPPER_BASE_Y, CLOUD_UPPER_TOP_Y, umbralUpper, false);
                            vec3 upMid = p + lightDir * (tUp + upLen * 0.5);
                            float u1 = cloud_layer_density(upMid, CLOUD_UPPER_BASE_Y, CLOUD_UPPER_TOP_Y, umbralUpper, false);
                            sunDepth += (u0 + u1) * 0.5 * upLen * CLOUD_UPPER_DENSITY * CLOUD_DECK_DENSITY * CLOUD_DENSITY;
                        }
                    }
                }
                #endif
            }





            float sunTrans = exp(-sunDepth * CLOUD_SUN_EXTINCTION * CLOUD_SHADOW_STRENGTH);
            float multi = mix(sunTrans, pow(sunTrans, 0.35), 0.50);
            float sunUp = smoothstep(0.0, 0.10, lightDir.y);
            float relY = clamp((p.y - layerBase) / layerHeight, 0.0, 1.0);
            float skyFill = mix(0.45, 1.0, smoothstep(0.0, 0.85, relY));
            float heightSun = mix(0.55, 1.0, smoothstep(0.0, 0.90, relY));
            float scatter = clamp(multi * (0.65 + 3.0 * phase), 0.0, 1.9) * sunUp;
            vec3 sampleColor = darkCloudColor * (0.55 + 0.55 * skyFill)
                + cloudColor * (scatter * heightSun * 0.95);
            sampleColor += cloudColor * (pow(max(cosTheta, 0.0), 12.0) * 0.35 * multi * sunUp);



            float endFade = 1.0;
            #ifdef YDREAM_CLOUD_UPPER
            if (useUpper && upperClipped) {
                endFade = 1.0 - smoothstep(0.70, 1.0, fDist);
            }
            #endif
            float stepDens = dens * stepLen * CLOUD_EXTINCTION * mix(1.0, RAIN_CLOUD_DENSITY, pow(clamp(rainStrength, 0.0, 1.0), 0.8) * 0.6);
            float stepTrans = exp(-stepDens);
            float alpha = (1.0 - stepTrans) * endFade;

            accumLight += transmittance * alpha * sampleColor;
            cloudCoverageRaw += transmittance * alpha;
            weightedDist += transmittance * alpha * t;
            transmittance *= stepTrans;

            if (transmittance < 0.02) break;
        }
        if (transmittance < 0.02) break;
    }

    float cloudOpacity = clamp(1.0 - transmittance, 0.0, 1.0);
    if (cloudOpacity <= 0.0005) {
        if (interiorMask > 0.0) {
            cloudCoverage = interiorMask;
            cloudDistance = 8.0;
            blockColor = mix(blockColor, cloudColor * CLOUD_BRIGHTNESS, cloudCoverage);
        }
        return blockColor;
    }

    vec3 cloudResult = accumLight / max(cloudOpacity, 0.001);


    cloudDistance = weightedDist / max(cloudCoverageRaw, 0.001);


    float nightCloudSheer = 1.0 - 0.34 * (1.0 - smoothstep(-0.18, 0.02, sunElevation)) * (1.0 - cloudOpacity) * (1.0 - getAltitudeRain());


    float marchFade = 1.0 - smoothstep(CLOUD_MARCH_MAX * CLOUD_MARCH_FADE, CLOUD_MARCH_MAX, cloudDistance);
    cloudCoverage = clamp(cloudOpacity * nightCloudSheer * marchFade, 0.0, 1.0);
    if (maxDist > 1e8) cloudCoverage = clamp(cloudOpacity * marchFade, 0.0, 1.0);



    float aerial = 1.0 - exp(-cloudDistance / CLOUD_AERIAL_DISTANCE);
    cloudResult = mix(cloudResult, blockColor, clamp(aerial, 0.0, 0.85) * (maxDist > 1e8 ? 0.0 : 1.0));

    cloudResult *= CLOUD_BRIGHTNESS * atmosphereFade;

    cloudCoverage = mix(cloudCoverage, 1.0, interiorMask);
    blockColor = mix(blockColor, cloudResult, cloudCoverage);
    return blockColor;
}





vec3 get_cloud_reflection(vec3 eyeDirection, vec3 blockColor, vec3 base_pos,
    float umbral, vec3 cloudColor, vec3 darkCloudColor, vec3 lightDir) {
    if (eyeDirection.y <= 0.0001) return blockColor;

    vec3 accum = vec3(0.0);
    float transmittance = 1.0;
    float cosTheta = dot(eyeDirection, lightDir);
    float phase = cloud_phase(cosTheta);
    float sunUp = smoothstep(0.0, 0.10, lightDir.y);
    float umbralLower = cloud_umbral_with_density(umbral);
    #ifdef YDREAM_CLOUD_UPPER
        float umbralUpper = cloud_umbral_with_density(cloud_upper_umbral());
    #endif

    for (int pass = 0; pass < 2; pass++) {
        bool upper = pass == 1;
        #ifndef YDREAM_CLOUD_UPPER
        if (upper) break;
        #endif
        float baseY = CLOUD_PLANE;
        float topY = CLOUD_LOWER_TOP_Y;
        float layerUmbral = umbralLower;
        float densityScale = CLOUD_DECK_DENSITY * CLOUD_DENSITY;
        #ifdef YDREAM_CLOUD_UPPER
        if (upper) {
            baseY = CLOUD_UPPER_BASE_Y;
            topY = CLOUD_UPPER_TOP_Y;
            layerUmbral = umbralUpper;
            densityScale = CLOUD_UPPER_DENSITY * CLOUD_DECK_DENSITY * CLOUD_DENSITY;
        }
        #endif
        float tMid = ((baseY + topY) * 0.5 - base_pos.y) / eyeDirection.y;
        if (tMid <= 0.0 || tMid > CLOUD_MARCH_MAX) continue;

        vec3 p = base_pos + eyeDirection * tMid;
        float cov = cloud_coverage_at(p.xz, layerUmbral, upper);
        if (cov <= 0.001) continue;
        float opacity = clamp(cov * densityScale * 0.45, 0.0, 1.0);

        float sunTrans = exp(-cov * 0.9 * CLOUD_SHADOW_STRENGTH);
        float multi = mix(sunTrans, pow(sunTrans, 0.35), 0.5);
        float scatter = clamp(multi * (0.65 + 3.0 * phase), 0.0, 1.9) * sunUp;
        vec3 sampleColor = darkCloudColor * (0.55 + 0.55 * 0.72)
            + cloudColor * (scatter * 0.80 * 0.95);
        sampleColor += cloudColor * (pow(max(cosTheta, 0.0), 12.0) * 0.35 * multi * sunUp);

        accum += transmittance * opacity * sampleColor;
        transmittance *= 1.0 - opacity;
        if (transmittance < 0.02) break;
    }

    float cloudOpacity = clamp(1.0 - transmittance, 0.0, 1.0);
    if (cloudOpacity <= 0.0005) return blockColor;
    vec3 cloudResult = accum / max(cloudOpacity, 0.001) * CLOUD_BRIGHTNESS;
    return mix(blockColor, cloudResult, cloudOpacity);
}
