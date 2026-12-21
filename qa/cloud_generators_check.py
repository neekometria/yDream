#!/usr/bin/env python3
"""Static self-check for the three cloud generators: blend invariants + lang parity."""
import glob

def smoothstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3.0 - 2.0 * t)

def weights(v, umbral=0.42):
    span = max(0.78 - min(max(umbral, 0.0), 0.80), 0.12)
    u = min(max(umbral, 0.0), 0.80)
    v = min(max((v - u) / span, 0.0), 1.0) * 100.0
    s12 = smoothstep(18.0, 48.0, v)
    s23 = smoothstep(40.0, 78.0, v)
    w1, w2, w3 = 1.0 - s12, s12 * (1.0 - s23), s12 * s23
    keep = 1.0 - smoothstep(0.58, 0.72, u)
    return (w1, w2 + w3 * (1.0 - keep), w3 * keep)

for umbral in (0.0, 0.08, 0.42, 0.72, 0.90):
    for i in range(1001):
        v = i / 1000.0
        w = weights(v, umbral)
        assert abs(sum(w) - 1.0) < 1e-9, (v, umbral)
        assert all(-1e-9 <= x <= 1.0 + 1e-9 for x in w), (v, w)
        if i == 0: assert w[0] == 1.0 and w[1] == 0.0 and w[2] == 0.0, (v, umbral, w)
        if i == 1000:
            if umbral < 0.58: assert w == (0.0, 0.0, 1.0), (v, umbral, w)
            elif umbral >= 0.72: assert w[2] == 0.0, (v, umbral, w)

langs = {}
for fn in sorted(glob.glob('shaders/lang/*.lang')):
    d = {}
    for line in open(fn, encoding='utf-8'):
        line = line.rstrip('\n')
        if '=' in line and not line.startswith('#'):
            k, val = line.split('=', 1)
            assert k not in d, (fn, k)
            d[k] = val
    langs[fn] = d
base = langs['shaders/lang/en_US.lang']
for fn, d in langs.items():
    assert set(d) == set(base), (fn, sorted(set(base) - set(d))[:5], sorted(set(d) - set(base))[:5])

# Static distance/LOD checks: every density/coverage consumer routes through the
# generator blend, and the field LOD (2.0) is unchanged from the old cloud_column.
noise = open('shaders/lib/cloud_noise.glsl', encoding='utf-8').read()
for name in ('cloud_layer_density', 'cloud_coverage_at', 'cloud_density_at'):
    assert name + '(' in noise, name
assert 'cloud_generator_weights(cloud_generator_selector(parts), umbral)' in noise
assert 'cloud_field_parts(p.xz, 2.0)' in noise
assert 'cloud_field_parts(p, 2.0)' in noise
assert 'cloud_column(' not in noise and 'cloud_field_raw' not in noise
# All layers (including the upper deck) share the same generator density path.
assert 'bool upper, bool useErosion' not in noise
vol = open('shaders/lib/volumetric_clouds.glsl', encoding='utf-8').read()
assert vol.count('cloud_layer_density(') == 6  # 2 main march + 2 light + 2 upper shadow taps
shadow = open('shaders/lib/cloud_shadow.glsl', encoding='utf-8').read()
assert 'cloud_coverage_at(' in shadow
cov = open('shaders/lib/cloud_coverage.glsl', encoding='utf-8').read()
assert 'float cloud_umbral_with_density(' in cov
# Density must not push umbral out of the useful range anymore; it scales
# extinction instead, and shadow/water/sky share the same threshold helper.
assert 'umbral / CLOUD_DENSITY' not in vol and 'cloud_upper_umbral() / CLOUD_DENSITY' not in shadow
assert vol.count('cloud_umbral_with_density(') >= 2
assert shadow.count('cloud_umbral_with_density(') >= 2
assert 'CLOUD_DECK_DENSITY * CLOUD_DENSITY' in vol
# Shallow-ray and upper-deck caps keep their fade so the clipped end is not a band.
assert 'CLOUD_STEP_POW' in vol and 'upperClipped' in vol and 'endFade' in vol

# Static cost check: the number of 2D taps per density sample is unchanged.
def taps(src):
    return src.count('texture2DLod(YDREAM_CLOUD_NOISE_TEX')
new_noise = noise
head = __import__('subprocess').check_output(
    ['git', 'show', 'HEAD:shaders/lib/cloud_noise.glsl'], text=True)
# Each generator derives its structure from the same 2 warp + 2 field + 2 erosion
# taps, so the new code has the same tap count as HEAD (6 total, none added).
assert taps(new_noise) == taps(head) == 6, (taps(new_noise), taps(head))
print('cloud generators self-check OK')
