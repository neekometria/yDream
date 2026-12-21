// End sky: one self-contained atmosphere for the dimension.
// The vanilla End sky quads are discarded in gbuffers_skybasic/skytextured,
// so this is the only sky drawn. All motion is slow (<< 3 Hz) and anchored to
// world directions. Tiers: 0-1 keep the gradient and a sparse star field;
// 2 adds the nebula; 3+ the full nebula/filaments; 4/5 extra samples.
#ifndef YD_END_SKY
#define YD_END_SKY

// Local 2-octave noise: end_sky is also included by terrain/fog TUs that do
// not pull in lib/sky.glsl (where fbm3 lives).
float ydEndFbm(vec3 point) {
    return ydNoise3(point) * 0.65 + ydNoise3(point * 2.03 + 7.1) * 0.35;
}

// Three-stop gradient: deep indigo zenith, blue-violet mid sky, cold horizon.
// Below the horizon the same horizon colour sinks into the abyss colour, so
// there is no hard seam when looking down from an island.
vec3 endSkyGradient(vec3 worldDir) {
    float up = clamp(worldDir.y, -1.0, 1.0);
    float above = max(up, 0.0);
    float below = max(-up, 0.0);

    vec3 upper = mix(END_SKY_HORIZON, END_SKY_MID, smoothstep(0.0, 0.34, above));
    upper = mix(upper, END_SKY_ZENITH, smoothstep(0.26, 1.0, above));
    vec3 lower = mix(END_SKY_HORIZON, END_SKY_VOID, smoothstep(0.0, 0.55, below));

    vec3 sky = mix(lower, upper, step(0.0, up));

    // Soft shore of light on both sides of the horizon, plus a far, dim
    // underglow that keeps the void from reading as a flat black plane.
    float horizonGlow = exp(-abs(up) * 8.5);
    float underGlow = exp(-below * 2.6) * (1.0 - step(0.0, up));
    sky += END_SKY_GLOW * ((horizonGlow + underGlow * 0.18) * 0.11 * END_HORIZON_GLOW);

    return sky * END_SKY_DEPTH;
}

// Contrato de paridade (M5): o ceu do End nasce aqui. O tint de altitude e o
// colapso abissal ficam em ydSkyFogColorAt, compartilhados com a nevoa.
vec3 ydSkyBase(vec3 worldDir) {
    return endSkyGradient(worldDir);
}

// Distant nebula: a tilted river of gas across the sky with warped filaments,
// dark dust lanes and two nested colour layers. Quality >=2 builds it from six
// noise lookups (Medium keeps the base and stars only at tier 0-1); it fades to
// zero before the horizon so it never fights the fog contract. No ray marching,
// no extra buffers.
vec3 endNebulaLayer(vec3 worldDir, float pixelAngle, float time, float domain) {
    #if END_NEBULA == 1 && YDREAM_QUALITY >= 2
        float above = worldDir.y;
        if (above <= 0.015) {
            return vec3(0.0);
        }

        float shore = smoothstep(0.015, 0.30, above);

        // A tilted great circle, so the river crosses the sky in depth.
        vec3 axis = normalize(vec3(0.38, 0.74, 0.55));
        float band = 1.0 - smoothstep(0.04, 0.42, abs(dot(worldDir, axis)));
        band *= band;

        // Slow drift; the domain warp makes edges curl into currents instead
        // of round clouds. One noise per axis, reused for both colour layers.
        vec3 drift = vec3(time * 0.0018, time * 0.0007, -time * 0.0012);
        vec3 q = worldDir * 3.1 + drift * 0.5;
        #if YDREAM_QUALITY >= 3
            vec3 p = worldDir * 2.45 + drift;
            vec3 warp = vec3(
                ydNoise3(p + vec3(1.7, 4.2, 9.1)),
                ydNoise3(p + vec3(8.3, 2.8, 5.6)),
                ydNoise3(p * 1.13 + vec3(4.1, 7.7, 1.3))
            ) - 0.5;
            q += warp * 0.62;
        #endif

        float cloud = ydNoise3(q + 3.7);
        float body = ydNoise3(q * 1.85 + 11.4);
        float field = cloud * 0.62 + body * 0.38;

        // Filaments are the bright folds where the field changes sharply.
        float fold = 1.0 - abs(body * 2.0 - 1.0);
        float filament = pow(clamp(fold, 0.0, 1.0), 3.5);
        float density = smoothstep(0.40, 0.78, field) * band;

        // Dark lane carved through the brightest part, like dust in front of gas.
        float lane = smoothstep(0.42, 0.68, body) * smoothstep(0.50, 0.82, cloud);
        density *= 1.0 - lane * 0.62;

        float near = smoothstep(0.50, 0.86, field) * band;
        vec3 color = mix(END_NEBULA_LOW, END_NEBULA_MID, smoothstep(0.25, 0.75, field));
        color = mix(color, END_NEBULA_HIGH, near * 0.72);
        color += END_NEBULA_HIGH * (filament * 0.20 * band);

        // A second, much fainter shroud opposite the river gives depth without
        // filling the sky. It costs one noise sample and is High+ only.
        float farHaze = 0.0;
        #if YDREAM_QUALITY >= 3
            float farBand = 1.0 - smoothstep(0.0, 0.62, abs(dot(worldDir, -axis)));
            farHaze = smoothstep(0.48, 0.80, ydNoise3(q * 0.62 - 5.3)) * farBand * farBand;
        #endif

        // Pixel-footprint fade keeps the far filaments from shimmering under TAA.
        float aa = clamp(pixelAngle * 140.0, 0.0, 1.0);
        float strength = END_NEBULA_STRENGTH * (0.82 + 0.18 * domain) * (1.0 - aa * 0.35);
        return (color * (density + filament * near * 0.35) * 0.20
            + END_NEBULA_LOW * (farHaze * 0.055)) * (shore * strength);
    #else
        return vec3(0.0);
    #endif
}

// Field of distant stars: two cube-like 3D grids (faint dust and rare bright
// stars), each cell holding at most one point source. Each star gets its own
// magnitude and temperature; the river band raises the density. Stars stay
// tiny, and the pixel-angle floor keeps them stable at any FOV.
vec3 endStarLayer(vec3 worldDir, float pixelAngle, float time) {
    #if END_STARS == 1
        float above = worldDir.y;
        if (above <= 0.005) {
            return vec3(0.0);
        }
        float shore = smoothstep(0.005, 0.20, above);

        vec3 axis = normalize(vec3(0.38, 0.74, 0.55));
        float band = 1.0 - smoothstep(0.0, 0.55, abs(dot(worldDir, axis)));

        float density = END_STAR_DENSITY;
        float brightness = END_STAR_BRIGHTNESS;

        // Faint field: many tiny stars.
        float fineScale = 122.0 / mix(0.75, 1.35, clamp(density, 0.0, 1.5));
        vec3 fineCoord = worldDir * fineScale;
        vec3 fineCell = floor(fineCoord);
        vec3 fineLocal = fract(fineCoord) - 0.5;
        float fineSeed = ydHash13(fineCell * 1.31 + 0.7);
        vec3 fineOffset = vec3(ydHash13(fineCell + 2.3), ydHash13(fineCell + 7.1), ydHash13(fineCell + 13.7)) - 0.5;
        float finePresence = 0.972 - band * 0.022 - (density - 1.0) * 0.018;
        float fineStar = step(finePresence, fineSeed) * (1.0 - smoothstep(0.0, max(0.055, pixelAngle * fineScale * 1.35), length(fineLocal - fineOffset * 0.64)));
        float fineMag = pow(ydHash13(fineCell + 19.1), 3.0);
        vec3 fineColor = mix(vec3(0.70, 0.82, 1.0), vec3(0.95, 0.95, 1.0), ydHash13(fineCell + 23.4));

        // Rare bright stars: larger soft core with a faint halo.
        float heroScale = 21.0;
        vec3 heroCoord = worldDir * heroScale;
        vec3 heroCell = floor(heroCoord);
        vec3 heroLocal = fract(heroCoord) - 0.5;
        float heroSeed = ydHash13(heroCell * 1.17 + 31.0);
        vec3 heroOffset = vec3(ydHash13(heroCell + 3.3), ydHash13(heroCell + 9.4), ydHash13(heroCell + 15.8)) - 0.5;
        float heroPresence = 0.86 - band * 0.07 - (density - 1.0) * 0.04;
        float heroDist = length(heroLocal - heroOffset * 0.60);
        float heroCore = 1.0 - smoothstep(0.0, max(0.040, pixelAngle * heroScale * 1.7), heroDist);
        float heroHalo = 1.0 - smoothstep(0.0, max(0.13, pixelAngle * heroScale * 4.5), heroDist);
        float heroStar = step(heroPresence, heroSeed) * (heroCore + heroHalo * heroHalo * 0.24);
        float heroMag = 0.45 + 0.55 * ydHash13(heroCell + 37.0);
        vec3 heroColor = mix(vec3(0.62, 0.84, 1.0), vec3(1.0, 0.88, 0.72), step(0.72, ydHash13(heroCell + 41.0)));

        // Very slow scintillation, disabled by reduce motion. Never a fast blink.
        float twinkle = 1.0;
        #if END_STAR_TWINKLE == 1
            twinkle = 1.0 + (ydSlowNoise(time * 0.11 + fineSeed * 19.0, 5.1) - 0.5) * 0.18 * (1.0 - float(ACCESS_REDUCE_MOTION));
        #endif

        vec3 stars = fineColor * (fineStar * (0.16 + fineMag * 0.85))
            + heroColor * (heroStar * heroMag * 1.15);
        return stars * (shore * (0.55 + 0.45 * band) * brightness * twinkle * 0.95);
    #else
        return vec3(0.0);
    #endif
}

// E3 magnetic veils: vertical curtains, denser near the eye's magnetic poles.
// Uses the shared directional noise; not the Overworld aurora geometry.
vec3 endVeilLayer(vec3 worldDir, float pixelAngle, float time, float domain) {
    #if END_AURORA == 1 && YDREAM_QUALITY >= 2
        float up = worldDir.y;
        float poleProx = abs(up);
        float horizonFade = smoothstep(0.02, 0.20, up) * (1.0 - smoothstep(0.72, 0.98, up) * 0.55);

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
        vec3 color = mix(END_VEIL_LOW, END_VEIL_HIGH, smoothstep(0.0, 0.85, up));
        float qScale = YDREAM_QUALITY >= 3 ? 1.0 : 0.55;
        float strength = mix(0.22, END_VEIL_STRENGTH, END_MOOD_STRENGTH) * END_AURORA_INTENSITY * qScale * (0.75 + 0.25 * domain);
        return color * (curtain * band * strength * 0.12);
    #else
        return vec3(0.0);
    #endif
}

// E4 rifts: sparse thin cellular contours with a subtle chromatic fringe.
// Slow pulse only; fades near the horizon and never crosses the eye.
vec3 endRiftLayer(vec3 worldDir, float pixelAngle, float time, float domain) {
    #if END_RIFTS == 1 && YDREAM_QUALITY >= 3
        float horizonFade = smoothstep(0.06, 0.34, worldDir.y);
        if (horizonFade <= 0.001) {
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
        vec3 color = mix(vec3(1.0), END_RIFT_COLOR, 0.65);

        float pulse = 1.0;
        #if END_RIFT_PULSE == 1
            pulse = mix(0.72 + 0.28 * ydSlowNoise(time * 0.045 + field * 4.0, 6.0), 1.0, float(ACCESS_REDUCE_MOTION));
        #endif

        float strength = mix(0.20, END_RIFT_STRENGTH, END_MOOD_STRENGTH) * END_RIFT_BRIGHTNESS * (0.80 + 0.20 * domain);
        return color * fringe * (lineCore * mask * horizonFade * pulse * strength * 0.24);
    #else
        return vec3(0.0);
    #endif
}

// E5 memory dust: faint point motes, lit by the Eye and denser inside its domain.
vec3 endDustLayer(vec3 worldDir, float pixelAngle, float time, float domain) {
    #if END_STAR_SILT == 1 && YDREAM_QUALITY >= 3
        float horizonFade = smoothstep(-0.02, 0.16, worldDir.y);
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
        vec3 color = mix(END_RIFT_COLOR, END_SKY_GLOW, 0.35);
        float strength = mix(0.16, END_SILT_STRENGTH, END_MOOD_STRENGTH) * (0.75 + 0.25 * domain);
        return color * (mote * presence * horizonFade * breath * strength * 0.38);
    #else
        return vec3(0.0);
    #endif
}

#endif
