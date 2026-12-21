#include "/lib/config.glsl"
const bool colortex1MipmapEnabled = true;

#ifdef THE_END
    #include "/lib/color_utils_end.glsl"
#elif defined NETHER
    #include "/lib/color_utils_nether.glsl"
#else
    #include "/lib/color_utils.glsl"
#endif

uniform sampler2D colortex1;
// Ainda usado por lib/volumetric_light.glsl no modo GODRAYS=1.
uniform sampler2D depthtex1;
uniform float far;
uniform float near;
uniform float blindness;
uniform float rainStrength;
uniform sampler2D depthtex0;
uniform mat4 gbufferProjection;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferModelViewInverse;
uniform float pixelSizeX;
uniform float pixelSizeY;
uniform int isEyeInWater;
uniform ivec2 eyeBrightnessSmooth;

#if MC_VERSION >= 11900
    uniform float darknessFactor;
#endif

#if defined NETHER
 uniform float frameTimeCounter;
#endif
#if defined NETHER_EMBERS_ACTIVE || defined NETHER_ASH_ACTIVE || defined NETHER_SOUL_WISPS_ACTIVE
 uniform sampler2D noisetex;
#endif

#if (VOL_LIGHT == 1 || VOL_LIGHT == 2) && !defined NETHER
    uniform float frameTimeCounter;
#endif

#if VOL_LIGHT == 1 && !defined NETHER
    uniform vec3 sunPosition;
    uniform vec3 moonPosition;
    uniform float dayNightMix;
    uniform mat4 gbufferModelView;
    uniform float volumetricDayMixer;
#endif

#if VOL_LIGHT == 2 && defined SHADOW_CASTING && !defined NETHER
    uniform float dayNightMix;
    uniform mat4 gbufferModelView;
    uniform float volumetricDayMixer;
    uniform vec3 shadowLightPosition;
    uniform mat4 shadowModelView;
    uniform mat4 shadowProjection;
    uniform sampler2DShadow shadowtex1;

    #if defined COLORED_GODRAYS || defined SCREENSHOT_MODE
        uniform sampler2DShadow shadowtex0;
        uniform sampler2D shadowcolor0;
    #endif
#endif

varying vec2 texcoord;
varying vec3 directLightColor;

#if VOL_LIGHT == 1 && !defined NETHER
    varying vec3 volumetricLightColor;
    varying vec2 lightpos;
    varying vec3 astroLightPos;
#endif

#if VOL_LIGHT == 2 && defined SHADOW_CASTING && !defined NETHER
    varying vec3 volumetricLightColor;
#endif

#if (VOL_LIGHT == 1 && !defined NETHER) || (VOL_LIGHT == 2 && defined SHADOW_CASTING && !defined NETHER)
    varying mat4 modeli_times_projectioni;
#endif

// Sempre declarado: os macros getAltitudeRain()/getTerrainRain() usam
// cameraPosition também fora de UNDERWATER_FX (ex.: composite raiz com
// UNKNOWN_DIM). Sem isto o shader falha com "undefined variable".
uniform vec3 cameraPosition;

#include "/lib/basic_utils.glsl"
#include "/lib/depth.glsl"

// ——— Dependências do overhaul subaquático (yDream v0.6)
// Declarações condicionais: este TU já declara sunPosition/dayNightMix em
// outros guards (VOL_LIGHT, YDREAM_CLOUD_PASS); aqui só declaramos o que
// falta, caso a caso, para não duplicar.
#if defined UNDERWATER_FX && VOL_LIGHT != 1
    // moonPosition nunca é declarado fora do ramo VOL_LIGHT == 1.
    uniform vec3 moonPosition;
    #if !defined YDREAM_CLOUD_PASS
        uniform vec3 sunPosition;
    #endif
    #if (VOL_LIGHT == 2 && !defined SHADOW_CASTING) || (!defined YDREAM_CLOUD_PASS && VOL_LIGHT != 2)
        uniform float dayNightMix;
    #endif
#endif
#if defined UNDERWATER_FX
    // Embers (Nether) e VOL_LIGHT são os únicos outros usuários destes
    // uniforms; UNDERWATER_FX exclui o Nether, sobra só o VOL_LIGHT.
    uniform sampler2D noisetex;
    uniform float aspectRatioInverse;
    #if VOL_LIGHT != 1 && VOL_LIGHT != 2
        uniform float frameTimeCounter;
    #endif
#endif
#if defined UNDERWATER_FX && YDREAM_VOXEL_LIGHT > 0
    // Mesmo padrão do final_fragment: TU declara antes do include.
    uniform int frameCounter;
    uniform vec3 ydCameraPosition;
    #include "/lib/voxel_field.glsl"
#endif

#ifdef DISTANT_HORIZONS
    uniform sampler2D dhDepthTex0;
    uniform float dhNearPlane;
    uniform float dhFarPlane;
#endif

#include "/lib/water_color.glsl"
#include "/lib/water_body.glsl"

#if defined DISTANT_HORIZONS && DH_OCCLUDE_SUN_EFFECTS == 1
    float dh_sun_clear_tap(vec2 uv) {
        // dhDepthTex0: no composite deste Iris dhDepthTex1 pode chegar 0.0 sem binding.
        float d = texture2DLod(dhDepthTex0, uv, 0.0).r;
        return (d > 0.000001 && d < 0.999999) ? 0.0 : 1.0;
    }

    float dh_sun_clear(vec2 uv) {
        // Submerso o LOD é véu puro (transmitância nula). Deixá-lo abrir buraco
        // nos godrays desenhava a silhueta do DH como região sem luz.
        if (isEyeInWater == 1) return 1.0;
        vec2 c = clamp(uv, vec2(0.001), vec2(0.999));
        // Geometria vanilla na frente: o LOD atras dela nao oculta nada (ela
        // mesma oculta, pelo shadow map e pelo depth). Sem isto a silhueta do
        // DH virava um recorte escuro no godray/brilho sobre a superficie
        // vanilla - o "plano do DH" aparecendo atras do terreno.
        if (texture2DLod(depthtex1, c, 0.0).r < 0.999999) return 1.0;
        float clear = dh_sun_clear_tap(c);
        clear += dh_sun_clear_tap(clamp(c + vec2(0.012, 0.0), 0.0, 1.0));
        clear += dh_sun_clear_tap(clamp(c - vec2(0.012, 0.0), 0.0, 1.0));
        clear += dh_sun_clear_tap(clamp(c + vec2(0.0, 0.012), 0.0, 1.0));
        clear += dh_sun_clear_tap(clamp(c - vec2(0.0, 0.012), 0.0, 1.0));
        return clear * 0.2;
    }
#endif

#if (VOL_LIGHT == 1 || VOL_LIGHT == 2) && !defined NETHER
    float glimmerHash(vec2 p) {
        return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
    }

    float glimmerNoise(vec2 p) {
        vec2 i = floor(p);
        vec2 f = fract(p);
        vec2 u = f * f * (3.0 - 2.0 * f);
        float a = glimmerHash(i);
        float b = glimmerHash(i + vec2(1.0, 0.0));
        float c = glimmerHash(i + vec2(0.0, 1.0));
        float d = glimmerHash(i + vec2(1.0, 1.0));
        return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
    }
#endif

#ifdef BLOOM
    #include "/lib/luma.glsl"
#endif

#if (VOL_LIGHT == 1 || VOL_LIGHT == 2) && !defined NETHER
    #include "/lib/dither.glsl"
    #include "/lib/volumetric_light.glsl"
#endif

#if defined YDREAM_CLOUD_PASS
    // Nuvens compostas aqui, DEPOIS da água (gbuffers_water e dh_water rodam
    // após o deferred, e apagavam as nuvens compostas no deferred).
    varying float umbral;
    varying vec3 cloudColor;
    varying vec3 darkCloudColor;
    uniform sampler2D gaux2;
    uniform int worldTime;
    uniform int worldDay;
    #include "/lib/dither.glsl"
    #include "/lib/volumetric_clouds.glsl"
    #if !(VOL_LIGHT == 1 && !defined NETHER)
        uniform vec3 sunPosition;
    #endif
    #if !((VOL_LIGHT == 1 || VOL_LIGHT == 2) && !defined NETHER)
        uniform float dayNightMix;
    #endif
    #if AA_TYPE > 0
        uniform vec2 taaOffset;
    #endif
#endif

float ydr_water_scene_distance(vec2 uv) {
    // depthtex0 inclui os translúcidos; depthtex1 não. Entidades jogador são
    // renderizadas no estágio translúcido (skin usa RenderType translúcido),
    // então só existem em depthtex0. Medindo com depthtex1 o jogador recebia a
    // distância do que está ATRÁS dele (ou céu) e virava névoa pura — quanto
    // mais fundo, mais invisível. Para a superfície d'água as duas dão o mesmo
    // caminho submerso, então a janela de Snell não muda.
    float depth = texture2DLod(depthtex0, uv, 0.0).r;
    if (depth >= 0.999999) return 1e9;
    return max(gbufferProjection[3][2] /
        (gbufferProjection[2][2] + 2.0 * depth - 1.0), 0.0);
}

float ydr_water_dh_scene_distance(vec2 uv) {
    #ifdef DISTANT_HORIZONS
        // Usa dhDepthTex0: neste Iris, dhDepthTex1 no composite pode chegar
        // sem binding (zero), mas dhDepthTex0 funciona para o terreno DH.
        float dhDepth = texture2DLod(dhDepthTex0, uv, 0.0).r;
        // Depth zero sem binding e depth um de céu não representam geometria.
        if (dhDepth > 0.000001 && dhDepth < 0.999999) {
            float distance = 2.0 * dhNearPlane * dhFarPlane /
                (dhFarPlane + dhNearPlane - (2.0 * dhDepth - 1.0) *
                (dhFarPlane - dhNearPlane));
            if (distance > 0.5) return distance;
        }
    #endif
    return 1e9;
}

// Retorna a superfície opaca mais próxima entre terreno normal e DH.
float ydr_underwater_opaque_distance(vec2 uv) {
    return min(ydr_water_scene_distance(uv), ydr_water_dh_scene_distance(uv));
}

// B-01: banda de transição da linha d'água. Enquanto a superfície está
// visível acima do olho (translúcida: depthtex0 < depthtex1), a distância
// vertical até ela mede o quão submerso o olho está; o meio usa isso para
// entrar/sair suave em vez de trocar em um frame.
// shortcut: 3 taps acima do centro; olhar reto para baixo (superfície fora
// da tela) mantém o meio cheio — trocar por redução em downsample se incomodar.
float ydr_waterline_band(vec2 uv) {
    float above = 1e9;
    for (int i = 1; i <= 3; i++) {
        vec2 tap = vec2(uv.x, min(uv.y + 0.08 * float(i), 0.999));
        float surfaceDepth = texture2DLod(depthtex0, tap, 0.0).r;
        float opaqueDepth = texture2DLod(depthtex1, tap, 0.0).r;
        if (surfaceDepth >= 0.999999 || surfaceDepth >= opaqueDepth - 1e-5) continue;

        vec4 viewPos = gbufferProjectionInverse * vec4(tap * 2.0 - 1.0, surfaceDepth * 2.0 - 1.0, 1.0);
        vec3 worldRel = mat3(gbufferModelViewInverse) * (viewPos.xyz / viewPos.w);
        if (worldRel.y > -0.15) above = min(above, max(worldRel.y, 0.0));
    }
    return smoothstep(0.0, 0.8, above);
}

void main() {
    float cloudCoverage = 0.0;
    float cloudDistance = 0.0;
    vec2 sceneUV = texcoord;
    #if defined NETHER
        // N2 Miragem Termica: desloca somente a cena opaca perto de lava,
        // nunca ceu/UI. Reduce motion desliga; amplitude default e baixa.
        if (NETHER_HEAT_SHIMMER == 1 && YDREAM_QUALITY >= 2 && ACCESS_REDUCE_MOTION == 0) {
            float shimmerDepth = texture2DLod(depthtex0, texcoord, 0.0).r;
            if (shimmerDepth < 0.9999) {
                vec3 shimmerLod = texture2DLod(colortex1, texcoord, 4.0).rgb;
                float shimmerWarm = max(shimmerLod.r - max(shimmerLod.g, shimmerLod.b), 0.0);
                float shimmerMask = smoothstep(0.06, 0.32, shimmerWarm);
                shimmerMask *= 1.0 - smoothstep(40.0, 84.0, cameraPosition.y);
                if (shimmerMask > 0.001) {
                    float shimmerT = frameTimeCounter * 1.15;
                    vec2 shimmerCell = texcoord * vec2(44.0, 28.0) + vec2(shimmerT * 0.7, -shimmerT * 0.5);
                    float shimmerN = ydNoise3(vec3(shimmerCell, shimmerT * 0.35));
                    vec2 shimmerOffset = vec2(
                        ydNoise3(vec3(shimmerCell + vec2(3.7, 1.3), shimmerT * 0.35)),
                        ydNoise3(vec3(shimmerCell + vec2(8.1, 4.9), shimmerT * 0.35))
                    ) - 0.5;
                    float shimmerAmp = 0.009 * NETHER_HEAT_SHIMMER_STRENGTH * (1.0 - float(ACCESS_REDUCE_MOTION));
                    sceneUV = clamp(texcoord + shimmerOffset * (shimmerMask * shimmerAmp), vec2(0.001), vec2(0.999));
                }
            }
        }
    #endif
    vec4 blockColor = texture2DLod(colortex1, sceneUV, 0.0);

    #if defined YDREAM_CLOUD_PASS
    if (isEyeInWater == 0) {
        #if AA_TYPE > 0
            float cloudDither = shiftedSemiblue(gl_FragCoord.xy);
        #else
            float cloudDither = semiblue(gl_FragCoord.xy);
        #endif
        vec2 sampleNdc = texcoord * 2.0 - 1.0;
        #if AA_TYPE > 0
            sampleNdc -= taaOffset;
        #endif

        vec4 farPlaneClipPos = gbufferModelViewInverse * gbufferProjectionInverse * vec4(sampleNdc, 1.0, 1.0);
        vec3 cloudEyeDirection = normalize(farPlaneClipPos.xyz);

        // Distancia ate a superficie visivel (céu = ilimitada), igual ao
        // bloqueio que o deferred fazia: terreno DH na frente corta a nuvem.
        float sceneDist = 1e9;
        float sceneDepthRaw = texture2DLod(depthtex0, texcoord, 0.0).r;
        if (sceneDepthRaw < 0.9999) {
            vec4 scenePos = gbufferProjectionInverse * vec4(sampleNdc, sceneDepthRaw * 2.0 - 1.0, 1.0);
            sceneDist = length(scenePos.xyz / scenePos.w);
        }
        #ifdef DISTANT_HORIZONS
            float dhCloudDepth = texture2DLod(dhDepthTex0, texcoord, 0.0).r;
            if (dhCloudDepth > 0.000001 && dhCloudDepth < 0.999999) {
                float dhCloudDist = 2.0 * dhNearPlane * dhFarPlane /
                    (dhFarPlane + dhNearPlane - (2.0 * dhCloudDepth - 1.0) * (dhFarPlane - dhNearPlane));
                sceneDist = min(sceneDist, dhCloudDist);
            }
        #endif

        #ifdef THE_END
            float cloudBright = dot(cloudEyeDirection, normalize(END_LIGHT_DIR));
            cloudBright = clamp((cloudBright * 2.0) - 1.0, 0.0, 1.0);
            cloudBright *= cloudBright * cloudBright * cloudBright;
        #else
            float cloudBright = dot(cloudEyeDirection, normalize((gbufferModelViewInverse * vec4(sunPosition, 0.0)).xyz));
            cloudBright = clamp(cloudBright * cloudBright * cloudBright, 0.0, 1.0);
        #endif

        #ifndef THE_END
            // A luz direta troca de sol para lua na transicao do crepusculo.
            // O signo antigo (step em dayNightMix) invertia a direcao de uma
            // vez e o normalize passava por zero; agora a direcao roda pelo
            // zênite no meio da transicao, sem salto nem ruido por pixel.
            vec3 cloudSunDir = normalize((gbufferModelViewInverse * vec4(sunPosition, 0.0)).xyz);
            float cloudTwilightPhase = clamp(dayNightMix, 0.0, 1.0);
            vec3 cloudLightRaw = cloudSunDir * (cloudTwilightPhase * 2.0 - 1.0)
                + vec3(0.0, 0.30 * sin(3.14159265359 * cloudTwilightPhase), 0.0);
            vec3 cloudLightDir = normalize(cloudLightRaw + vec3(0.0, 1e-4, 0.0));

            float atmosphereFade = 1.0;
            #if defined ATMOSPHERE_LAYER
                float atmosphereAltitude = max(cameraPosition.y, 0.0);
                float atmosphereLayer = smoothstep(float(ATMOSPHERE_START), float(ATMOSPHERE_END), atmosphereAltitude);
                atmosphereLayer = pow(atmosphereLayer, max(ATMOSPHERE_DENSITY, 0.001));
                atmosphereFade = mix(1.0, 0.05, atmosphereLayer);
            #endif

            #if !defined NORTHSTAR_CLOUDS_OFF
                float northstarCloudUmbral = umbral;
                #if defined NORTHSTAR_MARS
                    northstarCloudUmbral = max(umbral, 0.84 - 0.34 * clamp(NORTHSTAR_MARS_CLOUD_DENSITY, 0.05, 0.50));
                #endif
                blockColor.rgb = get_cloud(cloudEyeDirection, blockColor.rgb, cloudBright, cloudDither, cameraPosition, CLOUD_STEPS_AVG, northstarCloudUmbral, cloudColor, darkCloudColor, cloudLightDir, sceneDist, atmosphereFade, cloudCoverage, cloudDistance);
            #endif
        #endif
    }
    #endif

    float d = texture2DLod(depthtex0, texcoord, 0).r;
    float linearDepth = ld(d);
    if (isEyeInWater == 1) {
        float underwaterDistance = ydr_underwater_opaque_distance(texcoord);
        if (underwaterDistance >= 1e8) underwaterDistance = far;
        linearDepth = clamp(underwaterDistance / max(far, 1e-4), 0.0, 1.0);
    }
    vec2 eyeBrightSmoothFloat = vec2(eyeBrightnessSmooth);
    float screen_distance = linearDepth * far * 0.5;

    if(isEyeInWater == 1) {
        vec3 uwMediumBase = blockColor.rgb;
        float uwWaterline = ydr_waterline_band(texcoord);
        // Escurecimento realista: quanto mais fundo (e mais longo o caminho
        // de vista dentro da agua), menos luz sobra. 0.045~0.05 por bloco e
        // da ordem do coeficiente de absorcao da luz solar na agua real.
        float uwVertDepth = max(62.0 - cameraPosition.y, 0.0);

        #ifdef UNDERWATER_FX
            float measuredDistance = ydr_underwater_opaque_distance(texcoord);
            bool uwTargetValid = measuredDistance < 1e8;
            float uwDistance = uwTargetValid ? measuredDistance : far;

            // A profundidade DH não deve ser limitada ao far do terreno normal:
            // isso encurtava o raio e fazia a fog desaparecer no LOD distante.
            vec2 uwNdc0 = texcoord * 2.0 - 1.0;
            vec3 uwFarView0 = (gbufferProjectionInverse * vec4(uwNdc0, 1.0, 1.0)).xyz;
            vec3 uwViewRay = normalize(uwFarView0);
            vec3 uwDir = normalize(mat3(gbufferModelViewInverse) * uwViewRay);
            float uwRayDistance = ydr_water_view_to_ray_distance(uwDistance, uwViewRay);
            vec3 uwWorld = cameraPosition + uwDir * uwRayDistance;

            // Alvo de geometria acima da linha d'agua continua sendo visto
            // ATRAVES da coluna d'agua: cortar o caminho na superficie deixava
            // o LOD do DH (e a terra fora d'agua) quase sem fog d'agua, visivel
            // como silhueta crua. Só o ceu (sem alvo) termina na superficie,
            // preservando a janela de Snell e os godrays.
            float uwWaterPath = uwTargetValid ? uwRayDistance :
                ydr_water_submerged_path(uwRayDistance, uwDir, cameraPosition.y, 62.0);

            vec3 underwaterFog = ydr_water_column_fog_radiance(
                directLightColor,
                eyeBrightSmoothFloat.y * 0.004166666666666667,
                cameraPosition.y
            );
            vec3 uwTrans = ydr_water_column_transmittance(uwWaterPath);
            vec3 uwTransEff = ydr_water_effective_transmittance(uwWaterPath);
            blockColor.rgb = blockColor.rgb * uwTransEff +
                underwaterFog * (vec3(1.0) - uwTransEff);

            vec3 uwRadiance = vec3(0.0);
            #if YDREAM_VOXEL_LIGHT > 0 && YDREAM_QUALITY >= 2
            if (uwTargetValid && uwWorld.y <= 62.5) {
                // Amostra pelo lado do AR da superfície: o filtro trilinear do
                // campo mistura as células de dentro da parede e fazia a luz
                // vazar para fora nas quinas/arestas.
                vec3 uwGlowWorld = uwWorld - uwDir * 0.6;
                vec3 uwVoxelPos = vlfVoxelPosition(uwGlowWorld - cameraPosition);
                if (all(greaterThanEqual(uwVoxelPos, vec3(0.0))) &&
                        all(lessThan(uwVoxelPos, vec3(VLF_VOLUME_SIZE)))) {
                    uwRadiance = max(vlfSampleFiltered(uwVoxelPos), vec3(0.0));
                }
            }
            #endif

            // ——— A transição rasa/profunda depende da profundidade da câmera:
            // abaixo de UNDERWATER_DEEP_THRESHOLD aplica-se o escurecimento extra.
            // A luz voxel local protege os pontos iluminados desse escurecimento.
            float uwDeepExtra = exp(-max(uwVertDepth - UNDERWATER_DEEP_THRESHOLD, 0.0) * 0.11 * UNDERWATER_DARKNESS);
            float uwLocalLight = 0.0;
            #if YDREAM_VOXEL_LIGHT > 0 && YDREAM_QUALITY >= 2
                uwLocalLight = smoothstep(0.04, 0.35, clamp(vlfPeak(uwRadiance), 0.0, 1.0));
            #endif
            blockColor.rgb *= mix(uwDeepExtra, 1.0, uwLocalLight);

            #if defined YDREAM_UW_CAUSTICS || YDREAM_VOXEL_LIGHT > 0
            if (uwTargetValid) {
                // Só efeitos sobre alvos de fato submersos: caustics e glow de
                // luz colorida não existem no trecho aéreo do raio.
                if (uwWorld.y <= 62.5) {

                #if defined YDREAM_UW_CAUSTICS
                // Caustics em alvo vanilla só em geometria opaca (evita projeta-las
                // na propria superficie da agua vista de baixo). Alvo DH segue valendo.
                bool uwCausticOpaque = false;
                #ifdef DISTANT_HORIZONS
                    uwCausticOpaque = ydr_water_dh_scene_distance(texcoord) < ydr_water_scene_distance(texcoord);
                #endif
                if (!uwCausticOpaque) {
                    float uwCausticD0 = texture2DLod(depthtex0, texcoord, 0.0).r;
                    float uwCausticD1 = texture2DLod(depthtex1, texcoord, 0.0).r;
                    uwCausticOpaque = uwCausticD1 < 0.999999 && uwCausticD0 >= uwCausticD1 - 1e-5;
                }
                if (uwCausticOpaque) {
                // Caustics são luz refletida NO alvo: precisam atravessar a
                // mesma coluna que a fog. Somadas depois do véu (como antes)
                // revelavam o leito/LOD distante — só aparecia "aonde tem luz".
                vec2 causticUV = uwWorld.xz * 0.42;
                float causticT = frameTimeCounter * 0.55;
                float causticA = texture2D(noisetex, causticUV + vec2(causticT * 0.16, causticT * 0.11)).g;
                float causticB = texture2D(noisetex, causticUV * 1.37 - vec2(causticT * 0.12, causticT * 0.08)).g;
                float causticPattern = pow(clamp(causticA * causticB * 2.4 - 0.35, 0.0, 1.0), 1.6);

                vec3 uwAstro = normalize(mat3(gbufferModelViewInverse) *
                    mix(moonPosition, sunPosition, step(0.5, dayNightMix)));
                float causticSun = smoothstep(-0.05, 0.20, dot(uwAstro, vec3(0.0, 1.0, 0.0)))
                    * (1.0 - rainStrength)
                    // Cavernas não recebem luz solar: brilho do céu no olho.
                    * clamp(eyeBrightSmoothFloat.x * 0.004166666666666667, 0.0, 1.0);
                // Caustics morrem com a profundidade (a luz não chega lá).
                float causticDepthFade = exp(-uwVertDepth * 0.07);
                blockColor.rgb += directLightColor * (causticPattern * causticSun *
                    causticDepthFade * WATER_CAUSTICS * 0.55) * uwTransEff;
                }
                #endif

                #if YDREAM_VOXEL_LIGHT > 0 && YDREAM_QUALITY >= 2
                // ——— Luz colorida (voxel) perfurando o véu ———
                // A fog escurece tudo por igual; aqui a radiancia do campo
                // voxel é re-adicionada com atenuação muito mais suave, para
                // tochas/lanternas/glowstone continuarem visíveis (e
                // coloridas) no meio do abismo escuro.
                float uwPeak = clamp(vlfPeak(uwRadiance), 0.0, 1.0);
                if (uwPeak > 0.003) {
                        // Iluminação local não pode depender só de (1 - trans):
                        // perto da fonte a fog remove pouca energia e o glow
                        // desaparecia justamente onde a luz deveria ser mais forte.
                        // Mantém uma parcela local e aumenta suavemente com a
                        // distância submersa, sem recolorir o fundo inteiro.
                        float uwFogLuma = dot(uwTrans, vec3(0.2126, 0.7152, 0.0722));
                        float uwScatter = mix(0.24, 0.58, 1.0 - uwFogLuma);
                        vec3 uwGlow = uwRadiance * COLORED_LIGHT_STRENGTH * uwScatter;
                        // A luz do emissor chega atenuada pela mesma coluna que a
                        // fog. Sem isso o glow era somado cru e o vazamento do
                        // campo voxel (que sobra nas silhuetas) aparecia como
                        // fios de luz nas paredes vistas de longe.
                        uwGlow *= uwTransEff;
                        // Teto escalar (preserva o matiz): a contribuição local
                        // clareia o material sem estourar os três canais em branco.
                        float uwGlowPeak = max(max(uwGlow.r, uwGlow.g), uwGlow.b);
                        blockColor.rgb += uwGlow * min(1.0, 0.42 / max(uwGlowPeak, 0.0001));
                    }
                #endif
            }
            }
            #endif

            #if defined YDREAM_UW_SNOW
            // ——— "Neve marinha": partículas suspensas à deriva ———
            // Dão volume à coluna d'água e vendem a distância mesmo sem
            // geometria por perto (a fog sozinha fica chapada).
            {
                vec2 snowUV = vec2(texcoord.x * aspectRatioInverse, texcoord.y);
                float snowT = frameTimeCounter;
                vec2 snowDriftA = snowUV * 42.0 + vec2(sin(snowT * 0.5) * 0.35, snowT * 0.055);
                vec2 snowDriftB = snowUV * 71.0 + vec2(snowT * 0.017, snowT * 0.083);
                float snowA = texture2D(noisetex, snowDriftA).r;
                float snowB = texture2D(noisetex, snowDriftB).g;
                float snowDots = smoothstep(0.955, 0.985, snowA) + smoothstep(0.968, 0.992, snowB);
                // Partículas longe somem no véu; perto brilham mais.
                float snowFade = exp(-uwDistance * 0.012) * (0.30 + 0.70 * (1.0 - uwDeepExtra * 0.45));
                vec3 snowTint = mix(underwaterFogColor(directLightColor,
                    eyeBrightSmoothFloat.y * 0.004166666666666667), vec3(0.72, 0.86, 1.0), 0.45);
                blockColor.rgb += snowTint * (snowDots * snowFade * UNDERWATER_SNOW * 0.5);
            }
            #endif
        #else
            float waterAbsorption = clamp(1.0 - pow(1.001 - linearDepth, UNDERWATER_FOG_DENSITY + (4.0 * WATER_ABSORPTION)), 0.0, 1.0);
            vec3 underwaterFog = underwaterFogColor(directLightColor, eyeBrightSmoothFloat.y * 0.004166666666666667);

            underwaterFog *= exp(-uwVertDepth * 0.045 * UNDERWATER_DARKNESS);

            blockColor.rgb *= underwaterTransmission(waterAbsorption * 0.9);
            blockColor.rgb = mix(blockColor.rgb, underwaterFog, waterAbsorption);
        #endif

        // B-01: perto da superfície o meio entra/sai gradualmente em vez de
        // trocar em um frame.
        blockColor.rgb = mix(uwMediumBase, blockColor.rgb, uwWaterline);

        #if YDREAM_UW_DEBUG > 0
            if (YDREAM_UW_DEBUG == 1) {
                // 1: verde = o jogo reporta "olhos na agua" (barco/freecam mascaram)
                blockColor.rgb = vec3(0.0, 1.0, 0.0);
            } else if (YDREAM_UW_DEBUG == 2) {
                // 2: profundidade vertical abaixo da superficie (fator de escurecimento)
                blockColor.rgb = vec3(0.0, 1.0, 0.0) * exp(-uwVertDepth * 0.05);
            } else if (YDREAM_UW_DEBUG == 3) {
                // 3: distancia da fog (composite) — o caminho ate o fundo/LOD
                blockColor.rgb = vec3(0.0, 1.0, 0.0) * exp(-linearDepth * far * 0.05);
            } else if (YDREAM_UW_DEBUG == 4) {
                // 4: validade do depth do DH no composite (dhDepthTex0) —
                // 0.0 significa sampler sem binding (Iris ignora) = INVALIDO
                #ifdef DISTANT_HORIZONS
                    float dhDepth = texture2DLod(dhDepthTex0, texcoord, 0.0).r;
                    blockColor.rgb = dhDepth > 0.000001 && dhDepth < 0.999999 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
                #else
                    blockColor.rgb = vec3(1.0, 1.0, 0.0);
                #endif
            } else if (YDREAM_UW_DEBUG == 5) {
                // 5: fogAmount aplicado (extincao)
                float uwExtinction = (0.035 + 0.014 * UNDERWATER_FOG_DENSITY) * max(UNDERWATER_DARKNESS, 0.5);
                blockColor.rgb = vec3(0.0, 1.0, 0.0) * (1.0 - exp(-linearDepth * far * uwExtinction));
            } else if (YDREAM_UW_DEBUG == 6) {
                // 6: profundidade vertical x distancia da fog (composite)
                blockColor.rgb = vec3(0.0, 1.0, 0.0) * exp(-uwVertDepth * 0.05) * exp(-linearDepth * far * 0.05);
            } else if (YDREAM_UW_DEBUG == 7) {
                // 7: profundidade vertical x fogAmount (composite)
                float uwExtinction = (0.035 + 0.014 * UNDERWATER_FOG_DENSITY) * max(UNDERWATER_DARKNESS, 0.5);
                blockColor.rgb = vec3(0.0, 1.0, 0.0) * exp(-uwVertDepth * 0.05) * (1.0 - exp(-linearDepth * far * uwExtinction));
            } else if (YDREAM_UW_DEBUG == 8) {
                // 8: verde PURO apos o fog — se o LOD aparece POR CIMA deste
                // verde, ele esta sendo composto DEPOIS do composite; se o
                // verde cobre tudo, a ordem esta correta e o problema era/
                // era a distancia medida.
                blockColor.rgb = vec3(0.0, 1.0, 0.0);
            }
        #endif

    } else if(isEyeInWater == 2) {
        blockColor = mix(blockColor, vec4(1.0, .1, 0.0, 1.0), clamp(sqrt(linearDepth * far * 0.125), 0.0, 1.0));
    }

 #if defined NETHER_EMBERS_ACTIVE || defined NETHER_ASH_ACTIVE || defined NETHER_SOUL_WISPS_ACTIVE
if(isEyeInWater != 2 && d < 0.9999) {
    float netherPixelAngle = 2.0 * pixelSizeY * gbufferProjectionInverse[1].y;
    vec4 netherFarClip = gbufferModelViewInverse * gbufferProjectionInverse * vec4(texcoord * 2.0 - 1.0, 1.0, 1.0);
    vec3 netherWorldDir = normalize(netherFarClip.xyz);
    vec3 netherWind = ydNetherWind(frameTimeCounter);
    float netherBreath = ydNetherBreath(frameTimeCounter);
    float netherSurfaceDistance = linearDepth * far;

    #ifdef NETHER_EMBERS_ACTIVE
    // N3 proxima: faiscas grandes e rapidas. O piso de raio por pixel angle
    // impede cintilacao sob TAA/FXAA; o gate de profundidade mata o popping
    // quando um bloco chega a um palmo da camera.
    vec3 netherNear = ydNetherParticleLayer(netherWorldDir, netherWind, frameTimeCounter, 14.0, 0.42, 0.055, netherPixelAngle);
    float nearSpark = step(0.955, netherNear.g) * netherNear.r;
    float nearOcclusion = smoothstep(1.0, 4.0, netherSurfaceDistance);
    vec3 nearColor = mix(vec3(1.0, 0.30, 0.04), vec3(1.0, 0.72, 0.28), netherNear.g);
    blockColor.rgb += nearColor * (nearSpark * 1.1 * nearOcclusion * netherBreath * NETHER_EMBERS_AMOUNT);
    #endif

    #ifdef NETHER_ASH_ACTIVE
    // N3 media: cinzas escuras, lentas, que puxam o contraste para baixo sem
    // virar tela cinza. Ficam atras de qualquer superficie a menos de ~4 blocos.
    vec3 netherMid = ydNetherParticleLayer(netherWorldDir, netherWind, frameTimeCounter, 26.0, 0.055, 0.16, netherPixelAngle);
    float ash = smoothstep(0.90, 0.98, netherMid.g) * netherMid.r;
    float midOcclusion = smoothstep(3.0, 8.0, netherSurfaceDistance);
    vec3 ashVeil = vec3(0.055, 0.045, 0.048) + NETHER_GLOW_COLOR * 0.006;
    blockColor.rgb = mix(blockColor.rgb, ashVeil, ash * midOcclusion * NETHER_ASH_DENSITY * 0.22 * netherBreath);
    #endif

    #ifdef NETHER_SOUL_WISPS_ACTIVE
    // N5: a mascara azul vem so do emissivo ja renderizado (mip 5), sem
    // deteccao de bioma. A luz colorida local tambem ja esta no composite.
    vec3 soulNeighborhood = texture2DLod(colortex1, texcoord, 5.0).rgb;
    float soulBlue = clamp((soulNeighborhood.b - max(soulNeighborhood.r, soulNeighborhood.g)) * 2.5, 0.0, 1.0);
    float soulBright = smoothstep(0.18, 0.70, dot(soulNeighborhood.rgb, vec3(0.2126, 0.7152, 0.0722)));
    float soulSignal = soulBlue * soulBright;
    blockColor.rgb += ydNetherSoulWisps(netherWorldDir, frameTimeCounter, soulSignal, netherPixelAngle);
    #endif
}
#endif

    #if MC_VERSION >= 11900
        if((blindness > .01 || darknessFactor > .01) && linearDepth > 0.9) {
            blockColor.rgb = vec3(0.0);
        }
    #else
        if(blindness > .01 && linearDepth > 0.999) {
            blockColor.rgb = vec3(0.0);
        }
    #endif

    #if (VOL_LIGHT == 1 && !defined NETHER) || (VOL_LIGHT == 2 && defined SHADOW_CASTING && !defined NETHER)
        #if AA_TYPE > 0
           float dither = shiftedDither17(gl_FragCoord.xy);
        #else
            float dither = rDither(gl_FragCoord.xy);
        #endif
    #endif

    #if VOL_LIGHT == 1 && !defined NETHER
        #if defined THE_END
            float volumetricLight = 0.1;
            if(d > 0.9999) {
                volumetricLight = 0.5;
            }
        #else
            float volumetricLight = ssGodrays(dither);
        #endif

        #if defined DISTANT_HORIZONS && DH_OCCLUDE_SUN_EFFECTS == 1
            vec4 astroClip = gbufferProjection * vec4(astroLightPos, 0.0);
            float astroFront = step(0.001, astroClip.w);
            vec2 astroUV = astroClip.xy / max(astroClip.w, 0.001) * 0.5 + 0.5;
            float sunOnScreen = astroFront *
                step(0.0, astroUV.x) * step(astroUV.x, 1.0) *
                step(0.0, astroUV.y) * step(astroUV.y, 1.0);
            volumetricLight *= mix(1.0, dh_sun_clear(astroUV), sunOnScreen);
        #endif

        vec4 centerFarPlanePos = modeli_times_projectioni * (vec4(0.5, 0.5, 1.0, 1.0) * 2.0 - 1.0);
        vec3 centerEyeDirection = normalize(centerFarPlanePos.xyz);

        vec4 farPlaneClipPos = modeli_times_projectioni * (vec4(texcoord, 1.0, 1.0) * 2.0 - 1.0);
        vec3 eyeDirection = normalize(farPlaneClipPos.xyz);

        #if defined THE_END
            vec3 auxVector =
                normalize((gbufferModelViewInverse * gbufferModelView * vec4(normalize(END_LIGHT_DIR), 0.0)).xyz);
            float volumetricIntensity =
                clamp(dot(centerEyeDirection, auxVector), 0.0, 1.0);
            volumetricIntensity *= clamp(dot(eyeDirection, auxVector), 0.0, 1.0);
            volumetricIntensity *= 0.666;
            blockColor.rgb += (volumetricLightColor * volumetricLight * volumetricIntensity * 2.0);
        #else
            vec3 auxVector =
                normalize((gbufferModelViewInverse * vec4(astroLightPos, 0.0)).xyz);
            float volumetricIntensity =
                clamp(dot(centerEyeDirection, auxVector), 0.0, 1.0);
            volumetricIntensity *= dot(eyeDirection, auxVector);
            volumetricIntensity =
                pow(clamp(volumetricIntensity, 0.0, 1.0), volumetricDayMixer) * 0.5 * abs(dayNightMix * 2.0 - 1.0);

            float underwaterBeams = float(isEyeInWater == 1);
            vec3 beamTint = mix(vec3(1.0), normalize(WATER_COLOR + 0.0001), underwaterBeams);

            float waterGlimmer = 1.0;
            if (underwaterBeams > 0.5) {
                vec2 glimmerUvA = eyeDirection.xy * 1.4 + vec2(frameTimeCounter * 0.09, frameTimeCounter * 0.06);
                vec2 glimmerUvB = eyeDirection.xy * 2.1 - vec2(frameTimeCounter * 0.05, frameTimeCounter * 0.11);
                float glimmerA = glimmerNoise(glimmerUvA);
                float glimmerB = glimmerNoise(glimmerUvB);
                waterGlimmer = 0.82 + 0.32 * (glimmerA * 0.6 + glimmerB * 0.4);
            }

            blockColor.rgb += volumetricLightColor * beamTint * volumetricLight * volumetricIntensity * waterGlimmer *
                (GODRAY_STRENGTH * STYLE_GODRAY_MULT * mix(1.0 - getAltitudeRain(), 1.55, underwaterBeams));
        #endif
    #endif

    #if VOL_LIGHT == 2 && defined SHADOW_CASTING && !defined NETHER
        #if defined THE_END
            bool godrayActive = isEyeInWater != 1;
        #else
            bool godrayActive = sunElevation > -0.06;
        #endif

        #if !defined THE_END
            if (isEyeInWater == 0 && (getAltitudeRain() > 0.98 || abs(dayNightMix * 2.0 - 1.0) < 0.02)) {
                godrayActive = false;
            }
        #endif

        vec3 volumetricLight = vec3(0.0);
        if (godrayActive) {
            volumetricLight = get_volumetric_scatter(dither, screen_distance, modeli_times_projectioni);
        }

        vec4 farPlaneClipPos = modeli_times_projectioni * (vec4(texcoord, 1.0, 1.0) * 2.0 - 1.0);
        vec3 eyeDirection = normalize(farPlaneClipPos.xyz);

        #if defined THE_END
            float endIntensity = dot(eyeDirection, normalize((gbufferModelViewInverse * gbufferModelView * vec4(normalize(END_LIGHT_DIR), 0.0)).xyz));
            endIntensity = squarePow(clamp((endIntensity + .666667) * 0.6, 0.0, 1.0)) * 0.5;
            blockColor.rgb += volumetricLightColor * volumetricLight * (endIntensity * 2.0);
        #else
            float underwaterBeams = float(isEyeInWater == 1);
            float lobeExponent = mix((2.0 + volumetricDayMixer) * GODRAY_SHARPNESS, 1.5, underwaterBeams);
            float lightCos = dot(eyeDirection, normalize((gbufferModelViewInverse * vec4(shadowLightPosition, 0.0)).xyz));
            float forwardLobe = pow(clamp(lightCos, 0.0, 1.0), lobeExponent);
            float scatterPhase = mix(mix(0.16 * GODRAY_SPREAD, 1.0, forwardLobe), mix(0.30, 1.0, forwardLobe), underwaterBeams);
            float rayDistance = linearDepth * far;

            float scatterAmount = mix(
                mix(1.0 - exp(-rayDistance * (0.0065 * GODRAY_BUILDUP)), 0.30, step(0.9999, d)),
                1.0 - exp(-rayDistance * (0.05 + UNDERWATER_FOG_DENSITY * 0.012)),
                underwaterBeams
            );
            float goldenHour = (1.0 - smoothstep(0.05, 0.45, sunElevation)) * step(0.0, sunElevation);
            vec3 beamTint = mix(vec3(1.0), normalize(WATER_COLOR + 0.0001), underwaterBeams);
            beamTint *= mix(mix(vec3(1.0, 0.97, 0.90), vec3(1.0, 0.80, 0.55), clamp(goldenHour * GODRAY_WARMTH, 0.0, 1.0)), vec3(1.0), underwaterBeams);
            float scatterStrength = GODRAY_STRENGTH * STYLE_GODRAY_MULT *
                mix(mix(0.56, 0.40, goldenHour) * (1.0 + 0.9 * goldenHour) * (1.0 - getAltitudeRain()), 1.6, underwaterBeams) *
                abs(dayNightMix * 2.0 - 1.0);

            float waterGlimmer = 1.0;
            if (underwaterBeams > 0.5) {
                vec2 glimmerUvA = eyeDirection.xy * 1.4 + vec2(frameTimeCounter * 0.09, frameTimeCounter * 0.06);
                vec2 glimmerUvB = eyeDirection.xy * 2.1 - vec2(frameTimeCounter * 0.05, frameTimeCounter * 0.11);
                float glimmerA = glimmerNoise(glimmerUvA);
                float glimmerB = glimmerNoise(glimmerUvB);
                waterGlimmer = 0.82 + 0.32 * (glimmerA * 0.6 + glimmerB * 0.4);
            }

            #if defined DISTANT_HORIZONS && DH_OCCLUDE_SUN_EFFECTS == 1
                vec3 sunWorldDir = normalize((gbufferModelViewInverse * vec4(shadowLightPosition, 0.0)).xyz);
                vec3 sunViewDir = mat3(gbufferModelView) * sunWorldDir;
                vec4 lightClip = gbufferProjection * vec4(sunViewDir, 0.0);
                float sunFront = step(0.001, lightClip.w);
                vec2 sunUV = lightClip.xy / max(lightClip.w, 0.001) * 0.5 + 0.5;
                float sunOnScreen = sunFront *
                    step(0.0, sunUV.x) * step(sunUV.x, 1.0) *
                    step(0.0, sunUV.y) * step(sunUV.y, 1.0);
                float sunDhClear = mix(1.0, dh_sun_clear(sunUV), sunOnScreen);
            #else
                float sunDhClear = 1.0;
            #endif

            blockColor.rgb += volumetricLightColor * beamTint * volumetricLight * waterGlimmer * sunDhClear *
                (scatterPhase * scatterAmount * scatterStrength);
        #endif
    #endif

    #ifdef BLOOM
        if(isEyeInWater == 3) {
            blockColor.rgb =
                mix(blockColor.rgb, vec3(0.7, 0.8, 1.0) / YDREAM_EXPOSURE, clamp(screen_distance, 0.0, 1.0));
        }
    #else
        if(isEyeInWater == 3) {
            blockColor.rgb =
                mix(blockColor.rgb, vec3(0.85, 0.9, 0.6), clamp(screen_distance, 0.0, 1.0));
        }
    #endif

    #ifdef BLOOM
        vec3 bloomSource = min(blockColor.rgb * YDREAM_EXPOSURE, vec3(8.0));
        float bloomPeak = max(max(bloomSource.r, bloomSource.g), bloomSource.b);
        float bloomMeasure = max(luma(bloomSource), bloomPeak * 0.62);
        float bloomSkyLift = step(0.9999, d) * 0.15;
        #if defined THE_END || defined NETHER
            float bloomDay = 0.0;
        #else
            float bloomDay = skyDayAmount();
        #endif
        float bloomHand = 1.0 - step(0.56, d);
        float bloomDayLift = bloomDay * (1.0 - step(0.9999, d)) * (0.45 * BLOOM_DAY_SUPPRESSION);
        float bloomLift = bloomSkyLift + bloomDayLift;
        float bloomWeight = smoothstep(BLOOM_THRESHOLD - 0.22 + bloomLift, BLOOM_THRESHOLD + 0.45 + bloomLift, bloomMeasure);
        bloomWeight *= (1.0 - bloomHand * 0.9 * bloomDay) * mix(1.0, max(1.0 - 0.3 * BLOOM_DAY_SUPPRESSION, 0.25), bloomDay * (1.0 - step(0.9999, d)));
        #if !defined THE_END && !defined NETHER
            float bloomTwilight = 1.0 - smoothstep(0.0, 0.40, abs(sunElevation));
            bloomWeight *= 1.0 - step(0.9999, d) * 0.45 * bloomTwilight;
        #endif

        blockColor = clamp(blockColor, vec4(0.0), vec4(vec3(50.0), 1.0));
        /* RENDERTARGETS: 0,1,6 */
        float bloomCap = mix(3.4, 0.8 + 1.6 * SUN_BLOOM, step(0.9999, d));
        vec3 bloomOut = min(blockColor.rgb, vec3(bloomCap));
        bloomOut /= 1.0 + max(max(bloomOut.r, bloomOut.g), bloomOut.b) * 0.16;
        gl_FragData[0] = vec4(bloomOut * (bloomWeight * 0.62), 1.0);
        gl_FragData[1] = blockColor;
        // g,b = hit distance normalized by CLOUD_REPROJECT_RANGE split in two
        // 8-bit channels (hi/lo), read by the TAA reprojection so cloud pixels
        // move with the real cloud depth even when the buffer quantizes to 8 bits.
        cloudDistance = clamp(cloudDistance / CLOUD_REPROJECT_RANGE, 0.0, 1.0) * 255.0;
        float cloudDistHi = floor(cloudDistance) / 255.0;
        float cloudDistLo = cloudDistance - floor(cloudDistance);
        gl_FragData[2] = vec4(cloudCoverage, cloudDistHi, cloudDistLo, 1.0);
    #else
        blockColor = clamp(blockColor, vec4(0.0), vec4(vec3(50.0), 1.0));
        /* RENDERTARGETS: 1,6 */
        gl_FragData[0] = blockColor;
        cloudDistance = clamp(cloudDistance / CLOUD_REPROJECT_RANGE, 0.0, 1.0) * 255.0;
        float cloudDistHi = floor(cloudDistance) / 255.0;
        float cloudDistLo = cloudDistance - floor(cloudDistance);
        gl_FragData[1] = vec4(cloudCoverage, cloudDistHi, cloudDistLo, 1.0);
    #endif
}