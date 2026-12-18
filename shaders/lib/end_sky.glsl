// End sky: one self-contained atmosphere around the Silent Eye.
// The vanilla End sky quads are discarded in gbuffers_skybasic/skytextured,
// so this is the only sky drawn. All motion is slow (<< 3 Hz), and the eye
// never follows the camera. Tiers: 0-1 have no veils/dust/rifts; 2 adds low
// veils; 3+ the full layers; 4/5 add extra detail samples.
#ifndef YD_END_SKY
#define YD_END_SKY

// Local 2-octave noise: end_sky is also included by terrain/fog TUs that do
// not pull in lib/sky.glsl (where fbm3 lives).
float ydEndFbm(vec3 point) {
    return ydNoise3(point) * 0.65 + ydNoise3(point * 2.03 + 7.1) * 0.35;
}

vec3 endSkyGradient(vec3 worldDir) {
    float up = clamp(worldDir.y, -1.0, 1.0);

    // Horizon colour at the bottom of the dome, sky colour straight up.
    float climb = pow(clamp(up, 0.0, 1.0), 0.65);
    vec3 sky = mix(END_SKY_HORIZON, END_SKY_ZENITH, climb);

    // Glow that hugs the horizon.
    float horizonGlow = exp(-abs(up) * 7.5);
    sky += END_SKY_GLOW * (horizonGlow * 0.10 * END_HORIZON_GLOW);

    // The void below the horizon is darker.
    float below = 1.0 - smoothstep(-0.35, 0.0, up);
    sky = mix(sky, sky * 0.35, below);

    return sky * END_SKY_DEPTH;
}

// Contrato de paridade (M5): o ceu do End nasce aqui. O tint de altitude e o
// colapso abissal ficam em ydSkyFogColorAt, compartilhados com a nevoa.
vec3 ydSkyBase(vec3 worldDir) {
    return endSkyGradient(worldDir);
}

vec3 endCoreLayer(vec3 worldDir, float pixelAngle, float time) {
    vec3 coreDir = normalize(END_CORE_DIR);
    float facing = dot(worldDir, coreDir);
    if (facing <= 0.0) {
        return vec3(0.0);
    }

    // Gnomonic projection onto the core's tangent plane. uv has length 1.0 at the limb.
    vec3 reference = abs(coreDir.y) > 0.94 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
    vec3 right = normalize(cross(reference, coreDir));
    vec3 up = normalize(cross(coreDir, right));
    vec2 plane = vec2(dot(worldDir, right), dot(worldDir, up)) / facing;
    vec2 uv = plane / max(tan(END_CORE_SIZE), 1.0e-4);
    float r = length(uv);
    float angle = atan(uv.y, uv.x);

    float aa = clamp(pixelAngle / max(END_CORE_SIZE, 1.0e-4) * 1.5, 0.0025, 0.35);
    float disc = 1.0 - smoothstep(1.0 - aa, 1.0 + aa, r);

    // Corona: inner rim plus a much wider, dimmer halo.
    float corona = exp(-max(r - 1.0, 0.0) * 4.2) * (1.0 - disc);
    float outerCorona = exp(-max(r - 1.0, 0.0) * 1.35) * (1.0 - disc);

    // Sphere normal across the disc, so the core reads as a ball, not a sticker.
    float z = sqrt(max(1.0 - r * r, 0.0));
    vec3 n = vec3(uv, z);
    float limb = mix(0.20, 1.0, pow(clamp(z, 0.0, 1.0), 0.42));

    // Slow convection cells on the surface. Low tiers keep the identity with
    // fewer noise samples.
    vec3 flow = n * 3.2 + vec3(0.0, time * 0.006, time * 0.004);
    #if YDREAM_QUALITY >= 3
        float cells = ydEndFbm(flow);
        float fine = ydNoise3(n * 8.0 - flow * 0.35 + 11.3);
    #else
        float cells = ydNoise3(flow);
        float fine = 0.5;
    #endif
    float heat = clamp(cells * 0.85 + fine * 0.35 + 0.05, 0.0, 1.0);

    vec3 surface = mix(END_CORE_DEEP, END_CORE_MID, smoothstep(0.20, 0.60, heat));
    surface = mix(surface, END_CORE_HOT, smoothstep(0.62, 0.95, heat));
    // Purple lines wrapping the core, bent by slow noise so they read as flow lines.
    float linePhase = (n.y + (ydNoise3(n * 2.2 + vec3(time * 0.004)) - 0.5) * 0.25) * END_CORE_LINE_COUNT * 3.14159265;
    float coreLines = pow(max(1.0 - abs(sin(linePhase)), 0.0), 10.0);
    surface = mix(surface, END_CORE_LINE_COLOR, clamp(coreLines * END_CORE_LINE_STRENGTH * 0.85, 0.0, 1.0));
    surface = mix(surface, END_CORE_RIM, pow(1.0 - clamp(z, 0.0, 1.0), 5.0) * 0.55);

    // E2 pupil: long, slow dilation. It is anchored to the disc, never to the camera.
    float pupilWave = ydSlowNoise(time * 0.0032, 4.0) * (1.0 - float(ACCESS_REDUCE_MOTION)) + 0.5 * float(ACCESS_REDUCE_MOTION);
    float pupilRadius = 0.22 * END_EYE_PUPIL * mix(0.70, 1.30, pupilWave);
    float pupilMask = 1.0 - smoothstep(pupilRadius * 0.78, max(pupilRadius * 1.12, pupilRadius * 0.78 + 0.0005), r);
    surface *= 1.0 - pupilMask * 0.80;

    // E2 prominences: soft arcs just outside the limb, no fast flicker.
    vec3 limbColor = vec3(0.0);
    #if END_EYE_PROMINENCES == 1
        float limbBand = exp(-abs(r - 1.03) * 13.0) * (1.0 - disc);
        float promNoise = ydEndFbm(vec3(cos(angle) * 2.8, sin(angle) * 2.8, time * 0.012));
        float prom = smoothstep(0.56, 0.86, promNoise) * limbBand;
        limbColor = END_CORE_RIM * (prom * 0.55 * END_CORE_INTENSITY);
    #endif

    // E2 optional accretion ring: a thin tilted band outside the corona.
    #if END_EYE_RING == 1
        float ringRadius = 1.62 + 0.10 * sin(angle * 2.0 + time * 0.004);
        float ring = exp(-pow((r - ringRadius) * 8.0, 2.0));
        ring *= 0.45 + 0.55 * smoothstep(0.2, 0.8, 0.5 + 0.5 * sin(angle * 3.0 - time * 0.006));
        limbColor += END_CORE_VEIN * (ring * 0.16 * END_CORE_INTENSITY);
    #endif

    // Slow pulse, disabled by reduce-motion. Kept small so it never flashes.
    float pulse = 1.0;
    #if END_EYE_PULSE == 1
        pulse += (0.5 - ydSlowNoise(time * 0.004, 7.7)) * 0.06 * (1.0 - float(ACCESS_REDUCE_MOTION));
    #endif

    // Clamp the lit surface so the disc stays readable and does not blow out bloom or exposure.
    vec3 lit = min(surface * limb * END_CORE_INTENSITY, vec3(END_CORE_RADIANCE_CAP));
    vec3 halo = END_CORE_RIM * ((corona * 0.22 + outerCorona * 0.075) * END_CORE_INTENSITY);
    return min((lit * disc + halo + limbColor) * pulse, vec3(END_CORE_RADIANCE_CAP));
}

// E3 magnetic veils: vertical curtains, denser near the eye's magnetic poles.
// Uses the shared directional noise; not the Overworld aurora geometry.
vec3 endVeilLayer(vec3 worldDir, float pixelAngle, float time, float domain) {
    #if END_AURORA == 1 && YDREAM_QUALITY >= 2
        float up = worldDir.y;
        float poleProx = abs(up);
        float eyeAngle = acos(clamp(dot(worldDir, normalize(END_CORE_DIR)), -1.0, 1.0));
        float eyeClear = smoothstep(0.10, 0.38, eyeAngle);
        float horizonFade = smoothstep(-0.02, 0.16, up) * (1.0 - smoothstep(0.72, 0.98, up) * 0.55);

        float speed = END_AURORA_SPEED;
        vec3 p = worldDir * vec3(4.1, 2.3, 4.1) + vec3(time * 0.009, time * 0.003, -time * 0.006) * speed;
        float n = ydEndFbm(p);
        #if YDREAM_QUALITY >= 4
            n = n * 0.72 + ydNoise3(p * 2.7 + 3.1) * 0.28;
        #endif

        float az = atan(worldDir.z, worldDir.x);
        float rayPhase = az * 9.0 + n * 3.4 + time * 0.006 * speed;
        float rays = 0.5 + 0.5 * sin(rayPhase);
        #if END_AURORA_RAYS == 1
            float rayMask = mix(0.45, 1.0, rays * rays);
        #else
            float rayMask = 1.0;
        #endif

        float aa = clamp(pixelAngle * 10.0, 0.012, 0.09);
        float curtain = smoothstep(0.44 - aa, 0.78 + aa, n) * rayMask;
        float band = horizonFade * (0.35 + 0.65 * smoothstep(0.10, 0.92, poleProx));
        vec3 color = mix(END_MOOD_VEIL_LOW, END_MOOD_VEIL_HIGH, smoothstep(0.0, 0.85, up));
        float qScale = YDREAM_QUALITY >= 3 ? 1.0 : 0.55;
        float strength = mix(0.28, END_MOOD_VEIL_STRENGTH, END_MOOD_STRENGTH) * END_AURORA_INTENSITY * qScale * (0.75 + 0.25 * domain);
        return color * (curtain * band * eyeClear * strength * 0.16);
    #else
        return vec3(0.0);
    #endif
}

// E4 rifts: sparse thin cellular contours with a subtle chromatic fringe.
// Slow pulse only; fades near the horizon and never crosses the eye.
vec3 endRiftLayer(vec3 worldDir, float pixelAngle, float time, float domain) {
    #if END_RIFTS == 1 && YDREAM_QUALITY >= 3
        float horizonFade = smoothstep(0.0, 0.28, worldDir.y);
        float eyeAngle = acos(clamp(dot(worldDir, normalize(END_CORE_DIR)), -1.0, 1.0));
        float eyeClear = smoothstep(0.16, 0.50, eyeAngle);
        if (horizonFade <= 0.001 || eyeClear <= 0.001) {
            return vec3(0.0);
        }

        vec3 q = worldDir * (6.5 * END_RIFT_DENSITY) + vec3(time * 0.0015, 0.0, time * 0.0010);
        float field = ydEndFbm(q);
        float mask = smoothstep(0.44, 0.72, ydEndFbm(q * 0.43 + 9.0));
        float width = 0.010 + clamp(pixelAngle * 2.2, 0.0, 0.025);
        float lineCore = 1.0 - smoothstep(0.0, width, abs(field - 0.5));
        // Channel offsets in field space read as a thin chromatic fringe without extra samples.
        float fringeR = 1.0 - smoothstep(0.0, width, abs(field - 0.468));
        float fringeB = 1.0 - smoothstep(0.0, width, abs(field - 0.532));
        vec3 fringe = vec3(fringeR, lineCore, fringeB);
        vec3 color = mix(vec3(1.0), END_MOOD_RIFT_COLOR, 0.65);

        float pulse = 1.0;
        #if END_RIFT_PULSE == 1
            pulse = mix(0.72 + 0.28 * ydSlowNoise(time * 0.045 + field * 4.0, 6.0), 1.0, float(ACCESS_REDUCE_MOTION));
        #endif

        float strength = mix(0.20, END_MOOD_RIFT_STRENGTH, END_MOOD_STRENGTH) * END_RIFT_BRIGHTNESS * (0.80 + 0.20 * domain);
        return color * fringe * (lineCore * mask * horizonFade * eyeClear * pulse * strength * 0.28);
    #else
        return vec3(0.0);
    #endif
}

// E5 memory dust: faint point motes, lit by the Eye and denser inside its domain.
vec3 endDustLayer(vec3 worldDir, float pixelAngle, float time, float domain) {
    #if END_STAR_SILT == 1 && YDREAM_QUALITY >= 3
        float horizonFade = smoothstep(-0.05, 0.12, worldDir.y);
        if (horizonFade <= 0.001) {
            return vec3(0.0);
        }
        float speed = 1.0;
        vec3 coord = worldDir * (74.0 / max(END_STAR_SILT_DENSITY, 0.25))
            + vec3(time * 0.004, -time * 0.002, time * 0.003) * speed;
        vec3 cell = floor(coord);
        vec3 local = fract(coord) - 0.5;
        float seed = ydHash13(cell);
        float radius = max(0.045, pixelAngle * 38.0);
        float mote = 1.0 - smoothstep(0.0, radius, length(local));
        float presence = smoothstep(0.955, 0.998, seed);
        float breath = 0.75 + 0.25 * ydSlowNoise(time * 0.035 + seed * 21.0, 3.1) * (1.0 - float(ACCESS_REDUCE_MOTION));
        float eyeAngle = acos(clamp(dot(worldDir, normalize(END_CORE_DIR)), -1.0, 1.0));
        float eyeClear = smoothstep(0.06, 0.24, eyeAngle);
        vec3 color = mix(END_MOOD_RIFT_COLOR, END_SKY_GLOW, 0.35);
        float strength = mix(0.30, END_MOOD_SILT_STRENGTH, END_MOOD_STRENGTH) * (0.75 + 0.25 * domain);
        return color * (mote * presence * horizonFade * eyeClear * breath * strength * 0.45);
    #else
        return vec3(0.0);
    #endif
}

#endif
