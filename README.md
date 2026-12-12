<a id="readme-top"></a>

<div align="center">

<h3 align="center">H3CK 3NG1NE</h3>

  <p align="center">
    A Friday Night Funkin' engine forked from P-Slice, built to run mods and characters from other engines.
  </p>
</div>

#### Made With
<img src="https://img.shields.io/badge/-HAXE-262626.svg?logo=haxe&style=for-the-badge">

## About

H3CK 3NG1NE is a fork of [P-Slice](https://github.com/Psych-Slice/P-Slice), which is itself a crossover between Psych Engine and newer versions of Friday Night Funkin' (V-Slice).

The goal is one engine that can load content made for the other popular engines, so players and modders don't have to convert everything by hand.

> **Status:** early development. The code compiles (type-checked against P-Slice) and the converters were tested on real Codename and V-Slice files, but it has **not been played in-game yet**. Expect bugs.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## What works so far

| Feature | Status |
|-|-|
| Psych mods | Native, through P-Slice |
| V-Slice characters (`data/characters/*.json`) | Converted on load |
| V-Slice charts (`data/songs/<id>/<id>-chart.json` + `-metadata.json`) | Converted on load with P-Slice's own converter |
| Codename characters (`data/characters/*.xml`) | Converted on load |
| Codename charts (`songs/<id>/charts/<diff>.json` + `meta.json`) | Converted on load (no BPM changes or gf notes yet) |
| Codename song audio (`songs/<id>/song/Inst.ogg`) | Found automatically |
| Custom States (`data/states/<Name>.hx`) | `ModState`, opened with `ModState.open('Name')` |
| Mod format detection | `H3ck.formatOf('mods/MyMod')` from scripts, not used automatically yet |

Still missing: songs from other engines showing up in Freeplay without a Psych week file, stages and scripts from other engines, BPM changes in Codename charts, an in-game credits menu.

Details and limits are in [docs/MODS.md](docs/MODS.md).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Building

H3CK 3NG1NE inherits P-Slice's build process, including its GitHub Actions workflow (desktop and Android builds).

### Dependencies
* git
* (Windows-only) Microsoft Visual Studio Community
* (Linux-only) VLC
* Haxe (4.3.6 or greater)

Head into the `setup` folder in the root of this repository and run the setup script:
- `Windows.bat` for Windows
- `Unix.sh` for Mac/Linux

Then run:
```sh
lime test <platform>
```
where `<platform>` is `windows`, `linux`, or `mac`.

Android builds come from the GitHub Actions workflow (`.github/workflows/main.yml`).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Credits

H3CK 3NG1NE would not exist without the work of other people and projects. Huge thanks to:

* **[P-Slice](https://github.com/Psych-Slice/P-Slice)**, the engine this project is forked from, and its contributors.
* **[Psych Engine](https://github.com/ShadowMario/FNF-PsychEngine)** by ShadowMario and contributors.
* **[Codename Engine](https://github.com/CodenameCrew/CodenameEngine)** by the CodenameCrew. Only its mod layout and file formats are supported here, no source code was copied.
* **[Friday Night Funkin'](https://github.com/FunkinCrew/Funkin)** by The Funkin' Crew Inc. and everyone behind V-Slice.
* **[hscript-iris](https://github.com/pisayesiwsi/hscript-iris)**, **[HaxeFlixel](https://haxeflixel.com/)** and the Haxe community.
* **[Claude](https://claude.ai)** by Anthropic, AI assistant that helped plan and write parts of this project.

The full list with licenses is in [THIRD_PARTY.md](THIRD_PARTY.md). If you think your work should be credited here and it isn't, please open an issue and it will be added.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the Apache License 2.0, same as P-Slice. See `LICENSE` for more information and `NOTICE` for attributions.
Files taken from other projects keep their original license and author notices.

<p align="right">(<a href="#readme-top">back to top</a>)</p>
