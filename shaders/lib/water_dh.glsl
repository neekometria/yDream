#ifndef gaux4
    #define gaux4 colortex7
#endif

// Parent DH water TU already declares gbufferProjection[Inverse], depthtex1,
// gaux1 (aliased to colortex4) and worldTime.
#if YDREAM_WATER_SSR_STEPS > 0
    #include "/lib/water_ssr.glsl"
#endif

#include "/lib/water_motion.glsl"
#include "/lib/water_compose.glsl"
#include "/lib/water_body.glsl"

#if AA_TYPE > 0 && MC_VERSION >= 11300
    uniform vec2 taaOffset;
#endif

#if SUN_REFLECTION == 1 && YDREAM_WATER_REFLECT_ACTIVE
    #if !defined NETHER && !defined THE_END
        float sun_reflection(vec3 reflectedDir) {
            vec3 astroDir = normalize(mix(moonPosition, sunPosition, step(0.5, dayNightMix)));
            float alignment = clamp(dot(normalize(reflectedDir), astroDir), 0.0, 1.0);
            float astroElevation = dot(astroDir, upVector);
            float astroFade = smoothstep(-0.02, 0.10, astroElevation);

            // Mesma lobe limitada da água vanilla. Ruído temporal só criava
            // cintilação e não corrigia o aliasing especular.
            float core = pow(alignment, 16.0);
            float body = pow(alignment, 4.0);
            float glint = core * 0.035 + body * 0.012;
            return min(glint * SUN_GLINT_STRENGTH * astroFade * (1.0 - rainStrength), 0.06);
        }
    #endif
#endif

vec3 normal_waves_dh(vec3 pos) {
    // Mesmo campo de ondas da água vanilla; sem fluxo detectado no LOD.
    return ydr_water_texture_normal(pos, vec2(1.0, 0.0), 0.0, visibleSky);
}


vec3 get_normals(vec3 bump, vec3 fragpos) {
    float NdotE = abs(dot(waterNormal, normalize(fragpos)));
    bump *= vec3(NdotE) + vec3(0.0, 0.0, 1.0 - NdotE);

    mat3 tbn_matrix = mat3(
        tangent.x, binormal.x, waterNormal.x,
        tangent.y, binormal.y, waterNormal.y,
        tangent.z, binormal.z, waterNormal.z
    );
    return normalize(bump * tbn_matrix);
}

vec3 water_specular_normal(vec3 normal) {
    vec3 macroNormal = normalize(waterNormal);
    vec3 normalDx = dFdx(normal);
    vec3 normalDy = dFdy(normal);
    float normalVariance = dot(normalDx, normalDx) + dot(normalDy, normalDy);
    float filterAmount = clamp(0.22 + normalVariance * 2.0, 0.22, 0.88);
    return normalize(mix(normal, macroNormal, filterAmount));
}

vec3 water_shader_dh(
    vec3 fragpos,
    vec3 normal,
    vec3 color,
    vec3 sky_reflect,
    vec3 reflected,
    float fresnel,
    float visibleSky,
    float dither,
    vec3 lightColor
) {
    // `texcoord` no DH é a UV do atlas/vertex-data, não a UV da tela (mesma
    // regra do water.glsl). Screen UV vem de gl_FragCoord.
    vec2 screenUV = gl_FragCoord.xy * vec2(pixelSizeX, pixelSizeY);
    float surfaceDepth = ydr_water_surface_distance(fragpos);
    float baseDepth = texture2D(depthtex1, screenUV).r;
    float bedDepth = 1e8;
    float baseDH = 1.0;
    #ifdef DISTANT_HORIZONS
        float dh = texture2D(dhDepthTex1, screenUV).r;
        if (dh > 0.000001 && dh < 0.999999) {
            bedDepth = ydr_water_linear_depth_dh(dh);
        }
        baseDH = dh;
        if (baseDH <= 0.000001) baseDH = texture2D(dhDepthTex0, screenUV).r;
    #endif
    if (bedDepth >= 1e8) {
        if (baseDepth < 0.999999) {
            bedDepth = ydr_water_linear_depth_standard(baseDepth);
        }
    }
    float thickness = ydr_water_surface_thickness(bedDepth, surfaceDepth);

    vec2 offset = vec2(0.0);
    #if REFRACTION == 1
        float refractAmount = 0.012 * (WATER_REFRACTION_STRENGTH * 0.01) *
            clamp(thickness * 0.12, 0.0, 1.0);
        offset = normal.xy * refractAmount;
    #endif
    vec2 refractUV = clamp(screenUV + offset, vec2(pixelSizeX, pixelSizeY),
        vec2(1.0) - vec2(pixelSizeX, pixelSizeY));
    float destinationDepth = baseDepth;
    bool refractValid = baseDepth < 0.999999;
    if (offset.x != 0.0 || offset.y != 0.0) {
        destinationDepth = texture2D(depthtex1, refractUV).r;
        refractValid = destinationDepth < 0.999999 && destinationDepth >= baseDepth - 0.00005;
    }
    float destDHDepth = 1.0;
    #ifdef DISTANT_HORIZONS
        destDHDepth = refractUV == screenUV ? baseDH : texture2D(dhDepthTex1, refractUV).r;
        if (destDHDepth <= 0.000001) destDHDepth = texture2D(dhDepthTex0, refractUV).r;
        if (!refractValid && baseDH > 0.000001 && baseDH < 0.999999) {
            refractValid = destDHDepth > 0.000001 && destDHDepth < 0.999999 &&
                destDHDepth >= baseDH - 0.00005;
        }
    #endif
    if (!refractValid) {
        refractUV = screenUV;
        destinationDepth = baseDepth;
        #ifdef DISTANT_HORIZONS
            destDHDepth = baseDH;
        #endif
    }
    vec3 bedColor = texture2D(gaux1, refractUV).rgb;
    // Nevoa fisica sobre o fundo visto atraves da agua: o sample do gaux1
    // no LOD sai com a fog "de ar" do DH, entao a agua precisa absorver
    // pelo caminho real dentro dela ate o fundo refratado.
    bedColor = ydr_bed_underwater_fog(bedColor, surfaceDepth, refractUV,
        destinationDepth, destDHDepth, visibleSky, lightColor);
    vec3 result = ydr_water_compose(fragpos, normal, color, sky_reflect, bedColor,
        thickness, fresnel, visibleSky, lightColor);

    if (isEyeInWater == 0) {
        #if SUN_REFLECTION == 1 && !defined NETHER && !defined THE_END && YDREAM_WATER_REFLECT_ACTIVE
            result += vec3(sun_reflection(reflect(normalize(fragpos), normal))) *
                lightColor * visibleSky * (1.0 - rainStrength) * 0.35;
        #endif
    }

    return result;
}