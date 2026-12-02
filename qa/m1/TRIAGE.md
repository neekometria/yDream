# M1 — Correções pendentes da v0.6 · triagem

Triagem estática dos oito candidatos do plano (linhas 372–383), feita lendo o código sem rodar o
jogo. Candidato do plano é hipótese, não bug: três já caíram, um foi corrigido, quatro seguem
aberto com evidência de código e precisam de reprodução em tela.

| ID | Veredito | Evidência | Próximo passo |
|---|---|---|---|
| B-01 | Aberto, provável | `isEyeInWater` é binário e alimenta 101 pontos (`lib/water_medium`, `water_compose`, `water_color`, `common/composite_fragment`); não existe faixa de transição | Reproduzir em s3: câmera 1 bloco acima da água e na linha, mesmo frame |
| B-02 | Aberto, candidato forte | Duas rotas de névoa (`src/fog_vertex.glsl` × `src/fog_vertex_dh.glsl`), já espelhadas; o sinal do sol diverge: vanilla `step(0.5, nightSelect)` × DH `step(0.5, 1.0 - dayNightMix)` | Confirmar se `nightSelect == 1.0 - dayNightMix`; se não, unificar numa só expressão |
| B-03 | Aberto | Voxelização estampa ocupação a partir de `depthtex1` (`common/voxel_stamp_fragment.glsl`), sem máscara de solidez além da profundidade | Cena interna do plano (câmara fechada + tocha) ainda não existe — criá-la |
| B-04 | Confirmado no código | `NETHER_LAVA_LIGHT` entra no seed do emissor (`common/voxel_update_fragment.glsl:119`) e de novo na base da luz (`lib/voxel_field.glsl:159`) → 2× para lava; o tint quente do campo pega **toda** fonte colorida do Nether, não só lava | Decidir qual ponta fica e medir antes/depois em s5 |
| B-05 | Aberto | `lib/fast_taa.glsl` não trata pixel subaquático; rejeição de histórico é genérica | Reproduzir em s3 submerso olhando superfície |
| B-06 | **Corrigido** | Histórico reprojetado não detectava salto de câmera: teleporte recicla a tela anterior | `common/composite2_fragment.glsl`: histórico inválido quando a câmera anda >16 blocos num frame |
| B-07 | **Falso positivo** | `composite1` escreve `colortex1` incondicionalmente (`DRAWBUFFERS:1`) e `final` só chama `smaaBlend` sob `#if AA_SMAA` (`common/final_fragment.glsl:214`) | Desligar SMAA não deixa buffer sem escrita; reabrir só se aparecer artefato em tela |
| B-08 | **Falso positivo** | `common/skytextured_fragment.glsl:20` descarta tudo em End/Nether, então o branch de alpha por `MC_VERSION` é código morto | Remover código morto quando tocar o arquivo; não é bug |

## Correções

### B-06 — resíduo de TAA após teleporte

`composite2` reprojetava o histórico com `gbufferPreviousModelView` sem checar descontinuidade de
câmera. Num teleporte o UV anterior continua dentro da tela, o histórico "vale" e a cena antiga
aparece por alguns frames. Agora `previousValid` exige `distance(cameraPosition,
previousCameraPosition) < 16.0` — um frame de voo cobre menos de 1 bloco, então o limiar só pega
salto de verdade. Nenhum pass, buffer ou imagem novo.

Antes/depois por screenshot não serve aqui: o defeito dura 1–2 frames. Evidência é a linha do
`composite2` e o caminho de teste (teleporte em `/function ydm0:s1_overworld_day` para
`ydm0:s6_end_center` com TAA ligado).

## Pendências

- [ ] Reproduzir B-01, B-02, B-03, B-05 em tela e fechar como bug ou falso positivo.
- [ ] Decidir a ponta dupla do `NETHER_LAVA_LIGHT` (B-04) e capturar antes/depois em s5.
- [ ] Cena interna de teste de luz colorida (câmara fechada com tocha), exigida pelo plano.
- [ ] Validar que o `composite2` corrigido compila no Iris (rodada com o jogo aberto).