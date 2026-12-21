#!/usr/bin/env python3
"""Autocheck estático/numérico do pipeline de cor da yDream (sem cliente Iris).

Uso: python3 qa/color_pipeline_check.py
"""
import math
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1] / 'shaders'
fails = []


def check(name, cond, detail=''):
    print(('OK   ' if cond else 'FAIL ') + name + (f' ({detail})' if detail else ''))
    if not cond:
        fails.append(name)


def clamp(x, a=0.0, b=1.0):
    return min(max(x, a), b)


def luma(c):
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


def knee(c, k):
    peak = max(c)
    if peak <= k:
        return list(c)
    over = (peak - k) / (1.0 - k)
    mapped = k + (1.0 - k) * (1.0 - math.exp(-over))
    s = mapped / peak
    return [x * s for x in c]


def smooth01(x):
    return clamp(x) ** 2 * (3.0 - 2.0 * clamp(x))


def sat(c, a):
    y = luma(c)
    return [y + (x - y) * a for x in c]


def ydream_sigmoid(c):
    c = [1.4 * x for x in c]
    c = [x / ((x ** 2.5 + 1.0) ** 0.4) for x in c]
    return [max(x, 0.0) ** 1.15 for x in c]


def natural(c):
    c = knee(c, 0.66)
    c = [x + (smooth01(x) - x) * 0.10 for x in c]
    return sat(c, 1.08)


def old_filmic(c):
    c = knee(c, 0.70)
    c = [x + (smooth01(x) - x) * 0.42 for x in c]
    c = [x * 0.985 + 0.010 for x in c]
    return sat(c, 1.05)


def filmic(c):
    """Espelha shaders/lib/tone_maps.glsl::filmicTone (constantes verificadas abaixo)."""
    c = [max(x, 0.0) for x in c]
    in_y = max(luma(c), 1e-5)
    mapped = knee([in_y], 0.62)[0]
    mapped += (mapped * mapped * (3.0 - 2.0 * mapped) - mapped) * 0.28
    mapped = mapped * 0.994 + 0.006
    c = [x * (mapped / in_y) for x in c]
    out_y = luma(c)
    mid = 1.0 - smooth01((out_y - 0.45) / 0.45)
    c = [out_y + (x - out_y) * (1.0 + 0.05 * mid) for x in c]
    return [clamp(x) for x in knee(c, 0.84)]


def contrast(c, gain):
    amount = clamp(2.0 * (gain - 1.0), -0.8, 0.8)
    return [x + (smooth01(x) - x) * amount for x in c]


tone_src = (ROOT / 'lib/tone_maps.glsl').read_text()
for snippet in ('kneeTone(vec3(inputLuma), 0.62).x', '3.0 - 2.0 * mapped), 0.28',
                 'mapped * 0.994 + 0.006', '1.0 + 0.05 * midWeight', 'kneeTone(color, 0.84)',
                 'float amount = clamp(2.0 * (gain - 1.0), -0.8, 0.8)',
                 'return mix(color, curved, amount)'):
    check(f'fonte contém: {snippet[:42]}', snippet in tone_src)
for snippet in ('color = 1.4 * color;', 'pow(pow(color, vec3(2.5)) + 1.0, vec3(0.4))',
                 'kneeTone(color, 0.66)', '1.08'):
    check(f'alternative real presente: {snippet[:34]}', snippet in tone_src)

# 1) Curva final: monotônica, contida, pé suave, ombro sem estourar, meios-tons neutros.
ys = [filmic([v, v, v])[0] for v in [i * 0.002 for i in range(0, 2000)]]
check('filmicTone monotônica em [0,4]', all(b >= a - 1e-7 for a, b in zip(ys, ys[1:])))
check('filmicTone não estoura 1.0', max(filmic([v, v, v])[0] for v in (1, 4, 16, 64)) <= 1.0 + 1e-6)
hi_span = filmic([8, 8, 8])[0] - filmic([4, 4, 4])[0]
check('ombro comprime 4→8 sem achatar em 0', 0.0 < hi_span < 0.03, f'delta={hi_span:.4f}')
check('pé preserva sombras sem cravar', 0.015 < filmic([0.02] * 3)[0] < 0.035,
      f'f(0.02)={filmic([0.02] * 3)[0]:.4f}')
check('meio-tom cinza fica neutro e sem lavar', abs(filmic([0.5] * 3)[0] - 0.503) < 0.005,
      f'f(0.5)={filmic([0.5] * 3)[0]:.4f}')

# 1b) Comparação com as alternativas reais da yDream nas constantes finais.
print('     gray ramp (luma):        ' + ' '.join(f'{v:>5}' for v in (0.02, 0.18, 0.5, 1.0, 4.0, 16.0)))
for name, fn in (('sigmoid', ydream_sigmoid), ('natural', natural),
                 ('old_filmic', old_filmic), ('filmic', filmic)):
    print(f'     {name:24} ' + ' '.join(f'{luma(fn([v] * 3)):5.3f}'
          for v in (0.02, 0.18, 0.5, 1.0, 4.0, 16.0)))

f018, o018, n018, s018 = (filmic([0.18] * 3)[0], old_filmic([0.18] * 3)[0],
                           natural([0.18] * 3)[0], ydream_sigmoid([0.18] * 3)[0])
check('filmic dá mais corpo ao meio-tom que a curva antiga', f018 > o018,
      f'{f018:.3f} > {o018:.3f}')
check('filmic não superexpõe como a sigmoide', s018 - f018 > 0.03,
      f'sigmoid={s018:.3f} filmic={f018:.3f}')
check('filmic fica entre natural e sigmoide no meio-tom', o018 < f018 <= n018,
      f'{o018:.3f} < {f018:.3f} <= {n018:.3f}')
check('filmic levanta menos o pé que a sigmoide', filmic([0.02] * 3)[0] > ydream_sigmoid([0.02] * 3)[0],
      f'{filmic([0.02] * 3)[0]:.3f} > {ydream_sigmoid([0.02] * 3)[0]:.3f}')
check('altas luzes ficam no ombro, sem clip silencioso', 0.85 < filmic([16] * 3)[0] < 0.99,
      f'f(16)={filmic([16] * 3)[0]:.3f}')

# 2) Matiz preservado em meio-tom e realce saturado.
src = [0.35, 0.08, 0.04]
out = filmic(src)
src_chroma = [x - luma(src) for x in src]
out_chroma = [x - luma(out) for x in out]
scale = out_chroma[0] / src_chroma[0]
check('matiz preservado em cor de meio-tom (direção do croma)',
      max(abs(b - a * scale) for a, b in zip(src_chroma, out_chroma)) < 1e-5,
      f'rgb={out[0]:.3f},{out[1]:.3f},{out[2]:.3f}')
hot = filmic([4.0, 1.0, 0.2])
check('realce saturado continua colorido e dentro de [0,1]',
      max(hot) - min(hot) > 0.85 and max(hot) <= 1.0 + 1e-6,
      'rgb=' + ','.join(f'{x:.3f}' for x in hot))
veg = filmic([0.08, 0.32, 0.06])
check('vegetação mantém identidade verde sem estourar o verde',
      veg[1] - max(veg[0], veg[2]) > 0.15 and veg[1] < 0.65,
      'rgb=' + ','.join(f'{x:.3f}' for x in veg))
water = filmic([0.03, 0.12, 0.30])
check('água mantém azul natural (sem ciano radioativo)',
      water[2] - water[1] > 0.10 and water[2] - water[1] < 0.35,
      'rgb=' + ','.join(f'{x:.3f}' for x in water))

# 3) Contraste suave em S e grade final: ordem única, split-tone multiplicativo, sliders vivos.
check('ydreamContrast é identidade em ganho 1', contrast([0.2, 0.5, 0.8], 1.0) == [0.2, 0.5, 0.8])
c0 = contrast([0.0, 0.02, 0.25, 0.5, 0.75, 1.0], 1.06)
check('ydreamContrast preserva 0 e 1', c0[0] == 0.0 and c0[-1] == 1.0)
check('ydreamContrast não crava sombra em preto', 0.0 < c0[1] < 0.02, f'f(0.02)={c0[1]:.4f}')
check('ydreamContrast aumenta separação nos quartos',
      c0[2] < 0.25 and c0[4] > 0.75 and c0[3] == 0.5,
      f'f(0.25)={c0[2]:.4f} f(0.75)={c0[4]:.4f}')
cs = contrast([i / 100.0 for i in range(101)], 1.06)
check('ydreamContrast monotônico', all(b >= a - 1e-9 for a, b in zip(cs, cs[1:])))
cn = contrast([0.0, 0.02, 0.25, 0.75, 1.0], 0.8)
check('ydreamContrast suaviza com ganho < 1 sem inverter',
      0.02 < cn[1] < 0.25 < cn[2] and cn[3] < 0.75 and cn[4] == 1.0)

final_src = (ROOT / 'common/final_fragment.glsl').read_text()
grade = final_src[final_src.index('blockColor *= vec3(YDREAM_EXPOSURE'):final_src.index('float hrPeak')]
check('contraste via ydreamContrast e não mais linear', 'ydreamContrast(blockColor' in grade and
      '(blockColor - 0.5) *' not in grade)
check('contraste aplicado uma única vez', grade.count('ydreamContrast(blockColor') == 1)
check('split-tone multiplicativo (não soma nos pretos)', 'blockColor += (shadowTint' not in grade and
      'blockColor *= mix(vec3(1.0), splitShadow' in grade)
order = [grade.index(k) for k in ('ydreamContrast(', 'GRADE_WARMTH',
                                  'vibrance', 'YDREAM_SATURATION * YDREAM_STYLE_SATURATION_MULT',
                                  'STYLE_SPLIT_SHADOW', 'GRADE_SHADOWS', 'GRADE_GAMMA', 'GRADE_FADE')]
check('ordem do grade é estável', order == sorted(order))
for opt in ('YDREAM_EXPOSURE', 'YDREAM_CONTRAST', 'YDREAM_SATURATION', 'GRADE_WARMTH', 'GRADE_TINT',
            'GRADE_VIBRANCE', 'GRADE_SHADOWS', 'GRADE_HIGHLIGHTS', 'GRADE_GAMMA', 'GRADE_FADE',
            'HIGHLIGHT_ROLLOFF', 'COLOR_FILTER'):
    check(f'slider/opção vivo no final: {opt}', opt in final_src)

# 4) Paletas dos estilos: sol quente no poente, noite azulada e identidade própria.
colors = (ROOT / 'lib/color_utils.glsl').read_text()


def style_colors(style):
    m = re.search(rf'#(?:if|elif) YDREAM_COLOR_STYLE == {style}\b', colors)
    start = m.start()
    nxt = colors.find('#elif YDREAM_COLOR_STYLE', start + 10)
    end = colors.find('#endif', start)
    if nxt != -1 and nxt < end:
        end = nxt
    sec = colors[start:end]
    vals = {}
    for key in ('LIGHT_DAY', 'LIGHT_SUNSET', 'LIGHT_NIGHT', 'ZENITH_DAY',
                'ZENITH_SUNSET', 'ZENITH_NIGHT', 'HORIZON_DAY', 'HORIZON_SUNSET', 'HORIZON_NIGHT'):
        m = re.search(rf'_{key}_COLOR vec3\(([^)]+)\)', sec)
        vals[key] = [float(x) for x in m.group(1).split(',')]
    return vals


pal = {s: style_colors(s) for s in (0, 2, 3)}
for s, p in pal.items():
    check(f'estilo {s}: dia mais claro que noite', luma(p['LIGHT_DAY']) > luma(p['LIGHT_NIGHT']) * 4)
    check(f'estilo {s}: poente quente (R > B)', p['LIGHT_SUNSET'][0] > p['LIGHT_SUNSET'][2] * 1.5)
    check(f'estilo {s}: noite fria (B > R)', p['LIGHT_NIGHT'][2] > p['LIGHT_NIGHT'][0] * 1.2)
day, sunset, night = pal[3]['LIGHT_DAY'], pal[3]['LIGHT_SUNSET'], pal[3]['LIGHT_NIGHT']
check('estilo 3: sol diurno quente e claro', day[0] > day[1] > day[2] and luma(day) > 0.88)
check('estilo 3: sol baixo em âmbar', sunset[0] > sunset[1] * 1.4 > sunset[2] * 2.0)
check('estilo 3: noite azulada (B > R)', night[2] > night[0] * 1.5)
check('estilo 3 tem paleta própria vs 0 e 2',
      pal[3]['HORIZON_SUNSET'] != pal[2]['HORIZON_SUNSET'] and
      pal[3]['ZENITH_NIGHT'] != pal[2]['ZENITH_NIGHT'])

# 5) Transições temporais/clima: fórmulas do shaders.properties + continuidade numérica.
props = (ROOT / 'shaders.properties').read_text()
for snippet in ('variable.float.sky_angle =', 'variable.float.sunElevationRaw =',
                 'variable.float.dayMixerRaw = clamp(-moment_aux_2 * 20.0 + 1.25, 0.0, 1.0)',
                 'variable.float.nightMixerRaw = clamp(-moment_aux_4 * 50.0 + 3.125, 0.0, 1.0)',
                 'uniform.float.dayMixer = smooth(22, dayMixerRaw',
                 'uniform.float.nightSelect = smooth(26, nightSelectRaw'):
    check(f'shaders.properties: {snippet[:40]}', snippet in props)


def day_curve(d):
    return clamp(-((d - 0.25) ** 2) * 20.0 + 1.25)


def night_curve(d):
    return clamp(-((d - 0.75) ** 2) * 50.0 + 3.125)


def sun_elev(d):
    frac = (d - 0.25) % 1.0
    ang = (frac * 2.0 + 0.5 - math.cos(frac * math.pi) * 0.5) / 3.0
    return math.sin(2.0 * math.pi * (ang + 0.25))


def day_blend(d, sunset, day, night):
    dm, nm = day_curve(d), night_curve(d)
    day_c = [sunset[i] + (day[i] - sunset[i]) * dm for i in range(3)]
    night_c = [sunset[i] + (night[i] - sunset[i]) * nm for i in range(3)]
    sel = 1.0 if d >= 0.5 else 0.0
    return [day_c[i] + (night_c[i] - day_c[i]) * sel for i in range(3)]


def sky_blend(e, sunset, day, night, control):
    t = smooth01((e - 0.03) / 0.39)
    one = 1.0 - t
    day_c = [sunset[i] * one * one + control[i] * 2 * t * one + day[i] * t * t for i in range(3)]
    na = 1.0 - smooth01((e + 0.30) / 0.33)
    night_c = [sunset[i] + (night[i] - sunset[i]) * na for i in range(3)]
    sel = 1.0 if e <= 0.03 else 0.0
    return [day_c[i] + (night_c[i] - day_c[i]) * sel for i in range(3)]


dmax = 0.0
prev = day_blend(0.0, sunset, day, night)
for i in range(1, 2001):
    cur = day_blend(i / 2000.0, sunset, day, night)
    dmax = max(dmax, max(abs(a - b) for a, b in zip(cur, prev)))
    prev = cur
check('dayBlend contínuo ao longo do dia (inclui 0.5 e 1→0)', dmax < 0.02, f'max step={dmax:.4f}')

sun_col = pal[3]['HORIZON_SUNSET']
ctl = [pal[3]['HORIZON_SUNSET'][i] * 0.5 + pal[3]['HORIZON_DAY'][i] * 0.5 for i in range(3)]
smax = 0.0
prev = sky_blend(-1.0, sun_col, pal[3]['HORIZON_DAY'], pal[3]['HORIZON_NIGHT'], ctl)
for i in range(1, 1001):
    e = -1.0 + 2.0 * i / 1000.0
    cur = sky_blend(e, sun_col, pal[3]['HORIZON_DAY'], pal[3]['HORIZON_NIGHT'], ctl)
    smax = max(smax, max(abs(a - b) for a, b in zip(cur, prev)))
    prev = cur
check('skyBlend contínuo no limiar de elevação solar', smax < 0.02, f'max step={smax:.4f}')

days = [sun_elev(i / 240.0) for i in range(240)]
check('sunElevation percorre dia e noite', min(days) < -0.9 and max(days) > 0.9)
edge_diff = max(abs(a - b) for a, b in zip(day_blend(0.5, sunset, day, night),
                                           day_blend(0.499999, sunset, day, night)))
check('transições dia/noite não pulam em d=0.5', edge_diff < 1e-4, f'edge diff={edge_diff:.6f}')
check('d=0.5 devolve a cor do poente (sem degrau de paleta)',
      max(abs(a - b) for a, b in zip(day_blend(0.5, sunset, day, night), sunset)) < 1e-9)

# 6) Paridade entre caminhos: bloco/chuva/hemisfério/DH/Voxy, caverna e dimensões.
dh = (ROOT / 'src/light_vertex_dh.glsl').read_text()
lv = (ROOT / 'src/light_vertex.glsl').read_text()
voxy = (ROOT / 'src/voxy_position_light.glsl').read_text()
voxy_solid = (ROOT / 'common/solid_voxy_blocks_fragment.glsl').read_text()
voxy_water = (ROOT / 'common/water_voxy_blocks_fragment.glsl').read_text()
blend = (ROOT / 'lib/day_blend.glsl').read_text()
check('DH e Voxy usam a mesma curva/matiz de luz de bloco',
      all('ydreamBlockLightTint' in t and 'ydreamBlockLightCurve' in t for t in (lv, dh, voxy)))
check('luz de bloco do Nether tem paridade vanilla/DH/Voxy',
      all('NETHER_LAVA_LIGHT * vec3(1.0, 1.55, 0.75)' in t for t in (lv, dh, voxy)))
check('omni/hemisfério do Nether tem paridade vanilla/DH/Voxy',
      all('mix(1.15, 0.85, netherHemisphere)' in t and 'NETHER_FILL * (1.0 - netherHemisphere)' in t
          for t in (lv, dh, voxy_solid, voxy_water)))
check('End usa a mesma luz direta nos três caminhos',
      'LIGHT_DAY_COLOR * omniStrength' in lv and 'LIGHT_DAY_COLOR * omniStrength' in dh and
      'LIGHT_DAY_COLOR * omniStrength' in voxy_solid and 'LIGHT_DAY_COLOR * omniStrength' in voxy_water)
check('DH usa o mesmo fator de chuva (0.72)', 'vertexRain * 0.72' in dh and 'vertexRain * 0.72' in lv)
check('DH e Voxy usam o mesmo hemisfério ambiente',
      all('mix(0.86, 1.05, hemisphere)' in t for t in (lv, dh, voxy_solid, voxy_water)))
check('dayBlendFloatVoxy usa os valores por vértice', 'mix(sunset, day, dayMixerV)' in blend and
      'mix(sunset, night, nightMixerV)' in blend and 'step(0.5, dayMomentV)' in blend)
config = (ROOT / 'lib/config.glsl').read_text()
avoid = float(re.search(r'#define AVOID_DARK_LEVEL ([0-9.]+)', config).group(1))
check('cavernas mantêm piso de ambiente > 0 (não viram preto chapado)', avoid >= 0.02, f'AVOID_DARK_LEVEL={avoid}')
cloud_lib = (ROOT / 'lib/cloud_palette.glsl').read_text()
cloud_src = (ROOT / 'src/cloud_palette.glsl').read_text()
rain_line = 'vec3 cloudRainLit = vec3(0.45, 0.48, 0.52) * (luma(cloudSunLight) * 0.5 + cloudSkyLuma * 0.5);'
check('chuva das nuvens idêntica em céu e reflexo', rain_line in cloud_lib and rain_line in cloud_src)
check('nuvem de chuva puxa para cinza-azulado sem perder luz',
      'mix(cloudLitBase, cloudRainLit, cloudRain * 0.9)' in cloud_lib and
      'mix(cloudLitBase, cloudRainLit, cloudRain * 0.9)' in cloud_src and
      'mix(cloudShadeBase, cloudRainShade, cloudRain * 0.9)' in cloud_lib and
      'mix(cloudShadeBase, cloudRainShade, cloudRain * 0.9)' in cloud_src)

# 7) Paridade dos idiomas para todas as opções e para as opções do grade.
langs = {}
for name in ('pt_BR', 'en_US', 'ja_JP'):
    text = (ROOT / 'lang' / f'{name}.lang').read_text()
    keys = set(re.findall(r'^option\.([A-Za-z0-9_]+)\s*=', text, re.M))
    langs[name] = keys
base = langs['pt_BR']
for name, keys in langs.items():
    check(f'lang {name}: mesmas opções que pt_BR', keys == base,
          f'só em {name}: {sorted(keys - base)[:5]} / faltam: {sorted(base - keys)[:5]}')
for opt in ('YDREAM_COLOR_STYLE', 'TONEMAP', 'YDREAM_EXPOSURE', 'YDREAM_SATURATION', 'YDREAM_CONTRAST',
            'GRADE_WARMTH', 'GRADE_TINT', 'GRADE_VIBRANCE', 'GRADE_SHADOWS', 'GRADE_HIGHLIGHTS',
            'GRADE_GAMMA', 'GRADE_FADE', 'HIGHLIGHT_ROLLOFF'):
    check(f'opção traduzida nos 3 idiomas: {opt}', all(opt in keys for keys in langs.values()))

print(f'\n== {len(fails)} falha(s) ==')
sys.exit(1 if fails else 0)
