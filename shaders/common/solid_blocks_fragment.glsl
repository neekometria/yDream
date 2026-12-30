#include "/lib/config.glsl"

#if defined THE_END
    #include "/lib/color_utils_end.glsl"
#elif defined NETHER
    #include "/lib/color_utils_nether.glsl"
#else
    #include "/lib/color_utils.glsl"
#endif

uniform float viewWidth;
uniform float viewHeight;
uniform int frameCounter;
uniform float frameTimeCounter;
uniform sampler2D tex;
uniform int isEyeInWater;
uniform float nightVision;
uniform float rainStrength;
uniform float dayNightMix;
uniform float pixelSizeX;
uniform float pixelSizeY;
uniform sampler2D gaux4;
uniform vec3 cameraPosition;


uniform vec3 ydCameraPosition;

#if defined DISTANT_HORIZONS
uniform float dhNearPlane;
uniform float far;
uniform int dhRenderDistance;
#endif

#ifdef GBUFFER_WEATHER
uniform sampler2D ydRainTex;
#include "/lib/mythic_common.glsl"
#endif

#if defined GBUFFER_ENTITIES
uniform int entityId;
uniform vec4 entityColor;
#endif

#if defined SHADOW_CASTING
uniform sampler2DShadow shadowtex1;
    #if defined COLORED_SHADOW
uniform sampler2DShadow shadowtex0;
uniform sampler2D shadowcolor0;
    #endif
#endif

uniform float blindness;

#if MC_VERSION >= 11900
uniform float darknessFactor;
uniform float darknessLightFactor;
#endif

#if (defined MATERIAL_GLOSS || defined PBR_ACTIVE) && !defined NETHER
uniform int worldTime;
uniform vec3 moonPosition;
uniform vec3 sunPosition;
#endif

#ifdef PBR_ACTIVE
    #if PBR_MODE == 1
uniform sampler2D normals;
uniform sampler2D specular;
    #endif
varying vec3 pbrTangent;
varying vec3 pbrBitangent;
varying vec3 pbrNormal;
varying vec3 pbrViewPos;
#endif

#ifdef POM_ACTIVE
varying vec2 pomTexMid;
varying vec2 pomTexHalf;
#endif

#ifdef WETNESS_EFFECTS_ON
uniform float wetness;
varying float skyExposure;
#endif

#if SHADOW_SNAP_GRID > 0 && defined SHADOW_CASTING
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 shadowLightPosition;
#endif

#if defined THE_END || (SHADOW_SNAP_GRID > 0 && defined SHADOW_CASTING && !defined NETHER)
uniform mat4 gbufferModelView;
#endif

#if SHADOW_SNAP_GRID > 0 && defined SHADOW_CASTING && !defined NETHER
uniform mat4 gbufferModelViewInverse;
#endif

varying vec2 texcoord;
varying vec4 tintColor;
varying float frogAdjust;
varying float fogSunScatter;
#include "/lib/fog_blend.glsl"
varying vec3 directLightColor;
varying vec3 candleColor;
varying float directLightStrength;
varying vec3 omniLight;
varying float terrainWorldY;
varying vec3 terrainWorldPos;
varying float terrainMaterial;
#if defined NETHER && defined GBUFFER_TERRAIN
varying vec3 netherViewNormal;
varying vec3 netherViewDir;
#endif

#if defined SHADOW_CASTING && SHADOW_SNAP_GRID > 0 && !defined NETHER
varying vec3 vWorldPos;
varying vec3 vNormal;
varying vec3 vBias;
#endif

#if defined GBUFFER_TERRAIN || defined GBUFFER_HAND || defined GBUFFER_ENTITIES
varying float isEmissiveEntity;
    #if defined GBUFFER_TERRAIN && YDREAM_VOXEL_LIGHT > 0
varying vec3 emitterTint;
    #endif
#endif

#if YDREAM_VOXEL_LIGHT > 0 && (defined GBUFFER_TERRAIN || defined GBUFFER_ENTITIES || defined GBUFFER_HAND)
varying vec3 vlWorldRelPos;
varying vec3 vlWorldNormal;
#endif
#ifdef FOLIAGE_V
varying float isFoliage;
varying float foliageBackscatter;
#endif

#if defined GBUFFER_TERRAIN && EMISSIVE_ORES == 1
varying float isOre;
#endif

#if defined SHADOW_CASTING && !defined NETHER
varying vec3 shadowPos;
varying float shadowDiffuse;
#endif

#if defined MATERIAL_GLOSS && !defined NETHER
varying vec3 flatNormal;
varying vec3 viewPositionNormalized;
varying vec2 lmcoordAlt;
varying float glossFactor;
varying float glossPower;
varying float lumaFactor;
varying float lumaPower;
#endif

#if (defined SHADOW_CASTING && !defined NETHER) || defined DISTANT_HORIZONS
    #include "/lib/dither.glsl"
#endif

#if defined SHADOW_CASTING && !defined NETHER
    #include "/lib/shadow_frag.glsl"
#endif

#include "/lib/luma.glsl"

#if YDREAM_VOXEL_LIGHT > 0 && (defined GBUFFER_TERRAIN || defined GBUFFER_ENTITIES || defined GBUFFER_HAND)
#define VLF_MATERIAL_LIGHT
#include "/lib/voxel_field.glsl"
#undef VLF_MATERIAL_LIGHT
#endif

#if defined PBR_ACTIVE && PBR_MODE == 1
    #include "/lib/labpbr.glsl"
#endif

#ifdef POM_ACTIVE
    #include "/lib/parallax.glsl"
#endif

#if defined MATERIAL_GLOSS && !defined NETHER
    #include "/lib/material_gloss_fragment.glsl"
#endif

#if defined SHADOW_CASTING && SHADOW_SNAP_GRID > 0 && !defined NETHER
    #include "/lib/shadow_vertex.glsl"
#endif

#if defined GBUFFER_ENTITIES
varying vec3 playerViewPos;
varying vec3 playerSunDir;
varying vec2 playerLmcoord;
#endif

#if defined GBUFFER_TERRAIN
varying float isLava;
#endif

void main() {
    vec3 realLight = vec3(0.0);

    #if (defined SHADOW_CASTING && !defined NETHER) || defined DISTANT_HORIZONS
        #if AA_TYPE > 0
    float dither = shiftedDither13(gl_FragCoord.xy);
        #else
    float dither = dither17(gl_FragCoord.xy);
        #endif
    #endif

    #if defined DISTANT_HORIZONS && !defined GBUFFER_BEACONBEAM






    float dhSpan = far - dhNearPlane;
    if (dhRenderDistance > 0 && dhNearPlane > 0.0 && dhSpan > 1.0) {
        float sup = dhSpan * TRANSITION_DH_SUP;
        float inf = dhSpan * TRANSITION_DH_INF;
        float fadeSpan = max(far - sup - inf - dhNearPlane, 1.0);
        float umbral = (gl_FogFragCoord - (dhNearPlane + inf)) / fadeSpan;
        if (umbral > dither) {
            discard;
            return;
        }
    }
    #endif

    #ifdef POM_ACTIVE
    float pomDistance = length(pbrViewPos);
    float pomFadeEnd = 20.0 + 12.0 * float(POM_QUALITY);
    float pomFade = 1.0 - smoothstep(pomFadeEnd * 0.5, pomFadeEnd, pomDistance);
    vec2 pomUV = pomOffset(texcoord, pomTexMid, pomTexHalf, pbrTangent, pbrBitangent, pbrNormal, pbrViewPos, pomFade);
    #else
    vec2 pomUV = texcoord;
    #endif

    #if defined GBUFFER_ENTITIES && BLACK_ENTITY_FIX == 1
    vec4 blockColor = texture2D(tex, pomUV);
    if (blockColor.a < 0.1 && entityId != 10101) {
        discard;
    }
    blockColor *= tintColor;
    #else
    vec4 blockColor = texture2D(tex, pomUV) * tintColor;
    #endif

    #if defined GBUFFER_ENTITIES



    vec4 originalEntityColor = blockColor;
    blockColor.rgb = mix(
        blockColor.rgb,
        entityColor.rgb * entityColor.rgb * 2.0,
        clamp(entityColor.a, 0.0, 1.0)
    );
    blockColor.a = originalEntityColor.a;
    #endif

    #ifdef FOLIAGE_V
    if (isFoliage > 0.2) {
        float foliageLuma = luma(blockColor.rgb);
        blockColor.rgb = mix(vec3(foliageLuma), blockColor.rgb, FOLIAGE_SATURATION) * FOLIAGE_BRIGHTNESS;
    }
    #endif

    #if defined NETHER && defined GBUFFER_TERRAIN




    float lavaPulse = mix(0.85, 1.15, ydSlowNoise(frameTimeCounter * 0.055, 2.3));
    lavaPulse = mix(1.0, lavaPulse, float(NETHER_LAVA_PULSE) * (1.0 - float(ACCESS_REDUCE_MOTION)));
    if (isLava > 0.5) {
        float lavaLuma = luma(blockColor.rgb);
        blockColor.rgb = mix(blockColor.rgb, vec3(lavaLuma) * vec3(1.30, 0.95, 0.28), NETHER_LAVA_YELLOW);
        blockColor.rgb *= NETHER_LAVA_BRIGHTNESS * lavaPulse;
    } else if (terrainMaterial == ENTITY_NETHER_MAGMA) {
        blockColor.rgb *= lavaPulse;
    } else if (terrainMaterial == ENTITY_NETHER_LAMP || terrainMaterial == ENTITY_ANCIENT_DEBRIS) {
        float lampSeed = ydHash13(floor(terrainWorldPos * 0.5));
        float lampPulse = mix(0.76, 1.24, ydSlowNoise(frameTimeCounter * 0.05 + lampSeed * 11.0, 6.4));
        lampPulse = mix(1.0, lampPulse, 1.0 - float(ACCESS_REDUCE_MOTION));
        if (terrainMaterial == ENTITY_ANCIENT_DEBRIS) {
            float debrisLuma = luma(blockColor.rgb);
            blockColor.rgb = mix(blockColor.rgb, vec3(debrisLuma) * vec3(1.35, 0.72, 0.42), 0.45);
            blockColor.rgb += vec3(0.30, 0.12, 0.05) * (lampPulse - 0.78);
        }
        blockColor.rgb *= lampPulse;
    }
    #endif

    float block_luma = luma(blockColor.rgb);

    #if defined GBUFFER_TERRAIN && EMISSIVE_ORES == 1
    vec3 oreAlbedo = blockColor.rgb;
    float oreMask = 0.0;
    if (isOre > 0.5) {
        float oreChroma = max(max(oreAlbedo.r, oreAlbedo.g), oreAlbedo.b) - min(min(oreAlbedo.r, oreAlbedo.g), oreAlbedo.b);
        float orePeak = max(max(oreAlbedo.r, oreAlbedo.g), oreAlbedo.b);
        float coloredMask = smoothstep(0.62, 0.80, orePeak) * smoothstep(0.18, 0.32, oreChroma);
        float brightMask = smoothstep(0.74, 0.90, block_luma);
        oreMask = mix(coloredMask, brightMask, step(1.5, isOre));
    }
    #endif

    float isEmissiveEntityLocal = 0.0;
    #if defined GBUFFER_ENTITIES
    if (isEmissiveEntity > 0.5 || entityId == 10202) {
        isEmissiveEntityLocal = 1.0;
    }
    #endif

    #if defined GBUFFER_TERRAIN || defined GBUFFER_HAND
    vec3 emitAlbedo = blockColor.rgb;
    float emitPeak = max(max(emitAlbedo.r, emitAlbedo.g), emitAlbedo.b);
    float emitMask = isEmissiveEntity * smoothstep(0.22, 0.62, emitPeak) * (0.55 + 0.45 * smoothstep(0.3, 0.9, block_luma));
        #if defined THE_END && defined GBUFFER_TERRAIN

    if (terrainMaterial == ENTITY_S_EMMISIVE) {
        emitMask *= 0.70;
    }
        #endif
    #endif

    vec3 finalCandleColor = candleColor;
    #ifdef YDREAM_LIGHT_BUFFERS
    vec3 ydreamAlbedo = vec3(0.0);
    float ydreamCandleLuma = 0.0;
    #endif
    #if defined GBUFFER_TERRAIN || defined GBUFFER_HAND || defined GBUFFER_ENTITIES
    if (isEmissiveEntityLocal > 0.5) {
        finalCandleColor *= block_luma * EMISSIVE_STRENGTH;
    }
    #endif

    #if YDREAM_VOXEL_LIGHT > 0 && (defined GBUFFER_TERRAIN || defined GBUFFER_ENTITIES || defined GBUFFER_HAND)


    float voxelLightEligible = 1.0 - clamp(isEmissiveEntity, 0.0, 1.0);
        #if defined GBUFFER_ENTITIES
    voxelLightEligible *= 1.0 - isEmissiveEntityLocal;
        #endif
    if (voxelLightEligible > 0.5) {
        finalCandleColor = vlfApplyBlockLight(
            finalCandleColor,
            vlWorldRelPos,
            normalize(vlWorldNormal)
        );
    }
    #endif

    #ifdef GBUFFER_WEATHER

    if (blockColor.b > blockColor.r * 1.35) {
        // ydRainTex stores near-black RGB, so only its alpha carries the streak shape.
        vec4 rainTex = texture2D(ydRainTex, pomUV);
        blockColor = vec4(vec3(0.60, 0.72, 0.95), rainTex.a);
    }




    float rainIntensity = clamp(rainStrength, 0.0, 1.0);
    float rainHeight = RAIN_FADE_END_Y - RAIN_FADE_START_Y;
    float cellA = ydNoise3(vec3(terrainWorldPos.xz * 0.0022 + frameTimeCounter * 0.02, 3.1));
    float cellB = ydNoise3(vec3(terrainWorldPos.xz * 0.0075 - frameTimeCounter * 0.05, 7.7));
    float rainBump = (cellA * 0.7 + cellB * 0.3) - 0.5;
    float rainTop = RAIN_FADE_START_Y + rainHeight * (mix(0.55, 1.0, rainIntensity) + rainBump * 0.30);
    float rainBottom = RAIN_FADE_START_Y - rainHeight * (0.12 + 0.16 * rainIntensity + rainBump * 0.22);
    float rainAltitudeFade = 1.0 - smoothstep(rainBottom, rainTop, terrainWorldY);
    if (rainAltitudeFade <= 0.0) {
        discard;
    }
    blockColor.a *= 0.42 * RAIN_OPACITY * rainAltitudeFade * mix(0.35, 1.0, rainIntensity);
    blockColor.rgb *= vec3(0.86, 0.93, 1.0);
    #endif

    #if defined GBUFFER_ENTITIES
    if (entityId == 10101) {
        blockColor.a = 1.0;
    }
    #endif

    float playerDLS = directLightStrength;
    vec3 playerGeoNormalView = vec3(0.0);
    bool isPlayerEntity = false;
    #if defined GBUFFER_ENTITIES
    isPlayerEntity = (entityId == 10301 || entityId == 10302);
    if (!isPlayerEntity && entityId <= 0 && length(playerViewPos) < 6.0) {
        isPlayerEntity = true;
    }
    if (isPlayerEntity) {
        vec3 playerN = cross(dFdx(playerViewPos), dFdy(playerViewPos));
        float playerNLen = dot(playerN, playerN);
        if (playerNLen > 0.0000001) {
            playerN *= inversesqrt(playerNLen);
            if (dot(playerN, playerViewPos) > 0.0) playerN = -playerN;
            playerGeoNormalView = playerN;
            float playerAstro = dot(playerN, normalize(playerSunDir));
            float playerRaw = clamp(mix(-playerAstro, playerAstro, dayNightMix), 0.0, 1.0);
            float playerVisSky = clamp(max(playerLmcoord.y - 0.065, 0.0) * 1.0695, 0.0, 1.0);
            playerDLS = playerRaw * playerVisSky;
        }
    }
    #endif

    #if defined SHADOW_CASTING && !defined NETHER
        #if SHADOW_SNAP_GRID > 0
    vec3 offsetNormal = vNormal;
    vec3 offsetBias = vBias;
            #if defined GBUFFER_ENTITIES
    if (isPlayerEntity && dot(playerGeoNormalView, playerGeoNormalView) > 0.5) {
        offsetNormal = normalize((gbufferModelViewInverse * vec4(playerGeoNormalView, 0.0)).xyz);
        offsetBias = offsetNormal * PLAYER_EF_BIAS;
    }
            #endif
    vec3 offsetVector = offsetNormal * 0.002;
    vec3 preSnapPos = vWorldPos + offsetVector;
    float texelSize = float(SHADOW_SNAP_GRID);
    vec3 absPos = preSnapPos + cameraPosition;

    vec3 snappedAbsolute = floor(absPos * texelSize) / texelSize;
    snappedAbsolute += 0.5 / texelSize;
    vec3 final_world_pos = (snappedAbsolute - cameraPosition) + offsetBias;
    vec3 shadow_real_pos = get_shadow_pos(final_world_pos);
        #else
    vec3 shadow_real_pos = shadowPos;
        #endif

        #if defined COLORED_SHADOW
    vec3 shadowValue = get_colored_shadow(shadow_real_pos, dither);
    shadowValue = mix(shadowValue, vec3(1.0), shadowDiffuse);
        #else
    float nightShadowAmount = 1.0 - smoothstep(0.0, 0.35, dayNightMix);
    bool needShadow = playerDLS > 0.002;
            #if NIGHT_SHADOWS == 2
    needShadow = needShadow && nightShadowAmount < 0.99;
            #endif
            #ifdef FOLIAGE_V
    needShadow = needShadow || isFoliage > 0.2;
            #endif
    float shadowValue = 1.0;
    if (needShadow) {
        shadowValue = get_shadow(shadow_real_pos, dither);
    }
    shadowValue = mix(shadowValue, 1.0, shadowDiffuse);
    shadowValue = mix(shadowValue, 1.0, nightShadowAmount * NIGHT_SHADOW_SOFTEN);
        #endif
    #else
    float shadowValue = abs((dayNightMix * 2.0) - 1.0);
    #endif

    #if defined SHADOW_CASTING && !defined NETHER
    shadowValue = shadowBlocklightCoupling(shadowValue, finalCandleColor);
    #endif

    #if defined GBUFFER_ENTITIES
    if (isPlayerEntity) {
        #if defined COLORED_SHADOW && defined SHADOW_CASTING && !defined NETHER
        shadowValue = max(shadowValue, vec3(PLAYER_SHADOW_FLOOR));
        #else
        shadowValue = max(shadowValue, PLAYER_SHADOW_FLOOR);
        #endif
    }
    #endif



    #if defined FOLIAGE_V && FOLIAGE_MATCH_LIGHT == 0
    if(isFoliage > 0.2) {
        float foliageShadowMix = 0.5 * smoothstep(0.0, 0.4, dayNightMix);
        #if defined SHADOW_CASTING && !defined NETHER && defined COLORED_SHADOW
        shadowValue = mix(shadowValue, vec3(1.0), foliageShadowMix);
        #else
        shadowValue = mix(shadowValue, 1.0, foliageShadowMix);
        #endif
    }
    #endif

    #if defined GBUFFER_BEACONBEAM
    blockColor.rgb *= 1.5;
    #elif defined GBUFFER_ENTITY_GLOW
    blockColor.rgb =
        clamp(vec3(luma(blockColor.rgb)) * vec3(0.75, 0.75, 1.5), vec3(0.3), vec3(1.0));
    realLight = omniLight +
        (shadowValue * directLightColor * playerDLS) * (1.0 - (getAltitudeRain() * 0.55)) +
        finalCandleColor;
    #else
        #if defined PBR_ACTIVE
            #if PBR_MODE == 1
    vec4 pbrNormalSample = texture2D(normals, pomUV);
    vec4 pbrSpecSample = texture2D(specular, pomUV);
            #else
    float ipDistance = 1.0 / max(gl_FragCoord.w, 0.0001);
                #if PERFORMANCE_MODE == 3
    float ipBumpFade = 1.0 - smoothstep(8.0, 24.0, ipDistance);
    float ipShineFade = 1.0 - smoothstep(14.0, 36.0, ipDistance);
    float ipFarLimit = 36.0;
                #elif PERFORMANCE_MODE == 2
    float ipBumpFade = 1.0 - smoothstep(11.0, 34.0, ipDistance);
    float ipShineFade = 1.0 - smoothstep(19.0, 52.0, ipDistance);
    float ipFarLimit = 52.0;
                #else
    float ipBumpFade = 1.0 - smoothstep(14.0, 44.0, ipDistance);
    float ipShineFade = 1.0 - smoothstep(24.0, 72.0, ipDistance);
    float ipFarLimit = 72.0;
                #endif
                #if defined GBUFFER_HAND
    ipBumpFade *= 0.35;
    ipShineFade *= 0.5;
                #endif

    vec2 ipStepU = vec2(min(max(abs(dFdx(pomUV.x)), abs(dFdy(pomUV.x))), 0.0012), 0.0);
    vec2 ipStepV = vec2(0.0, min(max(abs(dFdx(pomUV.y)), abs(dFdy(pomUV.y))), 0.0012));
    vec2 ipSlope = vec2(0.0);
    float ipSmooth = 0.10;

    if (ipDistance < ipFarLimit) {
        vec3 ipAlbedo = texture2D(tex, pomUV).rgb;
        float ipRight = luma(texture2D(tex, pomUV + ipStepU).rgb);
        float ipLeft = luma(texture2D(tex, pomUV - ipStepU).rgb);
        float ipUp = luma(texture2D(tex, pomUV - ipStepV).rgb);
        float ipDown = luma(texture2D(tex, pomUV + ipStepV).rgb);

        ipSlope = vec2(ipLeft - ipRight, ipDown - ipUp) * (1.1 * INT_PBR_BUMP * ipBumpFade);
        ipSlope = clamp(ipSlope, vec2(-0.55), vec2(0.55));

        float ipLuma = luma(ipAlbedo);
        float ipPeak = max(ipAlbedo.r, max(ipAlbedo.g, ipAlbedo.b));
        float ipSaturation = (ipPeak - min(ipAlbedo.r, min(ipAlbedo.g, ipAlbedo.b))) / max(ipPeak, 0.001);
        float ipBusy = clamp((abs(ipRight - ipLeft) + abs(ipUp - ipDown)) * 2.5, 0.0, 0.6);
        ipSmooth = (0.10 + 0.55 * smoothstep(0.40, 0.92, ipLuma) * (1.0 - ipSaturation)) * (1.0 - ipBusy);
        ipSmooth = mix(0.10, ipSmooth, ipShineFade);
    }

    vec4 pbrNormalSample = vec4(ipSlope * 0.5 + 0.5, 1.0, 1.0);
    vec4 pbrSpecSample = vec4(clamp(ipSmooth * INT_PBR_SHINE, 0.0, 0.9), 0.04, 0.0, 1.0);
            #endif
    float pbrValid = step(0.004, pbrNormalSample.b + pbrNormalSample.a);

    vec3 pbrTangentSpace = vec3((pbrNormalSample.xy * 2.0 - 1.0) * PBR_NORMAL_STRENGTH, 0.0);
    pbrTangentSpace.z = sqrt(max(1.0 - dot(pbrTangentSpace.xy, pbrTangentSpace.xy), 0.0));
    vec3 pbrGeo = normalize(pbrNormal);
    vec3 mappedNormal = normalize(pbrTangent * pbrTangentSpace.x + pbrBitangent * pbrTangentSpace.y + pbrGeo * pbrTangentSpace.z);
    mappedNormal = mix(pbrGeo, mappedNormal, pbrValid);

    float pbrAO = mix(1.0, pbrNormalSample.b, pbrValid * 0.9);
    float pbrSmoothness = pbrSpecSample.r;
    float pbrSpecMask = smoothstep(0.02, 0.15, pbrSmoothness);
    float pbrRoughness = max((1.0 - pbrSmoothness) * (1.0 - pbrSmoothness), 0.03);
    float pbrMetal = step(229.5, pbrSpecSample.g * 255.0);
    vec3 pbrAlbedo = blockColor.rgb;
            #if PBR_MODE == 1
    vec3 pbrF0 = mix(vec3(pbrSpecSample.g), labMetalF0(pbrSpecSample.g * 255.0, pbrAlbedo), pbrMetal);
            #else
    vec3 pbrF0 = mix(vec3(pbrSpecSample.g), pbrAlbedo, pbrMetal);
            #endif
    vec3 pbrViewDir = normalize(-pbrViewPos);
    float pbrNV = max(dot(mappedNormal, pbrViewDir), 0.001);

    float pbrEmission = pbrSpecSample.a * 255.0 < 254.5 ? pbrSpecSample.a * 255.0 / 254.0 : 0.0;
    vec3 pbrAdditive = pbrAlbedo * (pbrEmission * 2.0 * PBR_EMISSION_STRENGTH);

    float pbrDirect = playerDLS;

            #if !defined THE_END && !defined NETHER
    vec3 pbrLight = normalize(sunPosition) * mix(-1.0, 1.0, dayNightMix);
    float pbrNLGeo = clamp(dot(pbrGeo, pbrLight), 0.0, 1.0);
    float pbrNL = clamp(dot(mappedNormal, pbrLight), 0.0, 1.0);
    pbrDirect = clamp(playerDLS * (pbrNL + 0.05) / (pbrNLGeo + 0.05), 0.0, 1.3);

    vec3 pbrHalf = normalize(pbrLight + pbrViewDir);
    float pbrNH = max(dot(mappedNormal, pbrHalf), 0.0);
    float pbrVH = max(dot(pbrViewDir, pbrHalf), 0.0);
    float pbrA2 = pbrRoughness * pbrRoughness;
    float pbrDenominator = pbrNH * pbrNH * (pbrA2 - 1.0) + 1.0;
    float pbrD = pbrA2 / (3.14159265 * pbrDenominator * pbrDenominator);
    float pbrK = (pbrRoughness + 1.0) * (pbrRoughness + 1.0) * 0.125;
    float pbrG = (pbrNL / (pbrNL * (1.0 - pbrK) + pbrK)) * (pbrNV / (pbrNV * (1.0 - pbrK) + pbrK));
    vec3 pbrFresnel = pbrF0 + (1.0 - pbrF0) * pow(1.0 - pbrVH, 5.0);
    vec3 pbrSpecular = min(pbrD * pbrG * pbrFresnel / max(4.0 * pbrNV, 0.001), vec3(12.0));

    pbrAdditive += pbrSpecular * (shadowValue * directLightColor) * ((1.0 - getAltitudeRain() * 0.55) * step(0.001, playerDLS) * pbrSpecMask * PBR_SPECULAR_STRENGTH);
            #endif

    vec3 pbrEnvFresnel = pbrF0 + (1.0 - pbrF0) * pow(1.0 - pbrNV, 5.0);
    pbrAdditive += omniLight * pbrEnvFresnel * (1.2 * (1.0 - pbrRoughness) * pbrSpecMask * PBR_SPECULAR_STRENGTH);

    blockColor.rgb *= 1.0 - 0.85 * pbrMetal * pbrSpecMask;

    realLight = omniLight * pbrAO +
        (shadowValue * directLightColor * pbrDirect) * (1.0 - (getAltitudeRain() * 0.55)) +
        finalCandleColor;
        #elif defined MATERIAL_GLOSS && !defined NETHER
    float final_gloss_power = glossPower;
    block_luma *= lumaFactor;

    if (lumaPower < 0.0) {
        final_gloss_power -= (block_luma * 73.334);
    } else {
        block_luma = pow(block_luma, lumaPower);
    }

    float material_gloss_factor = materialGloss(reflect(viewPositionNormalized, flatNormal), lmcoordAlt, final_gloss_power, flatNormal) * glossFactor;

    float material = material_gloss_factor * block_luma;
            #if defined GBUFFER_HAND
    material *= 0.35;
            #endif
    realLight = omniLight +
        (shadowValue * ((directLightColor * playerDLS) + (directLightColor * material))) * (1.0 - (getAltitudeRain() * 0.55)) +
        finalCandleColor;
        #else
    realLight = omniLight +
        (shadowValue * directLightColor * playerDLS) * (1.0 - (getAltitudeRain() * 0.55)) +
        finalCandleColor;
        #endif

        #if defined FOLIAGE_V && !defined NETHER && !defined THE_END
    vec3 foliageAlbedo = blockColor.rgb;
        #endif

        #ifdef YDREAM_LIGHT_BUFFERS
    ydreamAlbedo = blockColor.rgb;
    ydreamCandleLuma = luma(finalCandleColor);
        #endif

    blockColor.rgb *= mix(realLight, vec3(1.0), nightVision * 0.125);
    blockColor.rgb *= mix(vec3(1.0, 1.0, 1.0), vec3(NV_COLOR_R, NV_COLOR_G, NV_COLOR_B), nightVision);

    #if defined THE_END && defined GBUFFER_ENTITIES
    float endEntityPulse = mix(0.82 + 0.18 * ydSlowNoise(frameTimeCounter * 0.06, 5.7), 1.0, float(ACCESS_REDUCE_MOTION));
    float endEntityPeak = max(max(originalEntityColor.r, originalEntityColor.g), originalEntityColor.b);
    if (entityId == ENTITY_END_PEARL) {
        blockColor.rgb += vec3(0.28, 0.55, 0.95) * (smoothstep(0.15, 0.60, endEntityPeak) * endEntityPulse * 0.45);
    } else if (entityId == ENTITY_END_EYE) {
        blockColor.rgb += vec3(0.28, 0.92, 0.70) * (smoothstep(0.25, 0.75, endEntityPeak) * endEntityPulse * 0.55);
    } else if (entityId == ENTITY_ENDERMAN) {
        blockColor.rgb += vec3(0.62, 0.34, 1.0) * (smoothstep(0.50, 0.90, endEntityPeak) * endEntityPulse * 0.70);
    } else if (entityId == ENTITY_END_CRYSTAL) {
        blockColor.rgb += vec3(0.70, 0.58, 1.0) * (smoothstep(0.20, 0.80, endEntityPeak) * endEntityPulse * 0.45);
    }
    #endif

    #if defined THE_END && defined GBUFFER_TERRAIN && defined MATERIAL_GLOSS && !defined NETHER
    if (END_MATERIAL_SHEEN == 1) {
        float endFresnel = pow(1.0 - clamp(dot(normalize(-viewPositionNormalized), normalize(flatNormal)), 0.0, 1.0), 4.0);
        if (terrainMaterial == ENTITY_OBSIDIAN) {
            blockColor.rgb = mix(blockColor.rgb, blockColor.rgb * vec3(0.78, 0.84, 1.12), endFresnel * 0.45);
            blockColor.rgb += vec3(0.62, 0.54, 1.0) * (endFresnel * 0.36);
        } else if (terrainMaterial == ENTITY_END_FRAME) {
            blockColor.rgb = mix(blockColor.rgb, blockColor.rgb * vec3(0.82, 0.86, 1.12), endFresnel * 0.40);
            blockColor.rgb += vec3(0.68, 0.58, 1.0) * (endFresnel * 0.30);
        } else if (terrainMaterial == ENTITY_END_PURPUR) {
            blockColor.rgb += vec3(0.56, 0.34, 0.95) * (endFresnel * 0.08);
        } else if (terrainMaterial == ENTITY_END_CHORUS) {
            blockColor.rgb += vec3(0.42, 0.84, 1.00) * (endFresnel * 0.18);
        } else if (terrainMaterial == ENTITY_END_STONE) {
            float endStoneLuma = luma(blockColor.rgb);
            blockColor.rgb = mix(blockColor.rgb, vec3(endStoneLuma) * vec3(1.02, 0.99, 1.06), 0.35);
        }
    }
    #endif

    #if defined NETHER && defined GBUFFER_TERRAIN
    if (NETHER_MATERIAL_SHEEN == 1) {
        vec3 nethN = normalize(netherViewNormal);
        vec3 nethV = normalize(-netherViewDir);
        float nethFres = pow(1.0 - clamp(dot(nethN, nethV), 0.0, 1.0), 4.0);
        if (terrainMaterial == ENTITY_NETHER_BASALT) {
            blockColor.rgb *= vec3(0.90, 0.94, 1.02);
            blockColor.rgb += vec3(0.38, 0.52, 0.74) * (nethFres * 0.15);
        } else if (terrainMaterial == ENTITY_NETHER_QUARTZ) {
            blockColor.rgb += vec3(0.78, 0.86, 1.00) * (nethFres * 0.11);
        } else if (terrainMaterial == ENTITY_OBSIDIAN) {
            blockColor.rgb += vec3(0.46, 0.36, 0.86) * (nethFres * 0.13);
        } else if (terrainMaterial == ENTITY_SOUL_SOIL) {
            blockColor.rgb *= vec3(0.92, 0.98, 1.06);
            blockColor.rgb += vec3(0.14, 0.32, 0.52) * (nethFres * 0.05);
        } else if (terrainMaterial == ENTITY_NETHERRACK) {
            blockColor.rgb *= vec3(1.02, 0.985, 0.96);
        }
    }
    #endif

        #ifdef FOLIAGE_V
    if (isFoliage > 0.2) {
        #if FOLIAGE_MATCH_LIGHT == 0
        blockColor.rgb += blockColor.rgb * directLightColor * FOLIAGE_SUN_BOOST;
        #else

        blockColor.rgb += blockColor.rgb * directLightColor * shadowValue * (FOLIAGE_SUN_BOOST * playerDLS);
        #endif
    }
        #endif

        #if defined FOLIAGE_V && !defined NETHER && !defined THE_END
    blockColor.rgb += foliageAlbedo * (shadowValue * directLightColor) * (foliageBackscatter * 0.55 * (1.0 - getAltitudeRain() * 0.55));
        #endif

        #ifdef WETNESS_EFFECTS_ON
    float wetnessAmount = clamp(wetness, 0.0, 1.0) * clamp(skyExposure * 1.4 - 0.4, 0.0, 1.0) * WETNESS_STRENGTH;
    blockColor.rgb *= mix(1.0, 0.88, wetnessAmount * 0.5);
    blockColor.rgb += directLightColor * (wetnessAmount * 0.04 * playerDLS);
        #endif

        #if defined PBR_ACTIVE
    blockColor.rgb += pbrAdditive;
        #endif

    #endif

    #if defined GBUFFER_ENTITIES
    if (entityId == 10101) {
        blockColor = vec4(1.0, 1.0, 1.0, 0.5);
    } else if (entityId == 10201) {
        blockColor = originalEntityColor;
        blockColor.rgb = blockColor.rgb * blockColor.rgb;
        blockColor.a = originalEntityColor.a;
    } else {

        blockColor.a = originalEntityColor.a;
    }
    #endif

    #if MC_VERSION < 11300 && defined GBUFFER_TEXTURED
    blockColor.rgb *= 1.5;
    #endif

    #if defined GBUFFER_TERRAIN && EMISSIVE_ORES == 1
    float orePeakOut = max(max(oreAlbedo.r, oreAlbedo.g), oreAlbedo.b);
    vec3 oreHue = oreAlbedo / max(orePeakOut, 0.001);
    vec3 oreEmit = mix(oreAlbedo, oreHue, 0.55);
    float oreDaySoften = 1.0 - 0.35 * abs(dayNightMix * 2.0 - 1.0);
    blockColor.rgb += oreEmit * (oreMask * 1.35 * ORE_GLOW_STRENGTH * oreDaySoften * (1.0 - nightVision * 0.3));
    #endif

    #if defined GBUFFER_TERRAIN || defined GBUFFER_HAND
    vec3 emitHue = emitAlbedo / max(emitPeak, 0.001);
    vec3 emitColor = mix(emitAlbedo, emitHue * emitPeak, EMISSIVE_RICHNESS);
    float emitNight = 1.0 - smoothstep(0.0, 0.5, dayNightMix);
    float emitCore = smoothstep(0.70, 1.0, emitPeak);
    emitColor += mix(emitHue, vec3(1.0), 0.6) * (emitCore * 0.22 * EMISSIVE_HOTCORE);
    blockColor.rgb += emitColor * (emitMask * EMISSIVE_STRENGTH * 0.62 * (1.0 + 0.35 * EMISSIVE_NIGHT_BOOST * emitNight) * (1.0 - nightVision * 0.3));
    #endif

    #if defined THE_END && defined GBUFFER_TERRAIN
    float endTerrainPulse = mix(0.84 + 0.16 * ydSlowNoise(frameTimeCounter * 0.055, 4.1), 1.0, float(ACCESS_REDUCE_MOTION));
    float endGlowLuma = 0.35 + 0.65 * block_luma;
    if (terrainMaterial == ENTITY_END_CHORUS) {
        blockColor.rgb += vec3(0.30, 0.48, 0.86) * (endTerrainPulse * endGlowLuma * 0.16);
    } else if (terrainMaterial == ENTITY_END_PURPUR) {
        blockColor.rgb += vec3(0.48, 0.26, 0.82) * (endTerrainPulse * endGlowLuma * 0.11);
    } else if (terrainMaterial == ENTITY_S_EMMISIVE) {
        blockColor.rgb += vec3(0.42, 0.62, 0.92) * (endTerrainPulse * endGlowLuma * 0.14);
    }
    #endif

    #if defined THE_END && defined GBUFFER_TERRAIN


    if (END_PORTAL_BLOOM == 1) {
        float portalAmount = 0.0;
        if (terrainMaterial == ENTITY_PORTAL) {
            portalAmount = 1.0;
        } else if (terrainMaterial == ENTITY_END_FRAME) {
            portalAmount = 0.20;
        }
        if (portalAmount > 0.001) {
            vec3 pcoord = terrainWorldPos * 2.4 + vec3(0.0, frameTimeCounter * 0.015, 0.0);
            vec3 pcell = floor(pcoord);
            vec3 plocal = fract(pcoord) - 0.5;
            float pseed = ydHash13(pcell);
            float pstar = (1.0 - smoothstep(0.0, 0.12, length(plocal))) * smoothstep(0.86, 0.99, pseed);
            float pslow = 0.70 + 0.30 * ydSlowNoise(frameTimeCounter * 0.05 + pseed * 17.0, 8.2);
            blockColor.rgb += mix(vec3(0.48, 0.34, 1.0), vec3(0.88, 0.96, 1.0), pseed)
                * (pstar * pslow * portalAmount * END_PORTAL_BLOOM_STRENGTH * 0.55);
            blockColor.rgb += vec3(0.30, 0.24, 0.62)
                * (portalAmount * END_PORTAL_BLOOM_STRENGTH * 0.04 * (1.0 - pstar));
        }
    }
    #endif


    #if !defined THE_END && !defined NETHER
        float blockY = terrainWorldY;

        if (cameraPosition.y > CLOUD_VOLUME_TOP && blockY < CLOUD_PLANE) {
            vec2 screenUV = gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY);
            vec3 currentFog = texture2DLod(gaux4, screenUV, 0.0).rgb;
            vec3 rainFog = ZENITH_SKY_RAIN_COLOR * luma(currentFog) * 0.35;
            

            blockColor.rgb *= 0.4;
            
            blockColor.rgb = mix(blockColor.rgb, rainFog, frogAdjust);
        }
    #endif

    #include "/src/finalcolor.glsl"
    #include "/src/writebuffers.glsl"
}