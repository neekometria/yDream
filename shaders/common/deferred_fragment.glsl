#include "/lib/config.glsl"
#ifdef THE_END
    #include "/lib/color_utils_end.glsl"
#elif defined NETHER
    #include "/lib/color_utils_nether.glsl"
#else
    #include "/lib/color_utils.glsl"
#endif

uniform sampler2D colortex1;
uniform ivec2 eyeBrightnessSmooth;
uniform int isEyeInWater;
uniform sampler2D depthtex0;
uniform float far;
uniform float near;
uniform float blindness;
uniform float rainStrength;
uniform int frameCounter;

#if V_CLOUDS != 0
    uniform sampler2D gaux2;
#endif

#if AO == 1
    uniform float aspectRatioInverse;
    uniform float fovYInverse;
#endif




uniform vec3 cameraPosition;
uniform vec3 sunPosition;

#if V_CLOUDS != 0 && !defined UNKNOWN_DIM
    uniform sampler2D noisetex;
#endif

#if defined DISTANT_HORIZONS
    uniform sampler2D dhDepthTex0;
    uniform float dhNearPlane;
    uniform float dhFarPlane;
    uniform mat4 dhProjectionInverse;
#endif

#if defined DISTANT_HORIZONS && V_CLOUDS != 0 && !defined UNKNOWN_DIM
    uniform float viewWidth;
    uniform float viewHeight;
#endif

uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjectionInverse;
uniform int worldTime;
uniform int worldDay;
uniform float pixelSizeX;
uniform float pixelSizeY;



#if AA_TYPE > 0
    uniform vec2 taaOffset;
#endif

#if AO == 1 || (V_CLOUDS != 0 && !defined UNKNOWN_DIM)
    uniform mat4 gbufferProjection;
    uniform float frameTimeCounter;
#endif

varying vec2 texcoord;
varying vec3 upVector;

#if (V_CLOUDS != 0 && !defined UNKNOWN_DIM) && !defined NO_CLOUDY_SKY
    varying float umbral;
    varying vec3 cloudColor;
    varying vec3 darkCloudColor;
#endif

#if AO == 1
    varying float fogDensityCoeff;
#endif

#include "/lib/depth.glsl"
#include "/lib/luma.glsl"
#include "/lib/water_color.glsl"
#include "/lib/water_medium.glsl"

#ifdef DISTANT_HORIZONS
    #include "/lib/depth_dh.glsl"
#endif

#if AO == 1 || (V_CLOUDS != 0 && !defined UNKNOWN_DIM)
    #include "/lib/dither.glsl"
#endif

#if AO == 1
    #include "/lib/ao.glsl"
#endif

#if (V_CLOUDS != 0 && !defined UNKNOWN_DIM)
    #include "/lib/projection_utils.glsl"

    #ifndef THE_END
        #include "/lib/volumetric_clouds.glsl"
    #endif
#endif


void main() {
    vec4 blockColor = texture2DLod(colortex1, texcoord, 0);
    float depth = texture2DLod(depthtex0, texcoord, 0).r;
    float linearDepth = ld(depth);





    float cloudCoverage = 0.0;

    vec2 eyeBrightSmoothFloat = vec2(eyeBrightnessSmooth);

    vec3 eyeDirection = vec3(1.0);

    #if AO == 1 || (V_CLOUDS != 0 && !defined UNKNOWN_DIM)
        #if AA_TYPE > 0
            float dither = shiftedSemiblue(gl_FragCoord.xy);
        #else
            float dither = semiblue(gl_FragCoord.xy);
        #endif
    #endif

    #if (V_CLOUDS != 0 && !defined UNKNOWN_DIM) && !defined NO_CLOUDY_SKY
        {
            vec2 sampleNdc = texcoord * 2.0 - 1.0;
            #if AA_TYPE > 0
                sampleNdc -= taaOffset;
            #endif

            vec4 farPlaneClipPos = gbufferModelViewInverse * gbufferProjectionInverse * vec4(sampleNdc, 1.0, 1.0);
            eyeDirection = normalize(farPlaneClipPos.xyz);





        }

    #else
        #if defined NETHER

        #elif !defined NETHER && !defined THE_END
            if(linearDepth > 0.9999 && isEyeInWater == 1) {
                vec4 screen_pos = vec4(gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY), gl_FragCoord.z, 1.0);
                vec4 fragposition = gbufferProjectionInverse * (screen_pos * 2.0 - 1.0);

                vec4 farPlaneClipPos = gbufferModelViewInverse * vec4(fragposition.xyz, 0.0);
                eyeDirection = normalize(farPlaneClipPos.xyz);
            }
        #endif
    #endif


    #if AO == 1

        #if defined NETHER
            if(NETHER_FOG_DISTANCE == 0) {
                linearDepth = sqrt(linearDepth);
            } else {
                float screen_distance = 2.0 * near * far / (far + near - (2.0 * depth - 1.0) * (far - near));
                linearDepth = screen_distance / NETHER_SIGHT;
            }
        #endif
        float ao_att =
            pow(clamp(linearDepth * 1.6, 0.0, 1.0), mix(fogDensityCoeff, 1.0, rainStrength));

        float final_ao = 1.0;
        if (ao_att < 0.999) {
            final_ao = mix(dbao(dither), 1.0, ao_att);
        }


        float inCloudLayer = smoothstep(CLOUD_PLANE - 10.0, CLOUD_PLANE + 10.0, cameraPosition.y) * 
                            (1.0 - smoothstep(CLOUD_VOLUME_TOP - 10.0, CLOUD_VOLUME_TOP + 10.0, cameraPosition.y));
        final_ao = mix(final_ao, 1.0, inCloudLayer);

        blockColor.rgb *= final_ao;
    #endif

    if(isEyeInWater == 1) {
        bool isSkyPixel = linearDepth > 0.9999;
        #ifdef DISTANT_HORIZONS
            float dhD = texture2DLod(dhDepthTex0, texcoord, 0.0).r;
            if (dhD > 0.000001 && dhD < 0.999999) isSkyPixel = false;
        #endif
        if(isSkyPixel) {
            vec3 waterSkyLight = dayBlend(LIGHT_SUNSET_COLOR, LIGHT_DAY_COLOR, LIGHT_NIGHT_COLOR);
            vec3 underwaterSky = underwaterFogColor(waterSkyLight, eyeBrightSmoothFloat.y * 0.004166666666666667);
            float windowMix = max(smoothstep(0.30, 0.78, eyeDirection.y), rainStrength * 0.6);
            vec3 windowSky = blockColor.rgb * vec3(0.60, 0.84, 1.0);

            blockColor.rgb = mix(underwaterSky, windowSky, windowMix);
        }
    }

    blockColor = clamp(blockColor, vec4(0.0), vec4(vec3(50.0), 1.0));

    /* DRAWBUFFERS:146 */
    gl_FragData[0] = vec4(blockColor.rgb, depth);
    gl_FragData[1] = blockColor;
    gl_FragData[2] = vec4(cloudCoverage, 0.0, 0.0, 1.0);
}
