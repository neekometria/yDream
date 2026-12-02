# M2 — Performance · o que mudou

Alvos do plano (linhas 408–413) atacados um por um, sem mudar a imagem. Você testa e dá o veredito;
aqui está o que mudou, o que ficou de fora e como comparar.

## Mudou

### 1. Campo voxel — cadência adaptativa (`common/vx_floodfill.csh`)

O compute rodava o kernel inteiro a cada frame: 884.736 invocações, cada uma com até 12 leituras de
vizinhança + 1 `imageStore`. Com a câmera no mesmo voxel o campo já está no fixpoint, então o frame
ímpar agora só replica o buffer irmão (`texelFetch` + `imageStore`), preservando o ping-pong que o
material lê alternado (`lib/voxel_field.glsl:26`). Ao atravessar uma borda de bloco, o kernel volta ao
passo cheio na hora. Economia: ~12 leituras por voxel em metade dos frames.

### 2. Voxelização — leitura redundante (`common/voxel_stamp_fragment.glsl`)

O mesmo texel do atlas era buscado duas vezes por pixel (`vsHistory(idx).a` e depois `.rgb`). Agora é
uma busca só. Ganho pequeno, custo zero e resultado idêntico.

## Ficou de fora (e por quê)

- **Volume 64³ em perfis 0–1.** O tamanho não é livre: `image.ydField`/`ydFieldCopy` estão fixos em
  96³ no `shaders.properties:208–209` e o atlas do voxel (`colortex8`) é 672² = 7×96 fatias. 64³ pede
  4×4 fatias (256²), refazer a convenção de tiles no stamp/update e aceitar 32 blocos de cobertura no
  lugar de 48. É reescrita de convenção, não a menor mudança — e o stamp já limita a 24 blocos
  (`dot(rel,rel) < 576`), então o ganho real depende do que o resto da cadeia escreve fora disso.
- **Voxelização no shadow pass (faces/emissivos redundantes).** O passe é por pixel do atlas, não por
  face; o custo está nos 9 taps de `colortex11` + `depthtex0`. Cortar taps muda o tint do emissor,
  ou seja, muda a imagem — precisa A/B visual por cena, não dá para vender como ganho grátis.
- **SSR de água com passos adaptativos.** `lib/water_ssr.glsl` já tem 12 passos fixos com early-out de
  tela e de acerto + refino binário de 4 taps. Um passo variável desloca o ponto de impacto (reflexo
  muda de forma), o que é justamente o que o aceite proíbe. Se sobrar orçamento, half-res é a aposta
  segura, mas custa um buffer novo.
- **Névoa.** Não há cálculo duplicado por pixel no mesmo frame: `src/fog_vertex.glsl` e
  `src/fog_vertex_dh.glsl` são TUs diferentes, cada um roda uma vez. A divergência real entre as duas
  rotas (`step(0.5, nightSelect)` × `step(0.5, 1.0 - dayNightMix)`) é o B-02 do M1.
- **Céu.** `common/prepare_fragment.glsl` roda antes do terreno e não tem o depth do frame, então não
  existe gate de cobertura por pixel ali. Mover estrelas/aurora para o composite (onde há depth) seria
  sistema novo, o que o plano veta neste marco.

## Como comparar (A/B)

```powershell
# baseline (sem M2), guardando a árvore atual:
git stash push shaders/common/vx_floodfill.csh shaders/common/voxel_stamp_fragment.glsl
# ... testar ...
git stash pop
```

Cenas que exercitam o que mudou (`qa/m0/world`, datapack `yd_m0`):

- `s5_nether_high` — luz colorida densa (lava + glowstone): mede o kernel com muitos emissores.
- `s1_overworld_day` com uma tocha/lanterna acesa na mão ou no chão: kernel com poucos emissores.
- `s3_water_under` — cena subaquática do alvo de −8% p95.
- `s2_overworld_night` — estrelas (não mexidas; serve de controle visual).

O que deve estar idêntico: halo da tocha/lanterna, cor e alcance da luz colorida no Nether, apagar e
acender luz, e a aurora/estrelas do controle.

O que muda no comportamento, para você não estranhar: parado (mesmo bloco), o campo propaga em um
frame sim, um não — a frente de luz que chega/sai depois de colocar ou quebrar um bloco avança na
metade da velocidade. Em movimento nada muda.

## Números

p95/frame time: não medido aqui — a rodada de medição é sua, com o jogo aberto. Esta máquina não tem
como rodar o perfilador sem esquentar o teste.