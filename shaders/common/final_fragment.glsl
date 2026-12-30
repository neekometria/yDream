#include "/lib/config.glsl"
#if defined THE_END
    #include "/lib/mythic_common.glsl"
#endif

/*
const int noisetexFormat = RG8;
*/
#if AA_SMAA
/*
const int colortex0Format = RGBA16F;
*/
#else
/*
const int colortex0Format = R11F_G11F_B10F;
*/
#endif
#ifdef DOF
/*
const int colortex1Format = RGBA16F;
*/
#else
/*
const int colortex1Format = R11F_G11F_B10F;
*/
#endif
#ifdef YDREAM_LIGHT_BUFFERS
/*
const int colortex2Format = RGBA16F;
const int colortex9Format = RGBA8;
*/
const bool colortex9Clear = true;
#if YDREAM_RSM_GI > 0
/*
const int colortex10Format = RGBA16F;
const int colortex14Format = RGBA16F;
*/
const bool colortex10Clear = false;
const bool colortex14Clear = true;
#endif
#if YDREAM_VOXEL_LIGHT > 0
/*
const int colortex11Format = RGBA8;
*/
const bool colortex11Clear = true;
#endif
#if YDREAM_VOXEL_LIGHT > 0


#endif
#else
/*
const int colortex2Format = R8;
*/
#endif

#if YDREAM_VOXEL_LIGHT == 0
/*
const int colortex8Format = RGBA16F;
*/
const bool colortex8Nearest = true;
const bool colortex8Clear = true;
#endif

#ifdef FOG_VOLUMETRIC
/*
const int colortex12Format = RGBA16F;
*/
const bool colortex12Clear = false;
const bool colortex12Nearest = true;
#endif

/*
const int colortex3Format = RGBA16F;
const int gaux1Format = R11F_G11F_B10F;
const int gaux3Format = R11F_G11F_B10F;
const int gaux4Format = R11F_G11F_B10F;


const int gaux2Format = R8;
const int shadowcolor0Format = RGBA8;
*/

const bool colortex0Clear = false;
const bool colortex1Clear = false;
#ifdef YDREAM_LIGHT_BUFFERS
const bool colortex2Clear = true;
#else
const bool colortex2Clear = false;
#endif
const bool colortex3Clear = false;
const bool gaux1Clear = false;
const bool gaux3Clear = false;
const bool gaux4Clear = false;

#ifdef DEBUG_MODE
    uniform sampler2D shadowtex1;
    uniform sampler2D shadowcolor0;
    uniform sampler2D colortex3;
#endif

uniform sampler2D colortex1;
uniform float viewWidth;
uniform float viewHeight;
uniform int frameCounter;
uniform int isEyeInWater;
#ifdef FOG_VOLUMETRIC
    uniform sampler2D colortex12;
    #ifdef DISTANT_HORIZONS
        uniform sampler2D dhDepthTex0;
        uniform float dhNearPlane;
        uniform float dhFarPlane;
    #endif
#endif
#if defined THE_END
uniform float frameTimeCounter;
#endif

#if YDREAM_LETTERBOX == 1
    uniform float letterboxAmount;
#endif

#if YDREAM_OUTLINES == 1 || YDREAM_CEL == 1 || defined FOG_VOLUMETRIC
    uniform sampler2D depthtex0;
    uniform float near;
    uniform float far;
#endif

#if AA_TYPE == 3 || defined IMAGE_SHARPENING || AA_SMAA || YDREAM_OUTLINES == 1 || YDREAM_CEL == 1 || defined FOG_VOLUMETRIC
    uniform float pixelSizeX;
    uniform float pixelSizeY;
#endif

#if AA_SMAA
    uniform sampler2D colortex0;
#endif

#if YDREAM_VOXEL_LIGHT > 0
uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;


uniform vec3 ydCameraPosition;
#include "/lib/voxel_field.glsl"
#endif

varying vec2 texcoord;

#if PIXELATION > 0
    vec2 pixelTexcoord;
    #define texcoord pixelTexcoord
#endif

#include "/lib/luma.glsl"

#if AA_SMAA
    #include "/lib/smaa_blend.glsl"
#endif

#if AA_TYPE == 3
    #include "/lib/fxaa.glsl"
#endif

#include "/lib/basic_utils.glsl"
#include "/lib/tone_maps.glsl"

#ifdef COLOR_BLINDNESS
    #include "/lib/color_blindness.glsl"
#endif

#if CHROMA_ABER == 1
    #include "/lib/aberration.glsl"
#endif

#ifdef IMAGE_SHARPENING
    #include "/lib/cas.glsl"
#endif

float grainHash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

#ifdef FOG_VOLUMETRIC
    float fogVolLinearDistance(float depth, float nearPlane, float farPlane) {
        return farPlane * nearPlane / max(farPlane - depth * (farPlane - nearPlane), 0.0001);
    }

    float fogVolSceneDistance(vec2 uv, out float isSky) {
        float depth = texture2D(depthtex0, uv).r;
        if (depth < 0.9999) {
            isSky = 0.0;
            return fogVolLinearDistance(depth, near, far);
        }
        #ifdef DISTANT_HORIZONS
            float dhDepth = texture2D(dhDepthTex0, uv).r;
            if (dhDepth > 0.000001 && dhDepth < 0.999999) {
                isSky = 0.0;
                return fogVolLinearDistance(dhDepth, dhNearPlane, dhFarPlane);
            }
        #endif
        isSky = 1.0;
        return far;
    }

    vec4 fogVolTap(vec2 tapUV, float centerDist, float spatialWeight, out float weight) {
        float tapSky;
        float tapDist = fogVolSceneDistance(tapUV, tapSky);
        weight = tapSky > 0.5 ? 0.0 : spatialWeight *
            exp(-abs(tapDist - centerDist) / max(centerDist, 0.01) * 6.0);
        return texture2D(colortex12, tapUV) * weight;
    }

    vec4 fogVolSample(vec2 uv, float centerDist) {
        vec2 lowRes = max(floor(vec2(viewWidth, viewHeight) * 0.5), vec2(1.0));
        vec2 sampleUV = uv * lowRes - 0.5;
        vec2 base = floor(sampleUV);
        vec2 f = sampleUV - base;
        vec2 lo = 0.5 / lowRes;
        vec2 hi = 1.0 - lo;
        vec2 uv00 = clamp((base + vec2(0.5, 0.5)) / lowRes, lo, hi);
        vec2 uv10 = clamp((base + vec2(1.5, 0.5)) / lowRes, lo, hi);
        vec2 uv01 = clamp((base + vec2(0.5, 1.5)) / lowRes, lo, hi);
        vec2 uv11 = clamp((base + vec2(1.5, 1.5)) / lowRes, lo, hi);

        float w00, w10, w01, w11;
        vec4 result = fogVolTap(uv00, centerDist, (1.0 - f.x) * (1.0 - f.y), w00);
        result += fogVolTap(uv10, centerDist, f.x * (1.0 - f.y), w10);
        result += fogVolTap(uv01, centerDist, (1.0 - f.x) * f.y, w01);
        result += fogVolTap(uv11, centerDist, f.x * f.y, w11);
        float weightSum = w00 + w10 + w01 + w11;
        if (weightSum < 0.0001) {
            return texture2D(colortex12, clamp(uv, lo, hi));
        }
        return result / weightSum;
    }
#endif

#if YDREAM_OUTLINES == 1
    float outlineInverseDepth(vec2 uv) {
        float d = texture2D(depthtex0, uv).r;
        return (far - d * (far - near)) / (near * far);
    }

    float outlineMask(vec2 uv, float widthScale) {
        float centerInv = outlineInverseDepth(uv);
        float centerDist = 1.0 / max(centerInv, 0.000001);
        float fadeEnd = far * OUTLINE_DISTANCE;
        float distanceFade = 1.0 - smoothstep(fadeEnd * 0.45, fadeEnd, centerDist);

        if (distanceFade <= 0.001) return 0.0;

        float resolutionScale = max(viewHeight / 1080.0, 1.0) * 1.15;
        vec2 px = vec2(pixelSizeX, pixelSizeY) * (OUTLINE_THICKNESS * widthScale * resolutionScale * mix(1.0, 0.6, 1.0 - distanceFade));
        vec2 dg = px * 0.7071068;

        float sE = outlineInverseDepth(uv + vec2(px.x, 0.0));
        float sW = outlineInverseDepth(uv - vec2(px.x, 0.0));
        float sN = outlineInverseDepth(uv + vec2(0.0, px.y));
        float sS = outlineInverseDepth(uv - vec2(0.0, px.y));
        float sNE = outlineInverseDepth(uv + dg);
        float sSW = outlineInverseDepth(uv - dg);
        float sNW = outlineInverseDepth(uv + vec2(-dg.x, dg.y));
        float sSE = outlineInverseDepth(uv + vec2(dg.x, -dg.y));

        float lapAxis = max(centerInv - 0.5 * (sE + sW), centerInv - 0.5 * (sN + sS));
        float lapDiag = max(centerInv - 0.5 * (sNE + sSW), centerInv - 0.5 * (sNW + sSE));
        float relative = min(lapAxis, lapDiag) / centerInv;

        float edge = smoothstep(0.035, 0.11, relative);
        float threshold = centerInv * 0.88;
        float farCount = step(sE, threshold) + step(sW, threshold) + step(sN, threshold) + step(sS, threshold) +
            step(sNE, threshold) + step(sSW, threshold) + step(sNW, threshold) + step(sSE, threshold);
        float farFraction = farCount * 0.125;
        float speckle = 1.0 - smoothstep(0.80, 0.97, farFraction);

        return edge * speckle * distanceFade;
    }
#endif

void main() {
    #if PIXELATION > 0
        pixelTexcoord = (floor(gl_FragCoord.xy / float(PIXELATION)) + 0.5) * float(PIXELATION) * vec2(1.0 / viewWidth, 1.0 / viewHeight);
    #endif

    #if CHROMA_ABER == 1
        vec3 blockColor = color_aberration();
    #else
        vec3 blockColor;
        #if AA_SMAA
            blockColor = smaaBlend(texcoord);
        #elif defined IMAGE_SHARPENING
            blockColor = CAS(texcoord);
        #else
            blockColor = texture2D(colortex1, texcoord).rgb;
        #endif
        #if AA_TYPE == 3 && !defined DOF
            blockColor = fxaa311(blockColor, 5);
        #endif
    #endif

    #ifdef FOG_VOLUMETRIC
        if (isEyeInWater == 0) {
            vec2 fogUV = gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY);
            float fogSky;
            float fogDist = fogVolSceneDistance(fogUV, fogSky);
            if (fogSky < 0.5) {
                vec4 fog = fogVolSample(fogUV, fogDist);
                blockColor = blockColor * fog.a + fog.rgb;
            }
        }
    #endif

    blockColor *= vec3(YDREAM_EXPOSURE * YDREAM_STYLE_EXPOSURE_MULT);
    blockColor = custom_sigmoid(blockColor);






    blockColor = max(blockColor, vec3(0.0));
    blockColor = ydreamContrast(blockColor, YDREAM_CONTRAST * YDREAM_STYLE_CONTRAST_MULT);

    blockColor *= vec3(
        1.0 + GRADE_WARMTH * 0.08 + GRADE_TINT * 0.04,
        1.0 - GRADE_TINT * 0.06,
        1.0 - GRADE_WARMTH * 0.08 + GRADE_TINT * 0.04
    );

    float gradeLuma = luma(blockColor);
    float chroma = max(max(blockColor.r, blockColor.g), blockColor.b) - min(min(blockColor.r, blockColor.g), blockColor.b);
    float vibrance = 1.0 + (GRADE_VIBRANCE + STYLE_VIBRANCE) * (1.0 - clamp(chroma * 1.6, 0.0, 1.0));
    blockColor = mix(vec3(gradeLuma), blockColor, vibrance);
    gradeLuma = luma(blockColor);
    blockColor = mix(vec3(gradeLuma), blockColor, YDREAM_SATURATION * YDREAM_STYLE_SATURATION_MULT);

    float splitLuma = luma(blockColor);
    float shadowWeight = 1.0 - smoothstep(0.0, 0.48, splitLuma);
    float highWeight = smoothstep(0.52, 1.0, splitLuma);
    vec3 splitShadow = STYLE_SPLIT_SHADOW / max(luma(STYLE_SPLIT_SHADOW), 0.001);
    vec3 splitHigh = STYLE_SPLIT_HIGH / max(luma(STYLE_SPLIT_HIGH), 0.001);
    blockColor *= mix(vec3(1.0), splitShadow, shadowWeight * STYLE_SPLIT_STRENGTH * 0.5);
    blockColor *= mix(vec3(1.0), splitHigh, highWeight * STYLE_SPLIT_STRENGTH * 0.5);

    float coolMask = 1.0 - smoothstep(0.30, 0.95, splitLuma);
    blockColor *= mix(vec3(1.0), vec3(0.93, 0.985, 1.10), STYLE_COOL_GRADE * coolMask);

    float lkLuma = luma(blockColor);
    blockColor += vec3(GRADE_SHADOWS * 0.06) * (1.0 - smoothstep(0.0, 0.5, lkLuma));
    blockColor *= 1.0 + GRADE_HIGHLIGHTS * 0.12 * smoothstep(0.5, 1.0, lkLuma);
    blockColor = pow(max(blockColor, vec3(0.0)), vec3(1.0 / GRADE_GAMMA));
    blockColor = blockColor * (1.0 - GRADE_FADE) + vec3(GRADE_FADE);

    #if COLOR_FILTER > 0
        float lkTone = smoothstep(0.15, 0.85, luma(blockColor));
        vec3 lkLook = blockColor;
        #if COLOR_FILTER == 1
            lkLook = vec3(luma(blockColor)) * vec3(1.14, 0.97, 0.74);
        #elif COLOR_FILTER == 2
            lkLook = (vec3(luma(blockColor)) - 0.5) * 1.18 + 0.5;
        #elif COLOR_FILTER == 3
            lkLook = blockColor * mix(vec3(0.86, 1.02, 1.14), vec3(1.14, 1.0, 0.84), lkTone);
        #elif COLOR_FILTER == 4
            lkLook = mix(blockColor, vec3(luma(blockColor)), 0.22) * 0.88 + vec3(0.10);
        #elif COLOR_FILTER == 5
            lkLook = blockColor * mix(vec3(1.06, 0.90, 1.04), vec3(1.12, 0.98, 0.84), lkTone);
        #endif
        blockColor = mix(blockColor, lkLook, COLOR_FILTER_STRENGTH);
    #endif

    float hrPeak = max(max(blockColor.r, blockColor.g), blockColor.b);
    float hrOver = max(hrPeak - 0.78, 0.0);
    float hrScale = hrPeak > 0.78 ? (0.78 + hrOver / (1.0 + hrOver * HIGHLIGHT_ROLLOFF * 3.0)) / hrPeak : 1.0;
    blockColor *= hrScale;

    #if YDREAM_CEL == 1
        float celLuma = min(luma(blockColor), 1.0);
        float celScaled = celLuma * float(CEL_BANDS);
        float celBase = floor(celScaled);
        float celStep = celBase + smoothstep(0.25, 0.75, celScaled - celBase);
        float celTarget = celStep / float(CEL_BANDS);
        vec3 celColor = blockColor * (max(celTarget, 0.02) / max(celLuma, 0.02));
        float celSolid = step(texture2D(depthtex0, texcoord).r, 0.9999);
        blockColor = mix(blockColor, celColor, CEL_STRENGTH * celSolid);
    #endif

    #if YDREAM_OUTLINES == 1
        float outlineEdge = outlineMask(texcoord, 1.0);
        float outlineBoost = 1.0;
        vec3 outlineTint = vec3(OUTLINE_COLOR_R, OUTLINE_COLOR_G, OUTLINE_COLOR_B);
        vec3 outlineInk = outlineTint + blockColor * 0.04;
        blockColor = mix(blockColor, outlineInk, clamp(outlineEdge * OUTLINE_STRENGTH * outlineBoost, 0.0, 1.0));
    #endif

    #if YDREAM_STYLE_VIGNETTE == 1
        vec2 vignetteCoord = (texcoord - 0.5) * vec2(1.0, 0.925);
        float vignetteFactor = 1.0 - smoothstep(0.35, 0.95, length(vignetteCoord) * 1.35) * VIGNETTE_STRENGTH;
        blockColor *= vignetteFactor;
    #endif

    #if defined THE_END


        float echoEnable = float(END_ECHO) * (1.0 - float(ACCESS_REDUCE_MOTION));
        if (echoEnable > 0.0) {
            float echoSlow = (ydSlowNoise(frameTimeCounter * 0.004, 13.0) * 0.7
                + ydSlowNoise(frameTimeCounter * 0.011, 4.2) * 0.3) - 0.5;
            float echoAmount = echoSlow * END_ECHO_STRENGTH * echoEnable;
            blockColor *= 1.0 + echoAmount * 0.06;
            float echoGrain = grainHash(texcoord * vec2(173.0, 131.0) + vec2(13.7, 7.1)) - 0.5;
            blockColor += vec3(echoGrain) * (abs(echoAmount) * 0.018);
        }
    #endif

    #if YDREAM_GRAIN == 1
        float grain = grainHash(gl_FragCoord.xy + mod(float(frameCounter), 64.0) * 17.13) - 0.5;
        float grainMask = 1.0 - abs(luma(blockColor) * 2.0 - 1.0) * 0.55;
        blockColor += grain * FILM_GRAIN_STRENGTH * grainMask;
    #endif

    #if YDREAM_LETTERBOX == 1
        float screenAspect = viewWidth / viewHeight;
        float barHeight = max(0.0, 1.0 - screenAspect / LETTERBOX_RATIO) * 0.5 * letterboxAmount;
        float barEdge = 1.0 / viewHeight;
        float barMask = smoothstep(barHeight - barEdge, barHeight + barEdge, texcoord.y) *
            smoothstep(barHeight - barEdge, barHeight + barEdge, 1.0 - texcoord.y);
        blockColor *= barMask;
    #endif

    #if ANTI_BANDING == 1
        float bandNoise = fract(52.9829189 * fract(dot(gl_FragCoord.xy + mod(float(frameCounter), 16.0) * 5.37, vec2(0.06711056, 0.00583715)))) - 0.5;
        blockColor += bandNoise * (1.0 / 255.0);
    #endif

    blockColor = max(blockColor, vec3(0.0));

    #ifdef COLOR_BLINDNESS
        blockColor = color_blindness(blockColor);
    #endif

    #ifdef DEBUG_MODE
        if(texcoord.x < 0.5 && texcoord.y < 0.5) {
            blockColor = texture2D(shadowtex1, texcoord * 2.0).rrr;
        } else if(texcoord.x >= 0.5 && texcoord.y >= 0.5) {
            blockColor = vec3(YDREAM_EXPOSURE * 0.25);
        } else if(texcoord.x < 0.5 && texcoord.y >= 0.5) {
            blockColor = texture2D(colortex1, ((texcoord - vec2(0.0, 0.5)) * 2.0)).rgb;
        } else if(texcoord.x >= 0.5 && texcoord.y < 0.5) {
            blockColor = texture2D(shadowcolor0, ((texcoord - vec2(0.5, 0.0)) * 2.0)).rgb;
        } else {
            blockColor = vec3(0.5);
        }
        gl_FragData[0] = vec4(blockColor, 1.0);
    #else
        #if YDREAM_VOXEL_LIGHT > 0 && SS_DEBUG == 5


        vec2 dbgSq = min(floor(texcoord * 96.0), 95.0);
        gl_FragData[0] = vec4(vlfSampleLatest((vec3(dbgSq.x, 48.0, dbgSq.y) + vec3(0.5)) / vec3(96.0, 96.0, 96.0)).rgb, 1.0);
        #else
        gl_FragData[0] = vec4(blockColor, 1.0);
        #endif
    #endif
}