




#ifndef YD_END_SKY
#define YD_END_SKY



float ydEndFbm(vec3 point) {
    return ydNoise3(point) * 0.65 + ydNoise3(point * 2.03 + 7.1) * 0.35;
}




vec3 endSkyGradient(vec3 worldDir) {
    float up = clamp(worldDir.y, -1.0, 1.0);
    float above = max(up, 0.0);
    float below = max(-up, 0.0);

    vec3 upper = mix(END_SKY_HORIZON, END_SKY_MID, smoothstep(0.0, 0.34, above));
    upper = mix(upper, END_SKY_ZENITH, smoothstep(0.26, 1.0, above));
    vec3 lower = mix(END_SKY_HORIZON, END_SKY_VOID, smoothstep(0.0, 0.55, below));

    vec3 sky = mix(lower, upper, step(0.0, up));



    float horizonGlow = exp(-abs(up) * 8.5);
    float underGlow = exp(-below * 2.6) * (1.0 - step(0.0, up));
    sky += END_SKY_GLOW * ((horizonGlow + underGlow * 0.18) * 0.11 * END_HORIZON_GLOW);

    return sky * END_SKY_DEPTH;
}



vec3 ydSkyBase(vec3 worldDir) {
    return endSkyGradient(worldDir);
}






vec3 endNebulaLayer(vec3 worldDir, float pixelAngle, float time, float domain) {
    #if END_NEBULA == 1 && YDREAM_QUALITY >= 2
        float above = worldDir.y;
        if (above <= 0.015) {
            return vec3(0.0);
        }

        float shore = smoothstep(0.015, 0.30, above);


        vec3 axis = normalize(vec3(0.38, 0.74, 0.55));
        float band = 1.0 - smoothstep(0.04, 0.42, abs(dot(worldDir, axis)));
        band *= band;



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


        float fold = 1.0 - abs(body * 2.0 - 1.0);
        float filament = pow(clamp(fold, 0.0, 1.0), 3.5);
        float density = smoothstep(0.40, 0.78, field) * band;


        float lane = smoothstep(0.42, 0.68, body) * smoothstep(0.50, 0.82, cloud);
        density *= 1.0 - lane * 0.62;

        float near = smoothstep(0.50, 0.86, field) * band;
        vec3 color = mix(END_NEBULA_LOW, END_NEBULA_MID, smoothstep(0.25, 0.75, field));
        color = mix(color, END_NEBULA_HIGH, near * 0.72);
        color += END_NEBULA_HIGH * (filament * 0.20 * band);



        float farHaze = 0.0;
        #if YDREAM_QUALITY >= 3
            float farBand = 1.0 - smoothstep(0.0, 0.62, abs(dot(worldDir, -axis)));
            farHaze = smoothstep(0.48, 0.80, ydNoise3(q * 0.62 - 5.3)) * farBand * farBand;
        #endif


        float aa = clamp(pixelAngle * 140.0, 0.0, 1.0);
        float strength = END_NEBULA_STRENGTH * (0.82 + 0.18 * domain) * (1.0 - aa * 0.35);
        return (color * (density + filament * near * 0.35) * 0.20
            + END_NEBULA_LOW * (farHaze * 0.055)) * (shore * strength);
    #else
        return vec3(0.0);
    #endif
}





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


        float fineScale = 112.0 * (0.86 + 0.22 * clamp(density, 0.0, 1.5));
        vec3 fineCoord = worldDir * fineScale;
        vec3 fineCell = floor(fineCoord);
        vec3 fineLocal = fract(fineCoord) - 0.5;
        float fineSeed = ydHash13(fineCell * 1.31 + 0.7);
        vec3 fineOffset = vec3(ydHash13(fineCell + 2.3), ydHash13(fineCell + 7.1), ydHash13(fineCell + 13.7)) - 0.5;
        float finePresence = 0.958 - band * 0.020 - (density - 1.0) * 0.026;
        float fineStar = step(finePresence, fineSeed) * (1.0 - smoothstep(0.0, max(0.055, pixelAngle * fineScale * 1.35), length(fineLocal - fineOffset * 0.64)));
        float fineMag = pow(ydHash13(fineCell + 19.1), 3.0);
        vec3 fineColor = mix(vec3(0.72, 0.80, 1.0), vec3(0.94, 0.90, 1.0), ydHash13(fineCell + 23.4));


        float heroScale = 21.0;
        vec3 heroCoord = worldDir * heroScale;
        vec3 heroCell = floor(heroCoord);
        vec3 heroLocal = fract(heroCoord) - 0.5;
        float heroSeed = ydHash13(heroCell * 1.17 + 31.0);
        vec3 heroOffset = vec3(ydHash13(heroCell + 3.3), ydHash13(heroCell + 9.4), ydHash13(heroCell + 15.8)) - 0.5;
        float heroPresence = 0.84 - band * 0.06 - (density - 1.0) * 0.045;
        float heroDist = length(heroLocal - heroOffset * 0.60);
        float heroCore = 1.0 - smoothstep(0.0, max(0.040, pixelAngle * heroScale * 1.7), heroDist);
        float heroHalo = 1.0 - smoothstep(0.0, max(0.13, pixelAngle * heroScale * 4.5), heroDist);
        float heroStar = step(heroPresence, heroSeed) * (heroCore + heroHalo * heroHalo * 0.24);
        float heroMag = 0.45 + 0.55 * ydHash13(heroCell + 37.0);
        vec3 heroColor = mix(vec3(0.66, 0.80, 1.0), vec3(1.0, 0.86, 0.98), step(0.72, ydHash13(heroCell + 41.0)));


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



vec3 endGalaxyRingLayer(vec3 worldDir, float pixelAngle, float time, out float holeMask) {
    holeMask = 0.0;
    #if END_GALAXY_RING == 1 && YDREAM_QUALITY >= 2
        vec3 holeDir = normalize(vec3(-0.42, 0.62, -0.66));
        float facing = dot(worldDir, holeDir);
        float gate = smoothstep(0.0, 0.20, facing);
        if (gate <= 0.001) {
            return vec3(0.0);
        }

        vec3 baseX = normalize(cross(holeDir, vec3(0.0, 1.0, 0.0)));
        vec3 baseY = cross(holeDir, baseX);
        vec2 plane = vec2(dot(worldDir, baseX), dot(worldDir, baseY));
        float radius = length(plane);
        float aa = max(pixelAngle * 2.4, 0.0022);

        float coreRadius = 0.105;
        float core = 1.0 - smoothstep(coreRadius - aa, coreRadius + aa, radius);
        holeMask = core * gate;

        float photonWidth = max(0.007, pixelAngle * 1.8);
        float photon = 1.0 - smoothstep(0.0, photonWidth, abs(radius - coreRadius * 1.07));
        float rim = (1.0 - smoothstep(coreRadius, coreRadius + 0.075, radius))
            * smoothstep(coreRadius * 0.94, coreRadius * 1.04, radius);
        vec3 photonColor = mix(vec3(0.72, 0.80, 1.0), END_SKY_GLOW, 0.45);

        float spin = time * (1.0 - float(ACCESS_REDUCE_MOTION));
        float tilt = 0.58;
        float ct = cos(tilt);
        float st = sin(tilt);
        vec2 ringPlane = vec2(ct * plane.x + st * plane.y, -st * plane.x + ct * plane.y);
        float ringRadius = length(vec2(ringPlane.x, ringPlane.y * 2.15));
        float ringBand = 1.0 - smoothstep(0.055, 0.16, abs(ringRadius - 0.235));
        float ringAngle = atan(ringPlane.y, ringPlane.x);
        vec3 swirlCoord = vec3(cos(ringAngle) * 2.2, sin(ringAngle) * 2.2, ringRadius * 9.0 + spin * 0.018);
        float swirl = ydNoise3(swirlCoord) * 0.65 + ydNoise3(swirlCoord * 2.1 + 4.7) * 0.35;
        float lanes = smoothstep(0.28, 0.78, swirl);
        float ringCore = 1.0 - smoothstep(0.0, 0.035 + aa, abs(ringRadius - 0.235));
        float ringFade = smoothstep(0.0, 0.16, facing);

        vec3 galaxyColor = mix(END_NEBULA_LOW, END_NEBULA_HIGH, smoothstep(0.25, 0.85, swirl));
        galaxyColor = mix(galaxyColor, vec3(0.84, 0.86, 1.0), ringCore * 0.45);
        vec3 galaxy = galaxyColor * ringBand * ringFade * (0.22 + lanes * 0.55);
        float pulse = mix(0.86 + 0.14 * ydSlowNoise(spin * 0.035, 4.2), 1.0, float(ACCESS_REDUCE_MOTION));
        float strength = END_GALAXY_RING_STRENGTH * pulse;
        vec3 singularity = photonColor * (photon * 0.72 + rim * 0.22) + galaxy * 0.78;
        return singularity * gate * strength;
    #else
        return vec3(0.0);
    #endif
}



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
