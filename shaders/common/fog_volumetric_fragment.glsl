#include "/lib/config.glsl"
#include "/lib/color_utils.glsl"
#include "/lib/fog_atmosphere.glsl"
#include "/lib/fog_blend.glsl"
#include "/lib/fog_volumetric.glsl"
#include "/lib/dither.glsl"

/* RENDERTARGETS: 12 */
#ifdef FOG_VOLUMETRIC

uniform sampler2D depthtex0;
uniform sampler2D colortex7;
uniform sampler2D colortex12;
uniform float near;
uniform float far;
uniform float viewWidth;
uniform float viewHeight;
uniform int frameCounter;
uniform int isEyeInWater;
uniform float rainStrength;
uniform ivec2 eyeBrightnessSmooth;
uniform vec3 sunPosition;
uniform float dayNightMix;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferPreviousProjection;
uniform mat4 gbufferPreviousModelView;
uniform vec3 cameraPosition;
uniform vec3 previousCameraPosition;

#ifdef DISTANT_HORIZONS
    uniform sampler2D dhDepthTex0;
    uniform mat4 dhProjectionInverse;
    uniform mat4 dhPreviousProjection;
    uniform int dhRenderDistance;
#endif

#ifdef FOG_VOLUMETRIC_SHADOWS
    uniform sampler2DShadow shadowtex1;
    uniform mat4 shadowModelView;
    uniform mat4 shadowProjection;
    #include "/lib/shadow_math.glsl"
#endif

varying vec2 texcoord;

float fogVolSceneDistance(vec2 uv, float depth, mat4 projectionInverse) {
    vec4 viewPos = projectionInverse * vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    return length(viewPos.xyz / viewPos.w);
}

#ifdef FOG_VOLUMETRIC_SHADOWS
float fogVolShadow(vec3 worldRel) {
    vec3 shadowPos = mat3(shadowModelView) * worldRel + shadowModelView[3].xyz;
    shadowPos = vec3(shadowProjection[0].x, shadowProjection[1].y, shadowProjection[2].z) * shadowPos + shadowProjection[3].xyz;
    shadowPos.xy /= get_shadow_distortion(shadowPos.xy);
    shadowPos.z *= SHADOW_Z_SCALE;
    shadowPos = shadowPos * 0.5 + 0.5;

    if (shadowPos.x < 0.0 || shadowPos.x > 1.0 || shadowPos.y < 0.0 || shadowPos.y > 1.0 ||
        shadowPos.z < 0.0 || shadowPos.z > 1.0 || length(worldRel) > shadowDistance) {
        return 1.0;
    }
    return shadow2D(shadowtex1, shadowPos).r;
}
#endif

#ifdef FOG_VOLUMETRIC_TEMPORAL
vec2 fogVolPreviousUV(vec3 rayDirWorld, float sceneDist, float isSky, float sceneLod) {
    if (isSky > 0.5) {
        vec3 prevDir = mat3(gbufferPreviousModelView) * rayDirWorld;
        vec4 prevClip = gbufferPreviousProjection * vec4(prevDir, 0.0);
        if (abs(prevClip.w) < 1e-6) return vec2(-10.0);
        return prevClip.xy / prevClip.w * 0.5 + 0.5;
    }

    vec3 worldRel = rayDirWorld * sceneDist + cameraPosition - previousCameraPosition;
    vec4 prevView = gbufferPreviousModelView * vec4(worldRel, 1.0);
    #ifdef DISTANT_HORIZONS
        if (sceneLod > 0.5) {
            vec4 prevClip = dhPreviousProjection * prevView;
            if (abs(prevClip.w) < 1e-6) return vec2(-10.0);
            return prevClip.xy / prevClip.w * 0.5 + 0.5;
        }
    #endif
    vec4 prevClip = gbufferPreviousProjection * prevView;
    if (abs(prevClip.w) < 1e-6) return vec2(-10.0);
    return prevClip.xy / prevClip.w * 0.5 + 0.5;
}
#endif

void main() {
    if (isEyeInWater != 0) {
        gl_FragData[0] = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    float fogRange = max(far, 1.0);
    #ifdef DISTANT_HORIZONS
        if (dhRenderDistance > 0) fogRange = float(dhRenderDistance);
    #endif

    float sceneDist = -1.0;
    float sceneLod = 0.0;
    float vanillaDepth = texture2DLod(depthtex0, texcoord, 0.0).r;
    if (vanillaDepth < 0.9999) {
        sceneDist = fogVolSceneDistance(texcoord, vanillaDepth, gbufferProjectionInverse);
    } else {
        #ifdef DISTANT_HORIZONS
            float dhDepth = texture2DLod(dhDepthTex0, texcoord, 0.0).r;
            if (dhDepth > 0.000001 && dhDepth < 0.999999) {
                sceneDist = fogVolSceneDistance(texcoord, dhDepth, dhProjectionInverse);
                sceneLod = 1.0;
            }
        #endif
    }
    float isSky = sceneDist < 0.0 ? 1.0 : 0.0;
    if (isSky > 0.5) sceneDist = fogRange;

    float fogIntensity = clamp(eyeBrightnessSmooth.y * 0.004166666666666667, 0.0, 1.0);
    float rainAmount = clamp(rainStrength, 0.0, 1.0);
    float fogStart = ydFogStartDistance(fogRange, rainAmount);
    float fogSpan = max(fogRange - fogStart, 1.0);
    float marchDist = min(sceneDist, fogRange);

    if (fogIntensity <= 0.001 || marchDist <= 0.0) {
        gl_FragData[0] = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    #if (VOL_LIGHT == 1) || (VOL_LIGHT == 2 && defined SHADOW_CASTING)
        float fogDensityCoeff = FOG_DENSITY * FOG_ADJUST;
    #else
        float fogDensityCoeff = dayBlendFloat(FOG_SUNSET, FOG_DAY, FOG_NIGHT) * FOG_ADJUST;
    #endif

    vec2 ndc = texcoord * 2.0 - 1.0;
    vec4 farClip = gbufferProjectionInverse * vec4(ndc, 1.0, 1.0);
    vec3 viewDir = normalize(farClip.xyz / farClip.w);
    vec3 rayDirWorld = normalize(mat3(gbufferModelViewInverse) * viewDir);

    vec3 lightDir = normalize(mat3(gbufferModelViewInverse) * normalize(sunPosition + vec3(0.0, 1e-5, 0.0)))
        * mix(1.0, -1.0, step(0.5, nightSelect));
    float viewLightCos = max(dot(rayDirWorld, lightDir), 0.0);
    float phase = ydFogPhaseHG(viewLightCos, 0.55);
    float fogSunScatter = clamp(phase * 0.14, 0.0, 1.6);
    float dayAmount = abs(dayNightMix * 2.0 - 1.0);
    float fogGoldenHour = 1.0 - dayAmount;

    vec3 fogColor = texture2DLod(colortex7, texcoord, 0.0).rgb;
    fogColor = mix(fogColor, fogColor * vec3(1.18, 0.90, 0.74) + vec3(0.025, 0.012, 0.0),
        clamp(fogGoldenHour * (0.55 * FOG_GOLDEN_TINT), 0.0, 1.0));
    fogColor = ydreamFogColor(fogColor, fogSunScatter, fogGoldenHour, rainStrength, dayAmount);
    fogColor = mix(vec3(dot(fogColor, vec3(0.2126, 0.7152, 0.0722))), fogColor, FOG_SATURATION) * FOG_BRIGHTNESS;
    fogColor = max(fogColor, vec3(0.0));

    float directStrength = clamp(phase, 0.0, 6.0) * 0.025 * FOG_SUN_SCATTER * dayAmount * (1.0 - rainStrength);

    #ifdef FOG_VOLUMETRIC_TEMPORAL
        float jitter = shiftedDitherMakeup(gl_FragCoord.xy);
    #else
        float jitter = ditherMakeup(gl_FragCoord.xy);
    #endif

    float rainMult = ydFogRainDensity(rainAmount);
    float stepDu = 1.0 / float(FOG_VOLUMETRIC_STEPS);
    float transmittance = 1.0;
    vec3 scatter = vec3(0.0);

    for (int i = 0; i < FOG_VOLUMETRIC_STEPS; i++) {
        float u = (float(i) + jitter) * stepDu;
        float t = marchDist * mix(u, u * u, 0.65);
        float dt = marchDist * (0.35 + 1.3 * u) * stepDu;
        vec3 worldRel = rayDirWorld * t;
        vec3 worldPos = cameraPosition + worldRel;

        float span = clamp((t - fogStart) / fogSpan, 0.0, 1.0);
        float density = 12.0 / max(fogDensityCoeff, 0.1) * ydFogDensityGradient(span, rainAmount) / fogSpan * fogIntensity * rainMult;
        #ifdef GROUND_FOG_ON
            float groundFogTwilight = 1.0 + 1.1 * (1.0 - smoothstep(0.0, 0.45, abs(sunElevation)));
            float groundFogDensity = ydGroundFogDensity(rainStrength, groundFogTwilight);
            density += groundFogDensity * fogIntensity * 0.62 *
                exp(-max(worldPos.y - float(GROUND_FOG_HEIGHT), 0.0) * 0.055);
        #endif
        #ifdef FOG_NOISE_ON
            density *= mix(0.72, 1.18, ydFogPatchNoise(worldPos));
        #endif
        density = max(density, 0.0);

        if (density > 0.0) {
            float visibility = 1.0;
            #ifdef FOG_VOLUMETRIC_SHADOWS
                visibility = fogVolShadow(worldRel);
            #endif
            vec3 sampleColor = fogColor * (1.0 + directStrength * visibility);
            float att = exp(-density * dt);
            scatter += transmittance * (1.0 - att) * sampleColor;
            transmittance *= att;
        }
    }

    #ifdef FOG_MULTIPLE_SCATTER
        scatter += fogColor * (1.0 - transmittance) * (1.0 - transmittance) * 0.22;
    #endif

    #ifdef FOG_VOLUMETRIC_TEMPORAL
        if (frameCounter >= 2 && distance(cameraPosition, previousCameraPosition) < 16.0) {
            vec2 previousUV = fogVolPreviousUV(rayDirWorld, sceneDist, isSky, sceneLod);
            if (previousUV.x >= 0.0 && previousUV.y >= 0.0 && previousUV.x <= 1.0 && previousUV.y <= 1.0) {
                vec2 lowRes = max(floor(vec2(viewWidth, viewHeight) * 0.5), vec2(1.0));
                vec2 historyTexel = (floor(previousUV * lowRes) + 0.5) / lowRes;
                vec4 history = texture2DLod(colortex12, historyTexel, 0.0);
                if (history.a > 0.005 && history.a <= 1.0 && all(greaterThanEqual(history.rgb, vec3(0.0)))) {
                    vec3 historyScatter = min(history.rgb, vec3(50.0));
                    // Reject history that disagrees with the current estimate (disocclusion, weather or lighting changes).
                    float mismatch = max(
                        length(historyScatter - scatter) / max(max(length(scatter), length(historyScatter)), 0.05),
                        abs(history.a - transmittance) * 3.0);
                    float historyWeight = 0.75 * exp(-mismatch * mismatch * 2.0);
                    scatter = mix(scatter, historyScatter, historyWeight);
                    transmittance = mix(transmittance, history.a, historyWeight);
                }
            }
        }
    #endif

    scatter = clamp(scatter, vec3(0.0), vec3(50.0));
    transmittance = clamp(transmittance, 0.0, 1.0);
    gl_FragData[0] = vec4(scatter, transmittance);
}

#else

void main() {
    gl_FragData[0] = vec4(0.0, 0.0, 0.0, 1.0);
}

#endif
