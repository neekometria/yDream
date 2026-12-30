#ifndef DH_WATER_F
    #define DH_WATER_F
#endif

#include "/lib/config.glsl"
#ifdef THE_END
    #include "/lib/color_utils_end.glsl"
#elif defined NETHER
    #include "/lib/color_utils_nether.glsl"
#else
    #include "/lib/color_utils.glsl"
#endif

uniform sampler2D tex;
uniform float pixelSizeX;
uniform float pixelSizeY;
uniform float near;
uniform float far;
uniform sampler2D colortex4;
uniform sampler2D colortex7;
#define gaux1 colortex4
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferProjection;
uniform sampler2D noisetex;
uniform sampler2D depthtex0;
uniform sampler2D depthtex1;
uniform sampler2D dhDepthTex1;
uniform sampler2D dhDepthTex0;
uniform float frameTimeCounter;
uniform int isEyeInWater;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform int worldTime;
uniform int worldDay;
uniform float nightVision;
uniform float rainStrength;
uniform float dayNightMix;
uniform ivec2 eyeBrightnessSmooth;
uniform float viewWidth;
uniform float viewHeight;
uniform float dhNearPlane;
uniform float dhFarPlane;
uniform vec3 cameraPosition;
uniform mat4 gbufferModelViewInverse;
uniform int dhRenderDistance;

#if defined SHADOW_CASTING && !defined NETHER
uniform sampler2DShadow shadowtex1;
    #if defined COLORED_SHADOW
uniform sampler2DShadow shadowtex0;
uniform sampler2D shadowcolor0;
    #endif
#endif
#include "/lib/shadow_frag.glsl"

uniform float blindness;

#if MC_VERSION >= 11900
uniform float darknessFactor;
uniform float darknessLightFactor;
#endif

varying vec2 texcoord;
varying vec4 tintColor;
varying vec3 directLightColor;
varying vec3 candleColor;
varying float directLightStrength;
varying vec3 omniLight;
varying vec4 position;
varying vec3 fragposition;
varying vec3 tangent;
varying vec3 binormal;
varying vec3 waterNormal;
varying vec3 zenithSkyColor;
varying vec3 horizonSkyColor;
varying vec3 upVector;
varying float visibleSky;
varying vec2 lmcoord;
varying float blockType;
varying float frogAdjust;
varying float fogSunScatter;

#include "/lib/projection_utils.glsl"
#include "/lib/basic_utils.glsl"
#include "/lib/dither.glsl"


#if defined CLOUD_REFLECTION && (V_CLOUDS != 0 && !defined UNKNOWN_DIM) && !defined NO_CLOUDY_SKY
    uniform sampler2D ydCloudNoise;
    #define YDREAM_CLOUD_NOISE_TEX ydCloudNoise
    #include "/lib/volumetric_clouds.glsl"


    vec3 cloudColor;
    vec3 darkCloudColor;
    float umbral;

    #define YDR_WATER_WINDOW_CLOUDS
#endif

#include "/lib/water_dh.glsl"
#include "/lib/depth.glsl"
#include "/lib/luma.glsl"
#include "/lib/fog_blend.glsl"



void main() {
    vec2 eyeBrightSmoothFloat = vec2(eyeBrightnessSmooth);
    vec3 realLight;
    #if AA_TYPE > 0
    float dither = shiftedRDither(gl_FragCoord.xy);
    #else
    float dither = rDither(gl_FragCoord.xy);
    #endif

    float dhSpan = far - dhNearPlane;



    float fogDistance = length(fragposition.xyz);









    float d = texture2DLod(depthtex0, vec2(gl_FragCoord.x / viewWidth, gl_FragCoord.y / viewHeight), 0.0).r;
    float linearDepth = ld(d);
    if(linearDepth < 0.9999) {
        float sceneViewDepth = linearDepth * far / max(2.0 - linearDepth, 1e-4);
        float waterViewDepth = abs(fragposition.z);
        if(sceneViewDepth < waterViewDepth - max(0.05, waterViewDepth * 0.02)) {
            discard;
            return;
        }
    }





    if(dhRenderDistance > 0 && dhNearPlane > 0.0 && dhSpan > 1.0) {
        float sup = dhSpan * TRANSITION_DH_SUP;
        float inf = dhSpan * TRANSITION_DH_INF;
        float fadeSpan = max(far - sup - inf - dhNearPlane, 1.0);
        float dhUmbral = (fogDistance - (dhNearPlane + inf)) / fadeSpan;


        bool dhIsWater = blockType < DH_BLOCK_WATER + 0.5 &&
            blockType > DH_BLOCK_WATER - 0.5;
        if(dhUmbral <= dither && dhIsWater) {
            discard;
            return;
        }
    } else if(fogDistance < dhNearPlane) {

        discard;
        return;
    }





    #ifdef VANILLA_WATER
    vec3 waterNormalBase = vec3(0.0, 0.0, 1.0);
    #else
    vec3 mapPos = position.xyz + cameraPosition;
    vec3 waterNormalBase = normal_waves_dh(mapPos.xzy);
    #endif

    vec3 surfaceNormal;
    if(blockType < DH_BLOCK_WATER + 0.5 && blockType > DH_BLOCK_WATER - 0.5) {
        surfaceNormal = get_normals(waterNormalBase, fragposition);


        if (isEyeInWater == 0 && !gl_FrontFacing) surfaceNormal = -surfaceNormal;
    } else {
        surfaceNormal = get_normals(vec3(0.0, 0.0, 1.0), fragposition);
    }

    float normalDotEye = dot(surfaceNormal, normalize(fragposition));
    float fresnel = 0.02 + 0.98 * pow(clamp(1.0 + normalDotEye, 0.0, 1.0), STYLE_WATER_FRESNEL);

    vec3 reflectWaterVector = reflect(fragposition, surfaceNormal);
    vec3 normalizedReflectWaterVector = normalize(reflectWaterVector);

    vec3 skyColorReflect;
    if(isEyeInWater == 0 || isEyeInWater == 2) {
        skyColorReflect = mix(horizonSkyColor, zenithSkyColor, smoothstep(0.0, 1.0, pow(clamp(dot(normalizedReflectWaterVector, upVector), 0.0001, 1.0), 0.333)));
    } else {
        skyColorReflect = zenithSkyColor * .5 * ((eyeBrightSmoothFloat.y * .8 + 48) * 0.004166666666666667);
    }

    skyColorReflect = xyzToRgb(skyColorReflect);

    #if !defined NETHER && !defined THE_END && YDREAM_WATER_REFLECT_ACTIVE
        if(isEyeInWater == 0) {
            vec3 reflectAstro = normalize(mix(moonPosition, sunPosition, step(0.5, dayNightMix)));
            float reflectAlign = max(dot(normalizedReflectWaterVector, reflectAstro), 0.0);
            float reflectFade = smoothstep(-0.05, 0.12, dot(reflectAstro, upVector)) * (1.0 - rainStrength);
            float reflectGlow = pow(reflectAlign, 6.0) * 0.16 + pow(reflectAlign, 32.0) * 0.30;
            skyColorReflect += directLightColor * (reflectGlow * reflectFade * STYLE_SUN_GLOW * SUN_GLOW);
        }
    #endif



    #if defined YDREAM_WATER_CLOUD_REFLECT && (V_CLOUDS != 0 && !defined UNKNOWN_DIM) && !defined NO_CLOUDY_SKY
        umbral = cloud_daily_umbral();
        #include "/src/cloud_palette.glsl"
        if (isEyeInWater == 0) {
            vec3 worldReflectDir = normalize(mat3(gbufferModelViewInverse) * reflectWaterVector);
            vec3 cloudReflect = get_cloud_reflection(worldReflectDir, skyColorReflect,
                position.xyz + cameraPosition, umbral, cloudColor, darkCloudColor,
                normalize((gbufferModelViewInverse * vec4(sunPosition, 0.0)).xyz) *
                    mix(-1.0, 1.0, step(0.5, dayNightMix)));
            skyColorReflect = max(cloudReflect, vec3(0.0));
        }
    #endif

    
    #if !defined VANILLA_WATER && WATER_TEXTURE == 1
    vec4 blockColor = vec4(0.1);

    vec3 synthesisPosition = (position.xyz + cameraPosition) * 8.0;
    synthesisPosition = floor(synthesisPosition + 0.01);
    float noise = hash13(synthesisPosition);
    noise *= noise;
    noise *= noise;
    noise *= noise;
    float syntheticNoise = (noise * 0.3) + 0.5;
    blockColor.rgb += vec3(syntheticNoise);
    #elif defined VANILLA_WATER

    vec4 blockColor = texture2D(tex, texcoord);
    #else
    vec4 blockColor;
    #endif

    if(blockType < DH_BLOCK_WATER + 0.5 && blockType > DH_BLOCK_WATER - 0.5) {
    #ifdef VANILLA_WATER
        float shadowValue = abs((dayNightMix * 2.0) - 1.0);
        #if defined SHADOW_CASTING && !defined NETHER
        shadowValue = shadowBlocklightCoupling(shadowValue, candleColor);
        #endif

        float fresnelTex = luma(blockColor.rgb);

        realLight = omniLight +
            (directLightStrength * shadowValue * directLightColor) * (1.0 - rainStrength * 0.55) +
            candleColor;

        realLight *= (fresnelTex * 2.0) - 0.25;

        blockColor.rgb *= mix(realLight, vec3(1.0), nightVision * .125) * tintColor.rgb;

        blockColor.rgb = water_shader_dh(fragposition, surfaceNormal, blockColor.rgb, skyColorReflect, normalizedReflectWaterVector, fresnel, visibleSky, dither, directLightColor);
        blockColor.a = 1.0;
    #else
        #if WATER_TEXTURE == 1
        float waterTexture = luma(blockColor.rgb);
        #else
        float waterTexture = 1.0;
        #endif

        realLight = omniLight +
            (directLightStrength * visibleSky * directLightColor) * (1.0 - rainStrength * 0.55) +
            candleColor;

        float waterNightDim = 1.0 - smoothstep(0.0, 0.35, dayNightMix);
        realLight *= 1.0 - 0.45 * waterNightDim;

        #if WATER_COLOR_SOURCE == 0
        blockColor.rgb = waterTexture * realLight * WATER_COLOR;
        #elif WATER_COLOR_SOURCE == 1
        blockColor.rgb = 0.3 * waterTexture * realLight * tintColor.rgb;
        #endif


        #if !defined NETHER && !defined THE_END
            if(isEyeInWater == 0) {
                vec3 sssLight = normalize(mix(moonPosition, sunPosition, step(0.5, dayNightMix)));
                float sssView = pow(max(dot(normalize(fragposition), sssLight), 0.0), 3.0);
                float sssCrest = clamp(length(waterNormalBase.xy) * 2.4, 0.0, 1.0);
                float sssFade = smoothstep(0.0, 0.25, dot(sssLight, upVector)) * (1.0 - rainStrength);
                blockColor.rgb += directLightColor * WATER_COLOR * (sssView * (0.35 + 0.65 * sssCrest) * sssFade * visibleSky * 1.6 * (1.0 - 0.6 * waterNightDim));
            }
        #endif

        #if WATER_TEXTURE == 1
        float waterFresnelTex = waterTexture + 0.25;
        waterFresnelTex *= waterFresnelTex;
        waterFresnelTex *= waterFresnelTex;
        fresnel = clamp(fresnel * waterFresnelTex, 0.0, 1.0);
        #endif

        blockColor.rgb = water_shader_dh(fragposition, surfaceNormal, blockColor.rgb, skyColorReflect, normalizedReflectWaterVector, fresnel, visibleSky, dither, directLightColor);



        blockColor.a = 1.0;
    #endif

    } else {

        blockColor = tintColor;

        float shadowValue = abs((dayNightMix * 2.0) - 1.0);
        #if defined SHADOW_CASTING && !defined NETHER
        shadowValue = shadowBlocklightCoupling(shadowValue, candleColor);
        #endif

        realLight = omniLight +
            (directLightStrength * shadowValue * directLightColor) * (1.0 - getAltitudeRain() * 0.55) +
            candleColor;

        blockColor.rgb *= mix(realLight, vec3(1.0), nightVision * .125);
    }

    #if !defined NETHER && !defined THE_END
        if (isEyeInWater == 1 &&
            blockType < DH_BLOCK_WATER + 0.5 && blockType > DH_BLOCK_WATER - 0.5) {
            blockColor.a = 1.0;
        }
    #endif

    #include "/src/finalcolor_dh.glsl"
    #include "/src/writebuffers.glsl"
}