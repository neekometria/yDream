# M6 — Meio e névoa do Nether

| Item do plano | Status |
|---|---|
| Névoa de altura em duas camadas | Feito — `ydNetherDensity`, opção `NETHER_HEIGHT_FOG` |
| Extinção/espalhamento por densidade | Parcial: a densidade entra no fator de névoa (opacidade); a extinção do calor segue por distância pura (ver limites) |
| Neblina de calor como termo do meio | Feito — `ydMediumHeat`, opacidade própria na mesma passada do `finalcolor` |
| Paridade terreno/DH/Voxy | Feito — vanilla, DH, Voxy opaco e Voxy água chamam `ydNetherFogFactor` |
| Mood 0 com a cor e a curva atuais | Cor idêntica e curva de distância idêntica (`pow(d,1.6)`); a camada de altura é a novidade |
| Curva com testes em Y=20/32/64/96 | Valores abaixo; falta a observação em jogo |

## Duas camadas

`ydNetherDensity(Y) = min(exp(-max(Y-30,0)*0.045) + 0.15*exp(-max(Y-64,0)*0.018), 1)`

| Y | densidade | névoa extra no horizonte (`*0.5`) |
|---|---|---|
| 20 | 1.00 | 0.50 |
| 32 | 1.00 (clamp) | 0.50 |
| 64 | 0.37 | 0.18 |
| 96 | 0.14 | 0.07 |

Antes: `exp(-max(Y-30,0)*0.045)` só (0.05 a Y=96). A camada nova é a `high`, seca e fina; ela continua subindo em direção ao teto em vez de zerar.

O fator final é `1 - (1 - pow(d,1.6)) * (1 - mist*0.5)`, com `mist` entrando entre 16 e 96 blocos de distância **absoluta**. A rampa presa ao `d` normalizado (2%–35% do alcance) sumia com DH: o alcance vira o do LOD (centenas de blocos) e a camada de altura ficava em ~1% da opacidade. `NETHER_HEIGHT_FOG = 0` devolve `pow(d,1.6)` puro para A/B.

## Paridade

| Caminho | Onde |
|---|---|
| Terreno vanilla | `src/fog_vertex.glsl` (Y de `gl_ModelViewMatrix`) |
| LOD do DH | `src/fog_vertex_dh.glsl` (Y de `position.y + cameraPosition.y`) |
| Voxy opaco | `common/solid_voxy_blocks_fragment.glsl` (Y de `worldPos.y + cameraPosition.y`) |
| Voxy água | `common/water_voxy_blocks_fragment.glsl` (Y de `worldposition.y`) |

O DH e o Voxy usavam `pow`/`sqrt` diferentes entre si e nenhum tinha a camada de altura: era a emenda da borda do LOD. Agora os quatro chamam a mesma função com o mesmo `sight` (`NETHER_SIGHT`, `dhRenderDistance` ou `vxRenderDistance*16` via `fog_sight`) e a mesma altura de mundo.

## Calor

`ydMediumColor(fogColor)` é o alvo da névoa base e `ydMediumHeat` é o cinza por distância, com opacidade própria, aplicado depois na mesma passada do `finalcolor`.

A primeira versão de M6 dobrou o calor no alvo (uma mistura só). Errado na prática: a opacidade do calor passou a ser multiplicada pelo fator de névoa, que com DH é esticado pelo alcance do LOD; o horizonte do DH ficou sem névoa nenhuma. O calor é um termo de extinção, então volta a ter opacidade própria — continua dentro da mesma passada, sem passe extra.

## Limites conhecidos

- A extinção do calor (0.004) não escala com a altura: se escalasse, o A/B do mood 0 mudaria de curva. A densidade por altura já controla a opacidade; quando o calor virar espalhamento de verdade (M7/N7), a extinção passa a usar `ydNetherDensity`.
- Com `NETHER_FOG_DISTANCE = 1` o Voxy usa `vxRenderDistance*16` (o Voxy não declara `far`). No padrão (0) os três coincidem; nessa opção o Voxy diverge, como já divergia antes.
- A névoa de altura é por vértice no vanilla/DH e por fragmento no Voxy; a diferença é de interpolação e não aparece em triângulos normais.
- A cor por altitude (topo mais preto/seco) não entrou: a paleta continua a do mood 0. Ela precisa do céu/moods (M7/M8), que já vão mexer no `prepare`.

## Correções pós-teste

**Lava do DH (a troca chunk→LOD).** O DH não entrega id de bloco nem textura: a lava entra pela cor média do bloco, reconhecida pelo teste de cor em `solid_dh_blocks_fragment`. A lava vanilla é emissiva: o lightmap cheio dela é laranja puro. No LOD a lava recebia a luz do DH — que é a `NETHER_LAVA_LIGHT` esverdeada, feita para iluminar o entorno — e lia (139,67,27), um mar de lava desbotado contra (234,104,1) do chunk. A lava reconhecida agora troca a luz por `dhLavaLight`, calibrado no print contra a lava do chunk da mesma cena: de (237,70,1) para (212,105,1), que é o que a lava vanilla lia ali. Também recebe um grão procedural 2D (`ydLavaNoise`) no lugar da textura ausente.

O desvio amarelo (`NETHER_LAVA_YELLOW`) **não** se aplica ao LOD: ele existe para compensar o lightmap cheio da lava, e sem o lightmap puxava o mar de lava para o oliva (areia de alma). O `NETHER_LAVA_BRIGHTNESS` também fica fora por já ter sido aplicado uma vez no caminho errado. Limites: `dhLavaLight` é constante calibrada, não lê o lightmap do bloco, e o azul não fecha (a cor média que o DH entrega para a lava não tem azul, e luz não devolve esse canal); a cor do LOD é a média do bloco, sem a crosta animada; o grão é estático e esticado em parede vertical; o concreto laranja cai no mesmo teste e ganha o termo emissivo; o magma escuro escapa do teste.

**Brasas do céu.** A grade era equirretangular: perto do zênite as células viravam riscos radiais e o efeito parecia projéteis caindo. Virou grade 3D sobre a direção (`worldDir*50`) e passou a obedecer ao `NETHER_EMBERS` — antes o toggle só desligava os pontos do `composite`, não estes.

- Cena em Y=20, 32, 64 e 96 para conferir a curva (acima a conta; falta o olho).
- Borda do DH em vale aberto e corredor fechado.
- Custo no High (meta ≤ +0,2 ms; aqui só entrou um `exp` a mais por vértice/fragmento de névoa).
- A/B do mood 0 com `NETHER_HEIGHT_FOG` 0 × 1.