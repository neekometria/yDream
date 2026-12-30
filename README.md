<div align="center">
  <img src="https://raw.githubusercontent.com/neekometria/yDream/refs/heads/main/yDream.png" alt="yDream Shaders" width="900">

  <h1>yDream Shaders</h1>

  <p><strong>Ad Astra Per Aspera.</strong></p>

  <p>
    A cinematic, highly customizable visual experience for Minecraft.<br>
    Explore new skies, dynamic lighting, volumetric clouds and planetary atmospheres —
    without needing a high-end GPU.
  </p>


<!-- Shader Compatibility -->
<p>
  <a href="https://modrinth.com/mod/epic-fight">
    <img src="https://img.shields.io/badge/Epic%20Fight-Experimental-yellow?style=flat-square" alt="Epic Fight Experimental">
  </a>
  <a href="https://modrinth.com/mod/distanthorizons">
    <img src="https://img.shields.io/badge/Distant%20Horizons-Integrated-brightgreen?style=flat-square" alt="Distant Horizons Integrated">
  </a>
  <a href="https://voxy-mod.com/">
    <img src="https://img.shields.io/badge/Voxy-Planned-orange?style=flat-square" alt="Voxy Planned">
  </a>
</p>

<!-- Space & Planetary Mods -->
<p>
  <a href="https://modrinth.com/mod/create-northstar">
    <img src="https://img.shields.io/badge/Northstar-Integrated-brightgreen?style=flat-square" alt="Northstar Integrated">
  </a>
  <a href="https://modrinth.com/mod/create-cosmonatics">
    <img src="https://img.shields.io/badge/Cosmonautics-Planned-orange?style=flat-square" alt="Cosmonautics Planned">
  </a>
  <a href="https://modrinth.com/mod/ad-astra">
    <img src="https://img.shields.io/badge/Ad%20Astra-Planned-orange?style=flat-square" alt="Ad Astra Planned">
  </a>
  <a href="https://modrinth.com/mod/create-aeronautics">
    <img src="https://img.shields.io/badge/Aeronautics-Planned-orange?style=flat-square" alt="Aeronautics Planned">
  </a>
  <a href="https://modrinth.com/mod/vh6aSn2S">
    <img src="https://img.shields.io/badge/Atmospherics-Planned-orange?style=flat-square" alt="Atmospherics Planned">
  </a>
</p>

<!-- Environment & Seasons -->
<p>
  <a href="https://modrinth.com/mod/ecliptic-seasons">
    <img src="https://img.shields.io/badge/Ecliptic%20Seasons-Planned-orange?style=flat-square" alt="Ecliptic Seasons Planned">
  </a>
  <a href="https://modrinth.com/mod/serene-seasons">
    <img src="https://img.shields.io/badge/Serene%20Seasons-Planned-orange?style=flat-square" alt="Serene Seasons Planned">
  </a>
</p>

</div>

## Overview

**yDream Shaders** is a cinematic, highly customizable Minecraft shader pack built for **Iris 1.8.1+**. It is tested on **Minecraft 1.21.1 with NeoForge** and is designed with **Create Aeronautics** in mind.

Built upon the fast rendering core of [MakeUp UltraFast](https://github.com/javiergcim/MakeUpUltraFast), yDream extends it with custom visual systems and atmospheric features. It also builds on [Gleam Shaders](https://modrinth.com/mod/gleam-shaders), with credits to its [original creator](https://modrinth.com/user/FihMC).

<img src="https://raw.githubusercontent.com/neekometria/yDream/refs/heads/main/banner_2.png" alt="yDream Shaders banner" width="900">

---

## Requirements

| Component | Version |
|-----------|---------|
| Minecraft | 1.21, 1.21.1 and 1.21.3 – 1.21.11 · 26.1 – 26.3 |
| Loader (tested) | NeoForge 1.21.1 |
| Shader loader | Iris **1.8.1+** — required, no OptiFine support |
| GPU (reference) | GTX 750 Ti |

> Supported Minecraft versions follow the versions the Iris project itself supports with Iris 1.8.1+.

> All screenshots were captured on a **GTX 750 Ti**.
---

## ROADMAP

### Shipped
- ✅ **v0.4 — Clouds Overhaul & Distant Horizons Compatibility**
- ✅ **v0.5 — Screen Space Reflections (SSR) Overhaul**
- ✅ **v0.6 — Water & Sky Overhaul**
- ✅ **v0.7 — End & Nether Overhaul**


### Planned
- **v0.8 — Fog Overhaul and General Effects**
- **v0.9 — Colors**
- **v0.95 — Shader Revision**
- **v1.0 Release - Listed Mods Integrations**
### Ongoing Improvements
- Fix persistent Distant Horizons LOD plane artifacts.
- Fix EpicFight Model

## Cinematic Experience

yDream has one cohesive style — but it's extremely customizable.

**Ten color schemes** shift the entire palette (sky, light, sunsets, night, aurora):

- Golden Hour
- Arctic
- Neon Dusk
- Crimson Ember
- Pastel Dream
- Tropical Lagoon
- Violet Twilight
- Misty Forest
- Desert Gold
- Midnight Blue

Choose **Style default** to keep the shader's original palette.

---

### Colored Lighting (Iris 1.8.1+)

A true 3D voxel light field, built on Iris custom images and compute shaders. Light propagates block by block, respects walls and stays per-dimension. Every light source family has its own color and strength — soul and redstone sources are intentionally stronger — and the field also lights underwater surfaces. Requires **Iris 1.8.1+** (custom 3D images + compute shaders); this system is Iris-only and does not target OptiFine.

---

### Real Star Catalog

Instead of procedurally generated stars, yDream can render the actual night sky using the [HYG astronomical catalog](https://github.com/astronexus/HYG-Database) and the [IAU constellation lines](https://www.iau.org/IAU/Astronomy-FAQs/Constellations.aspx). Orion, the Big Dipper, Cassiopeia, the Southern Cross and 16 other famous constellations are drawn from real celestial coordinates, so they look the way they do from Earth.

The catalog covers the **500 brightest stars** (down to magnitude ~4) with accurate positions and apparent brightness.

---

## Compatibility

> Nerdy stuff ahead.
>
### Iris Additions (optional)

yDream is complete without [Iris Additions](https://github.com/SpacEagle17/IrisAdditions). With the mod installed you also get:

- **Live sliders.** `shaders/realtime.properties` lists 62 sliders and switches across water, sky, Nether, End and accessibility that apply while the world keeps rendering, with no pack reload. Any option read by a shader #if (layer switches, mood presets, structural toggles) stays out of that list, so a realtime change never recompiles a program.
- **Settings that travel.** The pack's settings are saved silently inside the screenshots you take; dropping such a screenshot, or a settings file, onto the shader pack screen imports them again.
- **Shorter tooltip delay** on option descriptions.

Without the mod the file is ignored: same pack, same defaults, same image.

### Distant Horizons

Distant Horizons is fully integrated across shadows, fog and temporal effects.

- **Shadow map for LOD terrain.** Distant LOD chunks receive real shadows from nearby terrain, with per-face normals and the same cloud-shadow mask as real chunks.
- **Sun occlusion.** A screen-space raymarch lets distant terrain cast shadows on near terrain, and near terrain cast shadows on distant terrain. Each direction can be toggled separately in the **Sun Occlusion** menu, with adjustable reach, softness and fade distances.
- **Smooth hand-off.** The transition between shadow-mapped chunks and screen-space LOD shadows is faded so no seam is visible.
- **Fog and clouds.** LOD depth occludes volumetric clouds, and DH water is correctly hidden under the cloud deck.
- **Temporal stability.** TAA and motion blur account for LOD depth, so distant terrain stays stable during movement.
- **Color match.** An optional desaturation and dim brings the flat LOD palette closer to textured terrain.

### Northstar planets (requires the Northstar mod)
Each of Mercury, Venus, Mars, the Moon and the orbital dimensions has its own atmosphere preset, sky colors, haze and sun size.

- **Moon** — sky colors, haze, neutral sunlight and a small shadow floor.
- **Mars** — tawny dust-haze sky with a blue aureole around the sun; adjustable dust optical depth and daylight strength; stars low on the horizon are dimmed by dust.
- **Venus** — dense, amber, cloud-filtered sky with a diffuse solar glow; adjustable cloud opacity and warm ground light.
- **Mercury** — very large apparent sun, with its own sky colors and haze.
- **Orbit** — planets and the sun drawn with their correct brightness from the NASA solar flux values; sun size scales with orbital distance; planet brightness and maximum brightness adjustable.

> Each planet can show or hide Northstar suns and clouds independently, and planet atmosphere presets can be turned off entirely.

---

## Performance

**Performance mode** trades a little detail for frame rate:

| Mode | Description |
|------|-------------|
| **Quality** | Full ray steps |
| **Balanced** | Moderate ray steps |
| **Fast** *(default)* | Reduced ray steps for clouds, reflections, godrays and AO |
| **Max FPS** | Maximum reduction for high refresh-rate play |

Fine-tuning sliders control cloud, godray, reflection and ambient occlusion detail, along with shadow quality and distance. Heavy experimental features (sun bounce light, global illumination) live under **Experimental** and cost extra frame rate.

**Anti-aliasing options:** temporal TAA/ATAA and SMAA 1x / T2x. SMAA uses standard lookup textures and fullscreen passes.

The Real Star Catalog can cause significant performance degradation

> Be careful, though, because as time goes on and this shader is updated, performance may start to decline.

---

## Dimensions

### Overworld
Everything described above.

### The Nether
- **Four Nether moods** with a strength slider: 0 Cinder Cathedral (preserves the v0.6 look), 1 Basalt Vein, 2 Soul Fen and 3 Crimson Forge. Moods tint fog, palette, glow and light without adding passes.
- **Biome grading** with smooth transitions: Basalt Deltas turn ashy grey, Warped Forest turquoise, Crimson Forest deep red dust and Soul Sand Valley a cold ghostly blue; fog density, ash and soul wisp weights follow the biome.
- **Dense charred fog and deeper shadows:** height fog, open/closed sky modes, ash, sigils, soul wisps, floating embers, breath cycle, adjustable star brightness and lower ambient fill with stronger contrast.
- **Thermal shimmer** near lava (composite pass, disabled by Reduce motion), **lava/magma pulse** in vanilla and Distant Horizons, and a **wet sheen** on basalt, blackstone, obsidian, soul soil, netherrack and quartz.
- **Pulsing light blocks:** glowstone and shroomlight pulse their emission and emitter tint, and ancient debris gets a warm pulsing ember tint; both hold steady with Reduce motion.
- **Fog parity** across vanilla chunks, Distant Horizons terrain/water and Voxy, with the same height-density and fog color contract.

### The End
- **Three End moods** with a strength slider: 0 Cosmic Indigo (default), 1 Violet Expanse and 2 Ash Horizon.
- **Cosmic indigo sky:** deep indigo/violet gradient, denser stars with silver-violet variation, indigo/violet nebula and veils, rifts and star silt. A **black-hole galaxy ring** with photon rim and tilted noisy swirl is available at quality 2+, with its own toggle and strength slider.
- **Dark abyss fog:** configurable mist density/ceiling, abyss start/depth and altitude-aware fog that closes into dark opaque indigo, shared by vanilla, Distant Horizons and Voxy.
- **Silver-violet light and sharper shadows:** silver-violet directional light with hemisphere-aware ambient fill, and a tighter shadow blur radius for cleaner shadow falls.
- **Three sky palettes** (Cosmic Indigo, Violet Abyss, Ash and Ember), sky depth, horizon glow, vertical heat and cool scene light.
- **Materials, portals and domain:** glassy Fresnel sheen on obsidian and portal frames, chalkier End stone, softer purpur/chorus highlights, pulsing ethereal glow on chorus, purpur, end rods and emissive blocks, and entity glow on ender pearls, eyes of ender, enderman eyes and end crystals; slow portal/frame star-dust bloom; central-island domain tint that never replaces the global atmosphere; optional final-image echo (off by default).
- **Accessibility:** **Reduce motion** freezes star twinkle, galaxy ring swirl/pulse, aurora veils, rifts, dust, terrain/entity pulses, echo and lava pulses and disables thermal shimmer; all pulses are slow (≤3 Hz).

---

<img src="https://raw.githubusercontent.com/neekometria/yDream/refs/heads/main/banner_3.png" alt="yDream Shaders banner" width="900">


# Credits & Licenses

yDream Shaders is built on the **MakeUp UltraFast** codebase by Javier Garduño ([github.com/javiergcim/MakeUpUltraFast](https://github.com/javiergcim/MakeUpUltraFast)), distributed under the GNU Lesser General Public License v3.0. The base architecture and several lower-level techniques come from that project.

Some of the code is inspired by work from:

## Astronomy data
- **HYG Database v4.1** — David Nash (AstroNexus). CC BY-SA 4.0.
  Source: https://github.com/astronexus/HYG-Database
  Modified: filtered to 500 brightest stars; RA/Dec converted to 3D vectors.

- **d3-celestial constellation lines** — Olaf Frohn. BSD-3-Clause.
  Source: https://github.com/ofrohn/d3-celestial

- **IAU constellation stick figures** — Alan MacRobert et al. CC BY 4.0.
  Source: https://www.iau.org/public/themes/constellations/

## Algorithms & code
- **Dave Hoskins — “Hash without Sine”** — MIT License.
  Source: https://www.shadertoy.com/view/4djSRW

- **SMAA** — Jorge Jimenez, Jose I. Echevarria, Belen Masia,
  Fernando Navarro, Diego Gutierrez. MIT License.
  Source: https://github.com/iryoku/smaa

## Academic references (conceptual)
- Brian Karis, “High Quality Temporal Supersampling”, SIGGRAPH 2014.

- Lasse Jon Fuglsang Pedersen, “Temporal Reprojection Anti-Aliasing in INSIDE”, GDC 2016.
> The temporal anti-aliasing resolve is conceptually based on Brian Karis’ “High Quality Temporal Supersampling” (SIGGRAPH 2014) and Lasse Jon Fuglsang Pedersen’s “Temporal Reprojection Anti-Aliasing in INSIDE” (GDC 2016). Implementation, reprojection, AABB clipping and age handling were written for yDream.

---
- Andrew Schneider & Nathan Vos, “The Real-Time Volumetric Cloudscapes of Horizon: Zero Dawn”, SIGGRAPH 2015.
- Sébastien Hillaire, “Physically Based Sky, Atmosphere & Cloud Rendering in Frostbite”, SIGGRAPH 2016.
> The volumetric cloud raymarch, erosion and multi-scatter lighting are inspired by Schneider & Vos (Horizon: Zero Dawn, SIGGRAPH 2015) and Sébastien Hillaire (Frostbite, SIGGRAPH 2016). The cloud-shadow projection and LOD occlusion were implemented specifically for yDream.




## Base codebase
- MakeUp UltraFast (see original project license).
- Gleam
---

## License & Usage

You can **use, modify and share** yDream under the **GNU Lesser General Public License v3.0** (see [`LICENSE`](LICENSE)), the same license MakeUp UltraFast uses.

If you redistribute it, please **keep the credit** to MakeUp UltraFast and Javier Garduño. You don't need to ask first — though I'd love to hear about it!

<p align="center"><strong>どんなマイクでも構いません！</strong></p>
