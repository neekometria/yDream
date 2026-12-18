float cloudShape(float v) {
    #ifdef CLOUD_ROUNDED
    return sqrt(max(v, 0.0));
    #else
    return v;
    #endif
}

#include "/lib/cloud_noise.glsl"

float cloudField(vec2 posXZ) {
    return cloud_field(posXZ);
}

vec3 get_cloud(vec3 eyeDirection, vec3 blockColor, float bright, float dither, vec3 base_pos, int samples, float umbral, vec3 cloudColor, vec3 darkCloudColor, vec3 lightDir, float maxDist, float atmosphereFade, out float cloudCoverage) {
    cloudCoverage = 0.0;

    #if VOL_LIGHT == 0
    if (maxDist > 1e8) blockColor.rgb *= clamp(bright + ((dither - .5) * .1), 0.0, 1.0) * .3 + 1.0;
    #endif

    umbral = clamp(umbral / CLOUD_DENSITY, 0.0, 0.99);

    float belowLayer = 1.0 - smoothstep(CLOUD_PLANE - 20.0, CLOUD_PLANE + 5.0, base_pos.y);
    #ifdef YDREAM_CLOUD_UPPER
    // Entre as camadas, olhar para cima e ver a superior de baixo: aplica o
    // mesmo fade de horizonte de quem esta abaixo. Olhando para baixo (inferior
    // vista de cima) ou acima do topo, o horizonte fica cheio.
    float belowUpper = 1.0 - smoothstep(CLOUD_UPPER_BASE_Y - 20.0, CLOUD_UPPER_BASE_Y + 5.0, base_pos.y);
    belowLayer = max(belowLayer, belowUpper * step(0.0, eyeDirection.y));
    #endif
    float horizonFade = mix(1.0, clamp((eyeDirection.y - 0.06) * 5.0, 0.0, 1.0), belowLayer);
    if (maxDist > 1e8) {
        horizonFade = 1.0;
    }
    
    float dif_sup = CLOUD_PLANE_SUP - CLOUD_PLANE_CENTER;
    float dif_inf = CLOUD_PLANE_CENTER - CLOUD_PLANE;

    float layerEdgeFade = 10.0;
    float insideLayer = smoothstep(CLOUD_PLANE - layerEdgeFade, CLOUD_PLANE + layerEdgeFade, base_pos.y) *
        (1.0 - smoothstep(CLOUD_PLANE_SUP - layerEdgeFade, CLOUD_PLANE_SUP + layerEdgeFade, base_pos.y));

    vec2 camPosXZ = base_pos.xz;
    vec2 camWarp = cloud_warp(camPosXZ);
    // Mesmo ruído de detalhe/erosão da marcha: a superfície que define se a
    // câmera está dentro da nuvem precisa bater com a superfície visível.
    float camValue = mix(cloud_field_with_warp(camPosXZ, camWarp),
        texture2D(YDREAM_CLOUD_NOISE_TEX, (camPosXZ * 0.0016) - (frameTimeCounter * CLOUD_HI_FACTOR * 1.6)).r,
        CLOUD_DETAIL_WEIGHT);
    float camErosion = texture2D(YDREAM_CLOUD_NOISE_TEX, (camPosXZ * 0.0049) + vec2(frameTimeCounter * CLOUD_HI_FACTOR * 2.2, 0.37)).r;
    #ifdef CLOUD_LIGHT_ENHANCED
    camValue += (camErosion - 0.5) * 0.20 * (1.0 - camValue);
    #else
    camValue += (camErosion - 0.5) * 0.12 * (1.0 - camValue);
    #endif
    float cameraField = clamp((camValue - umbral) / max(1.0 - umbral, 0.001), 0.0, 1.0);
    float cameraShape = clamp(cloudShape(cameraField), 0.0, 1.0);
    float cameraSurfaceInf = CLOUD_PLANE_CENTER - cameraShape * dif_inf * CLOUD_INF_SCALE;
    float cameraSurfaceSup = CLOUD_PLANE_CENTER + cameraShape * dif_sup * CLOUD_SUP_SCALE;

    #ifdef YDREAM_CLOUD_UPPER
    vec3 camColumn = cloud_column_field_with_warp(camPosXZ, camWarp);
    #elif CLOUD_TOWERS == 1
    // Consistencia: se a camera estiver perto/na torre, o shape da camera
    // acompanha a coluna (a bigorna nao afeta o interior da camera).
    vec3 camColumn = cloud_column_field_with_warp(camPosXZ, camWarp);
    vec2 camTower = camColumn.xy;
    if (camTower.y > 0.001) {
        cameraSurfaceSup = max(cameraSurfaceSup, CLOUD_PLANE_CENTER + dif_sup * CLOUD_SUP_SCALE * (1.0 + camTower.y * 2.4));
        cameraSurfaceInf = min(cameraSurfaceInf, CLOUD_PLANE_CENTER - dif_inf * CLOUD_INF_SCALE * (1.0 + camTower.y * 0.6));
    }
    #endif
    float insideCloud = smoothstep(cameraSurfaceInf - 20.0, cameraSurfaceInf + 20.0, base_pos.y) *
        (1.0 - smoothstep(cameraSurfaceSup - 20.0, cameraSurfaceSup + 20.0, base_pos.y));

    // Em um buraco entre nuvens cameraShape == 0 e as duas superficies colapsam
    // em CLOUD_PLANE_CENTER. Sem este gate o smoothstep vira um degrau de 40
    // blocos e interiorAmount = 1 pinta a tela inteira de nuvem ao cruzar a
    // altitude do plano, mesmo sem nenhuma nuvem ali.
    insideCloud *= smoothstep(4.0, 40.0, cameraSurfaceSup - cameraSurfaceInf);

    float interiorAmount = insideLayer * insideCloud;
    #ifdef YDREAM_CLOUD_UPPER
    float camUpper = camColumn.z;
    float camUpperHalf = CLOUD_UPPER_THICKNESS_Y * 0.5 * camUpper;
    float camUpperBaseY = CLOUD_UPPER_MID_Y - camUpperHalf;
    float camUpperTopY = CLOUD_UPPER_MID_Y + camUpperHalf;
    float camUpperInside = smoothstep(camUpperBaseY - 20.0, camUpperBaseY + 20.0, base_pos.y) *
        (1.0 - smoothstep(camUpperTopY - 20.0, camUpperTopY + 20.0, base_pos.y));
    camUpperInside *= smoothstep(4.0, 40.0, camUpperTopY - camUpperBaseY) * smoothstep(0.001, 0.05, camUpper);
    interiorAmount = max(interiorAmount, camUpperInside);
    #endif

    // Dentro de um deck o horizonte some: sem fade de horizonte nem mistura da
    // cor do cenário na nuvem.
    float interiorMask = smoothstep(0.05, 0.25, interiorAmount);
    horizonFade = mix(horizonFade, 1.0, interiorMask);

    float safeY = max(abs(eyeDirection.y), 0.001);
    float dirYSign = eyeDirection.y < 0.0 ? -1.0 : 1.0;
    
    float view_y_inv = 1.0 / safeY;
    view_y_inv = min(view_y_inv, 6.0);
    float plane_distance_inf = (CLOUD_PLANE - base_pos.y) / (dirYSign * safeY);
    #ifdef YDREAM_CLOUD_UPPER
    float plane_distance_sup = (CLOUD_LOWER_TOP_Y - base_pos.y) / (dirYSign * safeY);
    #else
    float plane_distance_sup = (CLOUD_PLANE_SUP - base_pos.y) / (dirYSign * safeY);
    #endif
    
    float plane_distance_start = max(min(plane_distance_inf, plane_distance_sup), 0.0);
    float plane_distance_end = max(plane_distance_inf, plane_distance_sup);

    plane_distance_start = min(plane_distance_start, maxDist);
    plane_distance_end = min(plane_distance_end, maxDist);

    float maxRayDist = (CLOUD_PLANE_SUP - CLOUD_PLANE) * 4.0;
    plane_distance_end = min(plane_distance_end, plane_distance_start + maxRayDist);
    bool baseValid = plane_distance_end > plane_distance_start + 0.001;

    #ifdef YDREAM_CLOUD_UPPER
    // A lacuna entre os decks e sempre vazia: o trecho superior comeca direto
    // em CLOUD_UPPER_BASE_Y.
    float upper_distance_inf = (CLOUD_UPPER_BASE_Y - base_pos.y) / (dirYSign * safeY);
    float upper_distance_sup = (CLOUD_UPPER_TOP_Y - base_pos.y) / (dirYSign * safeY);
    float upper_distance_start = max(min(upper_distance_inf, upper_distance_sup), 0.0);
    float upper_distance_end = max(upper_distance_inf, upper_distance_sup);
    upper_distance_start = min(upper_distance_start, maxDist);
    upper_distance_end = min(upper_distance_end, maxDist);
    float upperMaxRayDist = (CLOUD_UPPER_TOP_Y - CLOUD_UPPER_BASE_Y) * 6.0;
    upper_distance_end = min(upper_distance_end, upper_distance_start + upperMaxRayDist);
    bool upperValid = upper_distance_end > upper_distance_start + 0.001;
    int upperSamples = samples / 4 < 4 ? 4 : samples / 4;
    bool upperFirst = upperValid && (!baseValid || upper_distance_start < plane_distance_start);
    #else
    bool upperValid = false;
    bool upperFirst = false;
    #endif

    // CORREÇÃO PARA O REFLEXO: Se for a água (maxDist infinito), não aplicar fade de distância nem de horizonte.
    if (maxDist > 1e8) {
        horizonFade = 1.0;
    }
    float distToCloud = plane_distance_start;
    #ifdef YDREAM_CLOUD_UPPER
    if (upperValid && (!baseValid || upperFirst)) {
        distToCloud = upper_distance_start;
    }
    #endif
    float fadeStart = 10000.0;
    float fadeEnd = 15000.0;
    #ifdef YDREAM_CLOUD_UPPER
    float heightBoost = max(CLOUD_VOLUME_TOP - 515.0, 0.0) * 2.5;
    fadeStart += heightBoost;
    fadeEnd += heightBoost * 1.5;
    #endif
    float distanceFade = 1.0 - smoothstep(fadeStart, fadeEnd, distToCloud);
    if (maxDist > 1e8) {
        distanceFade = 1.0;
    }

    if (baseValid || upperValid) {

        float dist_aux_coeff = (CLOUD_PLANE_SUP - CLOUD_PLANE) * 0.075;
        float dist_aux_coeff_blur = dist_aux_coeff * 0.3;
        #ifdef YDREAM_CLOUD_UPPER
        float upper_dist_aux_coeff = (CLOUD_UPPER_TOP_Y - CLOUD_LOWER_TOP_Y) * 0.075;
        float upper_dist_aux_coeff_blur = upper_dist_aux_coeff * 0.3;
        #endif

        float opacity_y_factor = mix(view_y_inv, 1.0, interiorAmount);
        float opacity_dist = dist_aux_coeff * 2.0 * opacity_y_factor;

        float cloud_value = 0.0;
        float density = 0.0;
        bool first_contact = true;
        vec3 firstPos = eyeDirection * plane_distance_start + base_pos;
        float firstValue = 0.0;
        #ifdef YDREAM_CLOUD_UPPER
        firstPos = eyeDirection * (upperFirst ? upper_distance_start : plane_distance_start) + base_pos;
        float firstLayerUpper = 0.0;
        #endif

        int passCount = 1;
        #ifdef YDREAM_CLOUD_UPPER
        passCount = (baseValid && upperValid) ? 2 : 1;
        #endif

        for (int pass = 0; pass < passCount; pass++) {
            bool useUpper = false;
            float segStart = plane_distance_start;
            float segEnd = plane_distance_end;
            int segSamples = samples;
            #ifdef YDREAM_CLOUD_UPPER
            useUpper = upperFirst ? (pass == 0) : (pass == 1);
            if (!(useUpper ? upperValid : baseValid)) continue;
            segStart = useUpper ? upper_distance_start : plane_distance_start;
            segEnd = useUpper ? upper_distance_end : plane_distance_end;
            segSamples = useUpper ? upperSamples : samples;
            #endif
            if (cloud_value >= opacity_dist) break;

            vec3 intersection_pos = (eyeDirection * segStart) + base_pos;
            vec3 intersection_pos_sup = (eyeDirection * segEnd) + base_pos;
            vec3 increment = (intersection_pos_sup - intersection_pos) / float(segSamples);
            float increment_dist = length(increment);
            intersection_pos += (increment * dither);

            for (int i = 0; i < segSamples; i++) {
                vec2 sampleXZ = intersection_pos.xz;
                vec2 sampleWarp = cloud_warp(sampleXZ);
                float fieldValue = cloud_field_with_warp(sampleXZ, sampleWarp);
                float detailNoise = texture2D(YDREAM_CLOUD_NOISE_TEX, (sampleXZ * 0.0016) - (frameTimeCounter * CLOUD_HI_FACTOR * 1.6)).r;
                float current_value = mix(fieldValue, detailNoise, CLOUD_DETAIL_WEIGHT);

                #ifdef CLOUD_LIGHT_ENHANCED
                float erosionNoise = texture2D(YDREAM_CLOUD_NOISE_TEX, (sampleXZ * 0.0049) + vec2(frameTimeCounter * CLOUD_HI_FACTOR * 2.2, 0.37)).r;
                current_value += (erosionNoise - 0.5) * 0.20 * (1.0 - current_value);
                #else
                float erosionNoise = texture2D(YDREAM_CLOUD_NOISE_TEX, (sampleXZ * 0.0049) + vec2(frameTimeCounter * CLOUD_HI_FACTOR * 2.2, 0.37)).r;
                current_value += (erosionNoise - 0.5) * 0.12 * (1.0 - current_value);
                #endif

                current_value = (current_value - umbral) / (1.0 - umbral);

                float shapedValue = cloudShape(current_value);
                float surface_inf = CLOUD_PLANE_CENTER - (shapedValue * dif_inf * CLOUD_INF_SCALE);
                float surface_sup = CLOUD_PLANE_CENTER + (shapedValue * dif_sup * CLOUD_SUP_SCALE);

                #ifndef YDREAM_CLOUD_UPPER
                #if CLOUD_TOWERS == 1
                // Torre de tempestade rara: coluna central muito mais alta e funda
                // (o cogumelo) + bigorna, um anel largo e fino no topo.
                vec2 towerF = cloud_column_field_with_warp(sampleXZ, sampleWarp).xy;
                if (towerF.x > 0.001) {
                    float towerTop = CLOUD_PLANE_CENTER + dif_sup * CLOUD_SUP_SCALE * (1.0 + towerF.y * 2.4);
                    float towerBot = CLOUD_PLANE_CENTER - dif_inf * CLOUD_INF_SCALE * (1.0 + towerF.y * 0.6);
                    float anvilTop = CLOUD_PLANE_CENTER + dif_sup * CLOUD_SUP_SCALE * (0.75 + 0.55 * towerF.x);
                    float anvilInf = anvilTop - 48.0;
                    surface_sup = max(surface_sup, mix(anvilTop, towerTop, towerF.y));
                    surface_inf = mix(min(surface_inf, anvilInf), towerBot, towerF.y);
                }
                #endif
                #endif

                float baseOpacity = 0.0;
                float cloud_thickness = surface_sup - surface_inf;
                if (intersection_pos.y > surface_inf && intersection_pos.y < surface_sup) {
                    baseOpacity = min(increment_dist, cloud_thickness);
                }
                else if (cloud_thickness > 0.0 && i > 0) {
                    float distance_aux = min(abs(intersection_pos.y - surface_inf), abs(intersection_pos.y - surface_sup));
                    if (distance_aux < dist_aux_coeff_blur) {
                        float blur_factor = 1.0 - (distance_aux / dist_aux_coeff_blur);
                        baseOpacity = min(blur_factor * increment_dist, cloud_thickness);
                    }
                }

                float upperOpacity = 0.0;
                #ifdef YDREAM_CLOUD_UPPER
                float upperMask = 0.0;
                float upperTopY = 0.0;
                if (useUpper) {
                    vec3 column = cloud_column_field_with_warp(sampleXZ, sampleWarp);
                    upperMask = column.z;
                    float upperHalf = CLOUD_UPPER_THICKNESS_Y * 0.5 * upperMask;
                    float upperBaseY = CLOUD_UPPER_MID_Y - upperHalf;
                    upperTopY = CLOUD_UPPER_MID_Y + upperHalf;
                    float upperThickness = max(upperTopY - upperBaseY, 0.0);

                    if (upperMask > 0.001 && upperThickness > 0.0) {
                        if (intersection_pos.y > upperBaseY && intersection_pos.y < upperTopY) {
                            upperOpacity = min(increment_dist * CLOUD_UPPER_DENSITY, upperThickness);
                        } else if (i > 0) {
                            float distance_aux = min(abs(intersection_pos.y - upperBaseY), abs(intersection_pos.y - upperTopY));
                            if (distance_aux < upper_dist_aux_coeff_blur) {
                                float blur_factor = 1.0 - (distance_aux / upper_dist_aux_coeff_blur);
                                upperOpacity = min(blur_factor * increment_dist, upperThickness) * CLOUD_UPPER_DENSITY;
                            }
                        }
                    }
                }
                #endif

                float current_opacity = max(baseOpacity, upperOpacity);

                if (current_opacity > 0.0) {
                    cloud_value += current_opacity;
                    if (first_contact) {
                        first_contact = false;
                        firstPos = intersection_pos;
                        firstValue = current_value;
                        density = (surface_sup - intersection_pos.y) / (CLOUD_PLANE_SUP - CLOUD_PLANE);
                        #ifdef YDREAM_CLOUD_UPPER
                        if (upperOpacity > baseOpacity) {
                            firstValue = upperMask;
                            firstLayerUpper = 1.0;
                            density = (upperTopY - intersection_pos.y) / max(CLOUD_UPPER_THICKNESS_Y, 1.0);
                        }
                        #endif
                    }
                    if (cloud_value >= opacity_dist) {
                        break;
                    }
                }

                intersection_pos += increment;
            }
        }

        float rainDensity = mix(1.0, RAIN_CLOUD_DENSITY, rainStrength); 
        // O boost de densidade interna so vale quando o primeiro contato do raio
        // e profundo (camera de verdade dentro do material). Nuvens vistas como
        // forma (contato raso, de cima) mantêm cloud_value < 1, preservando o
        // thinEdge (bordas iluminadas) perto da camera.
        float boostWeight = smoothstep(0.35, 0.75, density);
        float interiorBoost = mix(1.0, CLOUD_INTERIOR_DENSITY, interiorAmount * 0.5 * boostWeight) * rainDensity;
        cloud_value = clamp(cloud_value / opacity_dist * interiorBoost, 0.0, 1.0);

        density = mix(density, 0.5, interiorAmount * 0.6);
        density = clamp(density, 0.0001, 1.0);

        float sunSide = clamp(bright, 0.0, 1.0);
        float cloud_value_approx = sqrt(sqrt(cloud_value));

        float shadowAmount = 0.0;
        #if defined CLOUD_SELF_SHADOW && !defined CLOUD_LIGHT_ENHANCED
        if (cloud_value > 0.02) {
            vec2 lightHorizontal = lightDir.xz;
            float horizontalLength = max(length(lightHorizontal), 0.001);
            vec2 lightStep = lightHorizontal / horizontalLength;
            float rise = lightDir.y / max(horizontalLength, 0.15);

            float farDistance = 90.0;
            vec2 farPosXZ = firstPos.xz + lightStep * farDistance;
            vec3 farPos = firstPos + lightDir * farDistance;
            float farValue = (cloudField(farPosXZ) - umbral) / (1.0 - umbral);
            float farTop = CLOUD_PLANE_CENTER + cloudShape(farValue) * dif_sup * CLOUD_SUP_SCALE;
            float farBlock = smoothstep(0.0, 28.0, farTop - farPos.y) * step(0.0, farValue);
            shadowAmount = farBlock;

        }
        #endif

        // Espessura da camada superior ao longo da luz, vista do primeiro
        // contato: e ela que sombreia a camada inferior quando o sol esta acima.
        float upperShadowPath = 0.0;
        #ifdef YDREAM_CLOUD_UPPER
        if (lightDir.y > 0.05) {
            float tUpperLight = (CLOUD_UPPER_MID_Y - firstPos.y) / lightDir.y;
            if (tUpperLight > 0.0) {
                vec2 upperLightXZ = firstPos.xz + lightDir.xz * tUpperLight;
                float upperLightMask = cloud_column_field(upperLightXZ).z;
                float upperLightHalf = CLOUD_UPPER_THICKNESS_Y * 0.5 * upperLightMask;
                float upperLightBase = CLOUD_UPPER_MID_Y - upperLightHalf;
                float upperLightTop = CLOUD_UPPER_MID_Y + upperLightHalf;
                upperShadowPath = max(upperLightTop - max(upperLightBase, firstPos.y), 0.0) * step(0.001, upperLightMask);
            }
        }
        #endif

        #ifdef CLOUD_LIGHT_ENHANCED
        float lightOptical = 0.0;
        vec3 lightPos = firstPos;

        for (int j = 0; j < 4; j++) {
            if (cloud_value < 0.02) break;

            float stepLength = 10.0 + float(j) * 9.0;
            lightPos += lightDir * stepLength;

            vec2 lightPosXZ = lightPos.xz;
            vec2 lightWarp = cloud_warp(lightPosXZ);
            float lightField = (cloud_field_with_warp(lightPosXZ, lightWarp) - umbral) / (1.0 - umbral);
            float lightShape = cloudShape(lightField);
            float lightTop = CLOUD_PLANE_CENTER + lightShape * dif_sup * CLOUD_SUP_SCALE;
            float lightBottom = CLOUD_PLANE_CENTER - lightShape * dif_inf * CLOUD_INF_SCALE;

            float inside = smoothstep(lightBottom - 3.0, lightBottom + 6.0, lightPos.y) *
                (1.0 - smoothstep(lightTop - 6.0, lightTop + 3.0, lightPos.y)) * step(0.0, lightField);

            lightOptical += inside * stepLength;
        }

        #ifdef YDREAM_CLOUD_UPPER
        lightOptical += upperShadowPath / max(lightDir.y, 0.25) * CLOUD_UPPER_DENSITY;
        #endif

        float lightTrans = exp(-lightOptical * 0.120 * CLOUD_SHADOW_STRENGTH);
        float multiScatter = mix(pow(lightTrans, 0.85), pow(lightTrans, 0.30), 0.42);

        float sunForward = pow(clamp(dot(eyeDirection, lightDir) * 0.5 + 0.5, 0.0, 1.0), 10.0);
        
        float phaseBoost = 1.0 + 0.50 * sunForward * STYLE_CLOUD_CONTRAST * (1.0 - getAltitudeRain());

        float heightLift = (1.0 - sqrt(density)) * 0.16;
        float baseLight = clamp((multiScatter * 0.90 + heightLift) * phaseBoost, 0.0, 1.0);
        float thickFactor = smoothstep(0.05, 0.80, clamp(firstValue, 0.0, 1.0));
        thickFactor = mix(thickFactor, 0.85, interiorAmount * 0.7);
        float lightAmount = max(pow(mix(1.0, baseLight, thickFactor * 0.95), 1.0 + 0.28 * STYLE_CLOUD_CONTRAST), 0.08);
        #else
        shadowAmount = max(shadowAmount, smoothstep(0.0, 24.0, upperShadowPath));
        float topLit = 1.0 - clamp(sqrt(density) * CLOUD_SHADOW_STRENGTH, 0.0, 1.0);
        float directLit = 1.0 - shadowAmount;
        float baseLight = clamp(topLit * (0.30 + 0.70 * directLit) + directLit * (0.16 * STYLE_CLOUD_CONTRAST), 0.0, 1.0);

        float thickFactor = smoothstep(0.05, 0.80, clamp(firstValue, 0.0, 1.0));
        thickFactor = mix(thickFactor, 0.85, interiorAmount * 0.7);
        float lightContrast = 1.0 + 0.30 * STYLE_CLOUD_CONTRAST;
        float lightAmount = max(pow(mix(1.0, baseLight, thickFactor * 0.90), lightContrast), 0.10);
        #endif
        
        float topViewBoost = smoothstep(0.0, -0.8, eyeDirection.y) * mix(0.4, 0.8, rainStrength);
        topViewBoost *= (1.0 - smoothstep(0.1, 0.5, interiorAmount));
        // Nuvens grossas de perto ja saem com o topo 100% iluminado (density ~ 0
        // no primeiro contato de cima); o boost gratuito sobre elas era o que
        // estourava o brilho. Aplica so em material fino/distante.
        topViewBoost *= 1.0 - clamp(cloud_value, 0.0, 1.0) * 0.8;
        lightAmount = clamp(lightAmount + topViewBoost, 0.0, 1.0);
        lightAmount *= mix(1.0, 0.75, interiorAmount);

        // Gradiente direcional do sol: pista de volume para nuvens vistas de
        // cima. A densidade no primeiro contato nao diferencia o lado voltado
        // ao sol do lado oposto (tudo fica 100% iluminado); este termo escurece
        // a metade anti-solar de acordo com o alinhamento horizontal entre
        // visao e sol. So atua em material denso (bordas finas ficam).
        float viewSunCos = 0.5;
        {
            vec2 viewH = eyeDirection.xz;
            vec2 sunH = lightDir.xz;
            float viewHLen = length(viewH);
            float sunHLen = length(sunH);
            if (viewHLen > 0.05 && sunHLen > 0.001) {
                viewSunCos = clamp(dot(viewH / viewHLen, sunH / sunHLen) * 0.5 + 0.5, 0.0, 1.0);
            }
        }
        float downView = smoothstep(-0.10, -0.70, eyeDirection.y);
        float volumeGradient = mix(1.0, mix(0.45, 1.0, viewSunCos),
            downView * (1.0 - smoothstep(0.1, 0.5, interiorAmount)) * clamp(cloud_value, 0.0, 1.0));
        lightAmount *= volumeGradient;

        vec3 undersideColor = darkCloudColor * mix(1.0, 0.5, rainStrength) + cloudColor * (0.08 + 0.10 * (1.0 - eyeDirection.y));
        vec3 shadedCloud = mix(undersideColor, cloudColor, lightAmount);

        float thinEdge = 1.0 - cloud_value_approx;
        float rimGlow = thinEdge * thinEdge * sunSide * (1.0 - getAltitudeRain());

        float edgeBoostMask = 1.0 - smoothstep(0.4, 0.9, interiorAmount);

        // O boost de 1.4x valia para qualquer nuvem vista de cima; nuvens
        // grossas de perto ficavam estouradas. Fino/distante mantém 1.4,
        // material denso de perto cai para ~1.05.
        float topBoost = mix(1.0, mix(1.4, 1.05, clamp(cloud_value, 0.0, 1.0)), smoothstep(-0.1, -0.8, eyeDirection.y));
        
        // O rim glow multiplicava a cor já quente do pôr do sol por até ~4.7x.
        // Somado ao teto, isso achatava tudo num laranja sem gradiente. Boost
        // saturante: no máximo 1x a cor da nuvem, então o silver lining
        // continua visível e o sombreamento sobrevive dentro do teto.
        float rimBoost = rimGlow * (1.8 + 1.6 * sunSide) * STYLE_CLOUD_GLOW_MULT * edgeBoostMask;
        rimBoost = rimBoost / (1.0 + rimBoost);

        cloudColor = (shadedCloud + cloudColor * rimBoost) * CLOUD_BRIGHTNESS * topBoost;
        
        float silverLining = thinEdge * thinEdge * thinEdge * sunSide * (1.0 - getAltitudeRain());
        
        cloudColor += cloudColor * (silverLining * 1.1 * STYLE_CLOUD_GLOW_MULT * edgeBoostMask
                                  + sunSide * 0.10 * lightAmount * edgeBoostMask);

        // Corte por canal em 1.8 achatava tudo que passava do teto: a nuvem
        // perdia o sombreamento e o matiz virava um laranja chapado no
        // entardecer. Compressão logarítmica acima do joelho, com derivada
        // contínua em 1 no joelho: diferente de um teto exponencial, ela nunca
        // zera o gradiente, então não existe a borda dura onde a cor "para".
        // YDR_CLOUD_SOFT controla o quanto comprime; menor = mais dura.
        const float YDR_CLOUD_KNEE = 0.9;
        const float YDR_CLOUD_SOFT = 0.6;
        float cloudPeak = max(max(cloudColor.r, cloudColor.g), cloudColor.b);
        if (cloudPeak > YDR_CLOUD_KNEE) {
            float cloudCompressed = YDR_CLOUD_KNEE + YDR_CLOUD_SOFT
                * log(1.0 + (cloudPeak - YDR_CLOUD_KNEE) / YDR_CLOUD_SOFT);
            cloudColor *= cloudCompressed / cloudPeak;
        }

        #ifdef YDREAM_CLOUD_UPPER
        cloudColor *= mix(1.0, CLOUD_UPPER_BRIGHTNESS, firstLayerUpper);
        #endif

        float horizonBleed = (1.0 - smoothstep(0.03, 0.32, eyeDirection.y)) * 0.55 * belowLayer * (1.0 - interiorMask);
        cloudColor = mix(cloudColor, blockColor * 1.15 + cloudColor * 0.15, horizonBleed);

        float nightCloudSheer = 1.0 - 0.34 * (1.0 - smoothstep(-0.18, 0.02, sunElevation)) * (1.0 - cloud_value) * (1.0 - getAltitudeRain());
        
        cloudCoverage = clamp(cloud_value * nightCloudSheer * horizonFade, 0.0, 1.0);
        
        cloudCoverage *= distanceFade;
        cloudColor *= atmosphereFade;
        
        float cameraInCloud = smoothstep(0.1, 0.4, interiorAmount);
        cloudCoverage = mix(cloudCoverage, 1.0, cameraInCloud);

        blockColor = mix(blockColor, cloudColor, cloudCoverage);
    } else {
        if (interiorAmount > 0.01) {
            float coverage = smoothstep(0.05, 0.35, interiorAmount);
            cloudCoverage = coverage;
            blockColor = mix(blockColor, cloudColor * CLOUD_BRIGHTNESS, coverage);
        }
    }

    return blockColor;
}