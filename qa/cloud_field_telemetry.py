#!/usr/bin/env python3
"""Field telemetry for volumetric clouds (static QA, no shader change).

Reproduces cloud_coverage.glsl + cloud_noise.glsl on the real noise texture and
reports raw / final umbral / cov / thickness distributions for the 10 daily
patterns, clear sky and rain, with default CLOUD_DENSITY / CLOUD_SPARSITY.
Run: python3 qa/cloud_field_telemetry.py [--json]
"""
import json
import math
import re
import sys
import numpy as np
from PIL import Image

TEX = 'shaders/textures/clouds_natural_512_R_8bit.png'
CONFIG = 'shaders/lib/config.glsl'


def read_defines():
    src = open(CONFIG, encoding='utf-8').read()
    def val(name):
        m = re.search(r'^#define\s+' + name + r'\s+([-+0-9.eE]+)', src, re.M)
        if not m:
            raise SystemExit('missing ' + name)
        return float(m.group(1))
    days = []
    for d in range(1, 11):
        days.append([val(f'CLOUD_DAY{d}_{p}') * 0.01
                     for p in ('DAWN', 'AFTERNOON', 'DUSK', 'NIGHT')])
    return {
        'density': val('CLOUD_DENSITY'),
        'sparsity': val('CLOUD_SPARSITY'),
        'pattern': val('CLOUD_PATTERN_SCALE'),
        'detail': val('CLOUD_DETAIL_STRENGTH'),
        'wind_var': val('CLOUD_WIND_VARIATION'),
        'days': np.array(days),
    }


def build_mips():
    img = np.asarray(Image.open(TEX).convert('L'), dtype=np.float32) / 255.0
    mips = [img]
    for _ in range(4):
        a = mips[-1]
        mips.append(0.25 * (a[0::2, 0::2] + a[1::2, 0::2] + a[0::2, 1::2] + a[1::2, 1::2]))
    return mips


MIPS = build_mips()


def sample_mip(tex, u, v):
    h, w = tex.shape
    x = np.mod(u, 1.0) * w - 0.5
    y = np.mod(v, 1.0) * h - 0.5
    x0 = np.floor(x).astype(np.int32)
    y0 = np.floor(y).astype(np.int32)
    fx = (x - x0).astype(np.float32)
    fy = (y - y0).astype(np.float32)
    x1 = (x0 + 1) % w
    y1 = (y0 + 1) % h
    x0 %= w
    y0 %= h
    return (tex[y0, x0] * (1 - fx) * (1 - fy) + tex[y0, x1] * fx * (1 - fy)
            + tex[y1, x0] * (1 - fx) * fy + tex[y1, x1] * fx * fy)


def sample(u, v, lod):
    l = int(math.floor(lod))
    f = lod - l
    a = sample_mip(MIPS[min(l, len(MIPS) - 1)], u, v)
    if f < 1e-6:
        return a
    b = sample_mip(MIPS[min(l + 1, len(MIPS) - 1)], u, v)
    return a * (1 - f) + b * f


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def cloud_threshold_from_coverage(cov):
    cov = np.clip(cov, 0.0, 1.0)
    out = np.empty_like(cov)
    m = cov < 0.25
    out[m] = np.interp(cov[m], [0, 0.25], [0.72, 0.585])
    m = (cov >= 0.25) & (cov < 0.50)
    out[m] = np.interp(cov[m], [0.25, 0.50], [0.585, 0.484])
    m = (cov >= 0.50) & (cov < 0.75)
    out[m] = np.interp(cov[m], [0.50, 0.75], [0.484, 0.415])
    m = cov >= 0.75
    out[m] = np.interp(cov[m], [0.75, 1.0], [0.415, 0.27])
    return out


def daily_coverage(cfg, day, day_frac):
    tgt = cfg['days'][day % 10]
    # mirrors cloud_pattern_coverage
    x, y, z, w = tgt
    if day_frac < 0.25:
        t = x + (y - x) * smoothstep(0, 0.25, day_frac)
    elif day_frac < 0.50:
        t = y + (z - y) * smoothstep(0.25, 0.50, day_frac)
    elif day_frac < 0.75:
        t = z + (w - z) * smoothstep(0.50, 0.75, day_frac)
    else:
        t = w + (x - w) * smoothstep(0.75, 1.0, day_frac)
    return np.clip(t / cfg['sparsity'], 0.0, 1.0)


def to_umbral(cfg, day, day_frac, rain):
    t = cloud_threshold_from_coverage(daily_coverage(cfg, day, day_frac))
    rain_close = rain ** 0.8 if rain > 0 else 0.0
    return t * (1 - rain_close) + 0.42 * rain_close


def upper_umbral(cfg, day, day_frac, rain, upper_sparsity=1.0):
    t = float(cloud_threshold_from_coverage(daily_coverage(cfg, day, day_frac)))
    # CLOUD_UPPER_SPARSITY default 1.0 -> no shift
    t += (upper_sparsity - 1.0) * 0.12
    rain_close = rain ** 0.8 if rain > 0 else 0.0
    t = t * (1 - rain_close) + 0.08 * rain_close
    return min(max(t, 0.08), 0.90)


def field_parts(x, z, cfg, time=0.0):
    noise_scale = 0.0002777777777777778 * cfg['pattern']
    wind_scale = noise_scale * 0.35
    wind_amp = 0.08 * cfg['wind_var']
    hi_factor = 0.0005555555555555556
    low_factor = 0.0000925925925925926
    qx, qz = x * wind_scale, z * wind_scale
    a = sample(qx + 0.37, qz + 0.71, 0) - 0.5
    b = sample(qx + 0.83, qz + 0.19, 0) - 0.5
    phase = time * 0.007 + a * 6.2831853
    wobble_x = np.sin(phase)
    wobble_z = np.cos(phase * 0.73 + b * 6.2831853)
    wx = ((a * 2.0 + wobble_x * 0.5) * wind_amp)
    wz = ((b * 2.0 + wobble_z * 0.5) * wind_amp)
    p1x = x * noise_scale + time * hi_factor + wx
    p1z = z * noise_scale + wx * 0.0 + wz
    # p1 = posXZ * scale + time*HI + warp  (warp vector adds to both x,z)
    p1x = x * noise_scale + time * hi_factor + wx
    p1z = z * noise_scale + time * hi_factor + wz
    # rotated detail octave: cloud_noise_uv(p) * (scale*1.7) + time*LOW*1.2 + warp
    ux = (x * 0.8 - z * 0.6) * (noise_scale * 1.7) + time * low_factor * 1.2 + wx
    uz = (x * 0.6 + z * 0.8) * (noise_scale * 1.7) + time * low_factor * 1.2 + wz
    return sample(p1x, p1z, 2.0), sample(ux, uz, 2.0)


def gen_weights(field, umbral, w12=(18, 48), w23=(40, 78), ceiling=0.78):
    u = np.clip(umbral, 0.0, 0.80)
    span = np.maximum(ceiling - u, 0.12)
    v = np.clip((field - u) / span, 0.0, 1.0) * 100.0
    s12 = smoothstep(w12[0], w12[1], v)
    s23 = smoothstep(w23[0], w23[1], v)
    w1, w2, w3 = 1 - s12, s12 * (1 - s23), s12 * s23
    keep = 1.0 - smoothstep(0.58, 0.72, u)
    return w1, w2 + w3 * (1 - keep), w3 * keep


def gen_selector(parts_x, parts_y, cfg):
    dw = 0.18 * cfg['detail'] * 0.4
    return parts_x * (1 - dw) + parts_y * dw


def gen_field(parts_x, parts_y, gen, cfg):
    dw = 0.18 * cfg['detail']
    if gen == 0:
        return parts_x * (1 - dw * 0.55) + parts_y * (dw * 0.55)
    if gen == 1:
        return parts_x * (1 - dw) + parts_y * dw
    w = min(max(dw * 1.35, 0.0), 1.0)
    return parts_x * (1 - w) + parts_y * w


def generator_column(raw, umbral, gen, rain, soft=False):
    edge = 0.14 if soft else (0.12 if gen == 0 else (0.11 if gen == 1 else 0.10))
    dead = 0.004 if soft else 0.008
    cov = smoothstep(umbral + dead, umbral + edge, raw)
    scale = 0.72 if gen == 0 else (0.84 if gen == 1 else 0.96)
    thickness = cov ** 1.5 * scale
    min_height = 0.12 * scale * smoothstep(0.0, 0.02, cov)
    thickness = np.maximum(thickness, min_height)
    rain_close = rain ** 0.8 if rain > 0 else 0.0
    rain_grow = rain_close * 0.75 * smoothstep(0.0, 0.08, cov)
    thickness = thickness * (1 - rain_grow) + 0.72 * rain_grow
    zero = cov <= 0.001
    thickness = np.clip(np.where(zero, 0.0, thickness), 0.0, 0.72)
    cov = np.where(zero, 0.0, cov)
    return cov, thickness


def evaluate_field(cfg, umbral, rain, grid_x, grid_z, time=0.0):
    bx, by = field_parts(grid_x, grid_z, cfg, time)
    field_mix = bx * (1 - 0.18 * cfg['detail']) + by * (0.18 * cfg['detail'])
    selector = gen_selector(bx, by, cfg)
    w1, w2, w3 = gen_weights(selector, umbral)
    c1, t1 = generator_column(gen_field(bx, by, 0, cfg), umbral, 0, rain)
    c2, t2 = generator_column(gen_field(bx, by, 1, cfg), umbral, 1, rain)
    c3, t3 = generator_column(gen_field(bx, by, 2, cfg), umbral, 2, rain)
    cov = w1 * c1 + w2 * c2 + w3 * c3
    thick = w1 * t1 + w2 * t2 + w3 * t3
    return field_mix, cov, thick, (w1, w2, w3), (c1, c2, c3)


def pct(a, ps=(0, 5, 25, 50, 75, 95, 100)):
    a = np.asarray(a)
    if a.size == 0:
        return {}
    return {str(p): float(np.percentile(a, p)) for p in ps}


def main():
    cfg = read_defines()
    as_json = '--json' in sys.argv
    n = 192
    span = 18000.0
    gx, gz = np.meshgrid(np.linspace(0, span, n, endpoint=False),
                         np.linspace(0, span, n, endpoint=False))
    rows = []
    for day in range(10):
        for name, frac in (('dawn', 0.0), ('afternoon', 0.25),
                           ('dusk', 0.50), ('night', 0.75)):
            for rain in (0.0, 1.0):
                umb = float(to_umbral(cfg, day, frac, rain))
                umb_final = min(max(umb - (cfg['density'] - 1.0) * 0.04, 0.05), 0.84)
                field, cov, thick, ws, cs = evaluate_field(cfg, umb_final, rain, gx, gz)
                valid = cov > 0.001
                low = valid & (cov >= 0.01) & (cov <= 0.25)
                rows.append({
                    'day': day + 1, 'period': name, 'rain': rain,
                    'umbral': umb, 'umbral_final': umb_final,
                    'raw': pct(field), 'cov': pct(cov),
                    'thickness_valid': pct(thick[valid]),
                    'valid_frac': float(valid.mean()),
                    'low_frac_of_valid': float(low.sum() / max(valid.sum(), 1)),
                    'low_frac_all': float(low.mean()),
                    'thin_frac_of_valid': float((valid & (thick < 0.05)).mean() / max(valid.mean(), 1)),
                    'min_thick_valid': float(thick[valid].min()) if valid.any() else 0.0,
                    'g3_dominant_frac': float((ws[2] > 0.5).mean()),
                    'mean_weights': [float(np.mean(w)) for w in ws],
                    'mean_gen_cov': [float(np.mean(c)) for c in cs],
                })
    if as_json:
        print(json.dumps({'config': {k: v for k, v in cfg.items() if k != 'days'},
                          'rows': rows}, indent=2))
        return
    print('CLOUD_DENSITY=%.2f CLOUD_SPARSITY=%.2f pattern=%.2f detail=%.2f wind=%.2f' %
          (cfg['density'], cfg['sparsity'], cfg['pattern'], cfg['detail'], cfg['wind_var']))
    print('day per  rain umbral  final  raw_p50 raw_p95 cov_p50 cov_p95 thick_p50 thick_min thick_p95 valid low%% thin%%  G1/G2/G3')
    for r in rows:
        print('%2d %-9s %.0f  %.3f %.3f  %.3f   %.3f   %.3f   %.3f   %.3f     %.3f   %.3f %4.1f %4.1f %4.1f  %.2f/%.2f/%.2f' % (
            r['day'], r['period'], r['rain'], r['umbral'], r['umbral_final'],
            r['raw']['50'], r['raw']['95'],
            r['cov']['50'], r['cov']['95'], r['thickness_valid'].get('50', 0),
            r['min_thick_valid'], r['thickness_valid'].get('95', 0), r['valid_frac'],
            r['low_frac_of_valid'] * 100, r['thin_frac_of_valid'] * 100,
            *r['mean_weights']))
    # aggregate the scenarios where cov is stuck in 0.01..0.25
    worst = sorted(rows, key=lambda r: r['low_frac_of_valid'], reverse=True)[:6]
    print('\nWorst low-coverage trap scenarios (cov stuck 0.01..0.25):')
    for r in worst:
        print(' day %d %s rain=%.0f: umbral_final=%.3f cov50=%.3f valid=%.1f%% low=%.1f%% thin=%.1f%%' % (
            r['day'], r['period'], r['rain'], r['umbral_final'], r['cov']['50'],
            r['valid_frac'] * 100, r['low_frac_of_valid'] * 100, r['thin_frac_of_valid'] * 100))


if __name__ == '__main__':
    main()
