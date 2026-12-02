# M1 — Correções pendentes da v0.6 · triagem

Triagem estática dos oito candidatos do plano (linhas 372–383), feita lendo o código sem rodar o
jogo. Candidato do plano é hipótese, não bug: dois caíram, dois já foram corrigidos, quatro seguem
abertos com evidência de código e precisam de reprodução em tela.

| ID | Veredito | Evidência | Próximo passo |
|---|---|---|---|
| B-01 | Aberto, provável | `isEyeInWater` é binário e alimenta o medium subaquático (`lib/water_medium`, `water_compose`, `water_color`, `common/composite_fragment`); não existe faixa de transição | Reproduzir em s3: câmera 1 bloco acima da linha d'água e na linha |
| B-02 | Aberto, candidato forte | Duas rotas de névoa (`src/fog_vertex.glsl` × `src/fog_vertex_dh.glsl`), já espelhadas; o sinal do sol diverge: vanilla `step(0.5, nightSelect)` × DH `step(0.5, 1.0 - dayNightMix)` | Confirmar se as duas expressões viram juntas no crepúsculo; se não, unificar |
| B-03 | Aberto | Voxelização estampa ocupação a partir de `depthtex1` (`common/voxel_stamp_fragment.glsl`), sem máscara de solidez além da profundidade | Cena interna do plano (câmara fechada + tocha) ainda não existe — criá-la |
| B-04 | Confirmado no código | `NETHER_LAVA_LIGHT` entra no seed do emissor (`common/voxel_update_fragment.glsl:119`) e de novo na base da luz (`lib/voxel_field.glsl:159`) → 2× para lava; o tint quente do campo pega **toda** fonte colorida do Nether, não só lava | Decidir qual ponta fica e medir antes/depois em s5 |
| B-05 | Aberto | `lib/fast_taa.glsl` não trata pixel subaquático; rejeição de histórico é genérica | Reproduzir em s3 submerso olhando a superfície |
| B-06 | **Corrigido** | Histórico reprojetado não detectava salto de câmera: teleporte recicla a tela anterior | `common/composite2_fragment.glsl`: histórico inválido quando a câmera anda >16 blocos num frame |
| B-07 | **Falso positivo** | `composite1` escreve `colortex1` incondicionalmente (`DRAWBUFFERS:1`) e `final` só chama `smaaBlend` sob `#if AA_SMAA` (`common/final_fragment.glsl:214`) | Desligar SMAA não deixa buffer sem escrita; reabrir só se aparecer artefato em tela |
| B-08 | **Falso positivo** | `common/skytextured_fragment.glsl:20` descarta tudo em End/Nether, então o branch de alpha por `MC_VERSION` é código morto | Remover código morto quando tocar o arquivo; não é bug |

## Achado novo (S1) — o pacote não carregava no End

`world1/dh_terrain.fsh` (Distant Horizons no End) morria em `dh_terrain.fsh: 0(247): error C1503:
undefined variable "ZENITH_DAY_COLOR"` e o Iris desligava o pacote inteiro (`The shaderpack failed
to load!`). `src/finalcolor_dh.glsl` usa `ZENITH_DAY_COLOR` no branch `THE_END`, mas o TU de
`dh_terrain` não inclui nenhum `color_utils*`. Em `lib/color_utils_end.glsl` as três paletas
definem `ZENITH_DAY_COLOR END_SKY_ZENITH`, então o conserto é usar o macro de config direto —
mesmo valor, sem arrastar os includes do End para o TU de LOD.

Antes: `logs/latest.log` com o `ShaderCompileException` e chat "The shaderpack failed to load!".
Depois (`qa/m1/evidence/b09_end_after.png`, recarregado com R sem reiniciar o jogo): pipeline do End
criado em 8 s, `Using shaderpack: yDream`, nenhum erro de compilação — céu do End com a paleta do
pacote em vez do vanilla.

## Correções

### B-06 — resíduo de TAA após teleporte

`composite2` reprojetava o histórico com `gbufferPreviousModelView` sem checar descontinuidade de
câmera. Num teleporte o UV anterior continua dentro da tela, o histórico "vale" e a cena antiga
aparece por alguns frames. Agora `previousValid` exige `distance(cameraPosition,
previousCameraPosition) < 16.0` — um frame de voo cobre menos de 1 bloco, então o limiar só pega
salto de verdade. Nenhum pass, buffer ou imagem novo.

Antes/depois por screenshot não serve aqui: o defeito dura 1–2 frames. Evidência é a linha do
`composite2` mais a compilação limpa da pipeline (o `composite2` é compilado junto).

## Observações de tela

- No End com DH, o horizonte mostra uma faixa escura de LOD sem luz. `solid_dh_blocks_fragment.glsl`
  só declara `sunPosition`/`gbufferModelView` fora de `NETHER`/`THE_END` (linhas 20–31), então no End
  o LOD fica sem sol e sem normais. Provável sintoma de B-02 no End; resolver junto com ele.
- `Unexpected; somehow the Opaque + Translucent pass ran with shaders on` continua no log (já
  registrado no M0, sem efeito visual observado).

## Pendências

- [ ] Reproduzir B-01, B-02, B-03, B-05 em tela e fechar como bug ou falso positivo.
- [ ] Decidir a ponta dupla do `NETHER_LAVA_LIGHT` (B-04) e capturar antes/depois em s5.
- [ ] Cena interna de teste de luz colorida (câmara fechada com tocha), exigida pelo plano.
- [x] Validar que o `composite2` corrigido compila no Iris.