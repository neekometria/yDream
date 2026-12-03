# M4 — Release v0.6

Congelamento de feature: daqui em diante só bugfix crítico entra nesta release.

| Item do plano | Status |
|---|---|
| Congelar feature | Feito — M0–M3 fechados no branch `m0/baseline` |
| Matriz completa (§16) | **Pendente — sua rodada** |
| README com v0.6 *Shipped* / v0.7 *In progress* | Feito |
| Release notes | `qa/m4/RELEASE_NOTES.md` |
| Screenshots antes/depois | Parcial — falta o *antes* |
| Tag + artefato | Dry-run feito; tag é o push em `main` |

## Artefato

O release é automático: push em `main` dispara `.github/workflows/build.yml`, que empacota **só
arquivos versionados** (`git archive`) menos `*.png` da raiz, `.idea`, `.openidea` e `qa/`, cria o
próximo tag `v0.6.x` (`v0.6.1` é o último, então sai `v0.6.2`) e publica no Modrinth como `alpha` e
no GitHub Releases.

Dry-run local com as mesmas regras (a partir do HEAD): 1092 arquivos, 2,7 MB, topo com `shaders/`,
`README.md`, `Credits`, `LICENSE`, `ForDevelopers.EN.md`, `helpful.txt`, `logo_small.jpg`, `.github/`.
Sem `qa/`, sem `PLANO_v0.6_v0.7.md`. Os `.png` que sobram são as texturas do pack
(`shaders/textures/`), que precisam ficar — a regra do CI só remove PNG da raiz.

Observação: `.github/` vai junto no zip (os PNG da raiz são removidos). É lixo de dev no artefato,
mas mexer no workflow é mudança de pipeline de release — fica registrado, não alterado.

## Matriz de QA (§16) — o que você roda

Robustez (precisa dos mods/versões correspondentes):

| # | Cenário | Onde |
|---|---|---|
| 1 | 1.21.1 NeoForge + Iris 1.8.1+ | instância já usada nos testes |
| 2 | Iris mais recente | trocar o jar |
| 3 | + Additions | `DeepAi-Instance` (1.1.0 instalado) |
| 4 | 1.21.3 / 1.21.5 / 1.21.9 / 26.1 | compile smoke |
| 5 | DH off / 3.2 / 3.3+ | alternar o mod |
| 6 | Voxy | instância modada |
| 7 | Northstar (Moon/Mars/Mercury/Venus/Orbit) | `IlhaDeEsmeralda` |
| 8 | BetterNether/BetterEnd | `IlhaDeEsmeralda` |
| 9 | Create Aeronautics/Atmospherics | `IlhaDeEsmeralda` |
| 10 | EpicFight | `IlhaDeEsmeralda` |
| 16 | Additions ausente + `realtime.properties` presente | `DeepAi-Instance` sem o jar |

Visual (cenas do `qa/m0`, datapack `yd_m0`):

| # | Cenário | Cena |
|---|---|---|
| 11 | Qualidade 0, 2, 3, 5 | `s1_overworld_day` |
| 12 | 10 estilos × moods | `s1` + `s2` |
| 13 | Água: superfície, submerso, profundo, DH | `s3_water_line`, `s3_water_under`, `s3_water_above` |
| 14 | Nether: teto, aberto, alma, crimsons, warped | `s5_nether_high` (o `s4_nether_low` nasce dentro de rocha) |
| 15 | End: centro, ilha externa, abaixo de Y=0, arena | `s6_end_center`, `s7_end_outer`, `s8_end_abyss`, `s9_end_high` |
| 17 | Chuva/neve/trovoada | `/weather rain` no `s1` |
| 18 | Teleporte/troca de dimensão | ida e volta Nether→Overworld (B-06) |

## Screenshots antes/depois

O *depois* existe em `qa/m0/scenes/` (8 cenas, qualidade 3). O *antes* exigiria renderizar o tag
`v0.6.1` nas mesmas coordenadas — é uma sessão de jogo sua. Se não fizer sentido para esta release,
o par mínimo útil é `s1_overworld_day` (luz colorida) e `s5_nether_high` (fix do Nether).

## Bugs da v0.6 (fechados antes da v0.7)

B-01 linha d'água, B-02 sinal do sol na névoa (vanilla × DH), B-04 `NETHER_LAVA_LIGHT` aplicado
duas vezes e B-05 TAA submerso foram corrigidos no código; B-03 não se aplica mais ao voxelizador
ativo (a máscara é a ocupação, não o depth). Falta a validação em tela (s3/s5). Nenhum é S1; o S1
do ciclo (End + DH) foi corrigido em `66c6e07`.

## Passos para publicar

1. Merge deste branch em `main` (o workflow roda sozinho).
2. Conferir `yDream-v0.6.2.zip` no release: sem `qa/`, sem `PLANO`.
3. Substituir o corpo do release pelo texto de `qa/m4/RELEASE_NOTES.md` (o workflow gera um dump de
   commits; as notas curadas são o que o usuário lê).
4. Baixar o zip publicado e abrir uma vez no jogo — é a única prova de que o artefato, e não a
   árvore de trabalho, carrega.