// Small bounded view-space SSR used only for above-water reflections.
// Caller supplies opaque scene color/depth, avoiding water feedback.
#ifndef YDREAM_WATER_SSR_INCLUDED
#define YDREAM_WATER_SSR_INCLUDED


vec3 ydr_water_reconstruct_view(vec2 uv, float depth) {
    vec4 clip = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 viewPos = gbufferProjectionInverse * clip;
    float w = abs(viewPos.w) < 1e-6 ? (viewPos.w < 0.0 ? -1e-6 : 1e-6) : viewPos.w;
    return viewPos.xyz / w;
}

vec3 ydr_water_project_view(vec3 viewPos) {
    vec4 clip = gbufferProjection * vec4(viewPos, 1.0);
    float w = clip.w >= 0.0 ? max(clip.w, 1e-6) : min(clip.w, -1e-6);
    return vec3(clip.xy / w * 0.5 + 0.5, clip.w);
}

// z de cena (view space, negativo) no UV: opaco do vanilla ou, quando ali so
// tem ceu, o LOD do DH. Sem o DH o raymarch da agua do LOD nunca acha alvo,
// porque depthtex1 e ceu em toda a faixa do LOD. -1e8 = nenhuma geometria.
float ydr_water_ssr_scene_z(vec2 uv) {
    float d = texture2D(depthtex1, uv).r;
    // O opaco do vanilla esta sempre a frente do LOD (o LOD so preenche onde
    // nao existe chunk), entao so consulta o DH quando o pixel e ceu no vanilla.
    if (d < 0.999999) return ydr_water_reconstruct_view(uv, d).z;

    #ifdef DISTANT_HORIZONS
        float dd = texture2D(dhDepthTex1, uv).r;
        if (dd > 0.000001 && dd < 0.999999) {
            return -2.0 * dhNearPlane * dhFarPlane /
                (dhFarPlane + dhNearPlane - (2.0 * dd - 1.0) * (dhFarPlane - dhNearPlane));
        }
    #endif

    return -1e8;
}

vec4 ydr_water_ssr(vec2 uv, vec3 viewPos, vec3 viewNormal, vec3 skyFallback) {
    vec3 rayDir = normalize(reflect(normalize(viewPos), normalize(viewNormal)));
    if (rayDir.z >= -0.025) return vec4(skyFallback, 0.0);

    #ifdef DISTANT_HORIZONS
        float rayLength = clamp(abs(viewPos.z) * 0.55, 2.0, 256.0);
    #else
        float rayLength = clamp(abs(viewPos.z) * 0.42, 2.0, 42.0);
    #endif
    float stride = rayLength / float(YDREAM_WATER_SSR_STEPS);
    vec2 hitUV = uv;
    float hitT = 0.0;
    float hitSceneZ = -1e8;
    float prevT = 0.0;
    // Positive delta = ray stays in front of the scene. Crossing to <= 0 is
    // the actual surface intersection; the old abs(delta) tolerance accepted
    // points already well behind geometry, which duplicated edges (ghosting).
    float prevDelta = 1e8;
    bool found = false;

    for (int i = 0; i < YDREAM_WATER_SSR_STEPS; ++i) {
        float t = (float(i) + 0.5) * stride;
        vec3 samplePos = viewPos + rayDir * t;
        vec3 sampleProj = ydr_water_project_view(samplePos);
        if (sampleProj.z <= 0.0) break;
        vec2 sampleUV = sampleProj.xy;
        if (sampleUV.x < 0.002 || sampleUV.x > 0.998 || sampleUV.y < 0.002 || sampleUV.y > 0.998) break;

        float sceneZ = ydr_water_ssr_scene_z(sampleUV);
        if (sceneZ <= -1e7) {
            prevT = t;
            prevDelta = 1e8;
            continue;
        }
        float delta = samplePos.z - sceneZ;
        if (delta <= 0.0 && prevDelta > 0.0 && t > 0.8) {
            hitUV = sampleUV;
            hitT = t;
            hitSceneZ = sceneZ;

            // Refino binário entre o passo anterior (na frente) e este (atrás).
            float lo = prevT;
            float hi = t;
            for (int j = 0; j < 4; ++j) {
                float mid = (lo + hi) * 0.5;
                vec3 midPos = viewPos + rayDir * mid;
                vec3 midProj = ydr_water_project_view(midPos);
                if (midProj.z <= 0.0) break;
                vec2 midUV = midProj.xy;
                if (midUV.x < 0.002 || midUV.x > 0.998 || midUV.y < 0.002 || midUV.y > 0.998) break;
                float midZ = ydr_water_ssr_scene_z(midUV);
                if (midZ <= -1e7) {
                    lo = mid;
                    continue;
                }
                float midDelta = midPos.z - midZ;
                if (midDelta <= 0.0) {
                    hi = mid;
                    hitUV = midUV;
                    hitT = mid;
                    hitSceneZ = midZ;
                } else {
                    lo = mid;
                }
            }
            found = true;
            break;
        }
        prevT = t;
        prevDelta = delta;
    }

    if (!found || hitT <= 0.0) return vec4(skyFallback, 0.0);
    vec3 hitPos = viewPos + rayDir * hitT;
    float hitThickness = max(stride * 0.25, abs(hitPos.z) * 0.005);
    float hitDelta = hitPos.z - hitSceneZ;
    if (hitDelta > 0.0 || abs(hitDelta) > hitThickness) return vec4(skyFallback, 0.0);
    float hit = 1.0 - smoothstep(hitThickness * 0.45, hitThickness, abs(hitDelta));
    float edgeFade = smoothstep(0.0, 0.08,
        min(min(hitUV.x, 1.0 - hitUV.x), min(hitUV.y, 1.0 - hitUV.y)));
    hit *= edgeFade;
    if (hit < 0.001) return vec4(skyFallback, 0.0);
    vec3 sceneColor = texture2D(gaux1, hitUV).rgb;
    return vec4(sceneColor, hit);
}

#endif
