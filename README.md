<a id="readme-top"></a>

<!-- PROJECT SHIELDS (replace YOUR_USER with your GitHub username) -->
[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]
[![License][license-shield]][license-url]

<br />
<div align="center">

<h3 align="center">H3CK 3NG1NE</h3>

  <p align="center">
    A Friday Night Funkin' engine forked from P-Slice, built to run mods and characters from other engines.
    <br />
    <a href="https://github.com/YOUR_USER/H3CK-3NG1NE/issues">Report Bug or Request Feature</a>
    ·
    <a href="https://github.com/YOUR_USER/H3CK-3NG1NE/pulls">Create Pull Request</a>
  </p>
</div>

#### Made With
<img src="https://img.shields.io/badge/-HAXE-262626.svg?logo=haxe&style=for-the-badge">

## About

H3CK 3NG1NE is a fork of [P-Slice](https://github.com/Psych-Slice/P-Slice), which is itself a crossover between Psych Engine and newer versions of Friday Night Funkin' (V-Slice).

The goal is one engine that can load content made for the other popular engines, so players and modders don't have to convert everything by hand.

> **Status:** early development. Everything under "Roadmap" is a goal, not a finished feature.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Roadmap

- [ ] Rebrand the P-Slice fork as H3CK 3NG1NE
- [ ] Automatic mod format detection (Psych, V-Slice, Codename)
- [ ] Psych Engine mods and characters (native base through P-Slice)
- [ ] V-Slice mods and characters (adapter)
- [ ] Codename Engine mods and characters (adapter)
- [ ] Custom States support in mods (`ModState`-style loader, aiming for compatibility with each engine's scripted states)
- [ ] In-game credits menu
- [ ] GitHub Actions build for Android

All loaded content will be translated into one internal format, so the rest of the engine doesn't need to know which engine a mod came from.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Building

H3CK 3NG1NE inherits P-Slice's build process.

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

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Credits

H3CK 3NG1NE would not exist without the work of other people and projects. Huge thanks to:

* **[P-Slice](https://github.com/Psych-Slice/P-Slice)**, the engine this project is forked from, and its contributors.
* **[Psych Engine](https://github.com/ShadowMario/FNF-PsychEngine)** by ShadowMario and contributors.
* **[Codename Engine](https://github.com/CodenameCrew/CodenameEngine)** by the CodenameCrew, used as a reference for its mod structure and scripted states. Any code taken from it keeps its credit in the source and here.
* **[hscript-improved](https://github.com/CodenameCrew/hscript-improved)** by the CodenameCrew, a fork of HScript.
* **[Friday Night Funkin'](https://github.com/FunkinCrew/Funkin)** by The Funkin' Crew Inc. and everyone behind V-Slice.
* **[HaxeFlixel](https://haxeflixel.com/)** and the Haxe community.
* **[Claude](https://claude.ai)** by Anthropic, AI assistant that helped plan and write parts of this project.

If you think your work should be credited here and it isn't, please open an issue and it will be added.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the Apache License 2.0, same as P-Slice. See `LICENSE` for more information.
Files taken from other projects keep their original license and author notices.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

[contributors-shield]: https://img.shields.io/github/contributors/YOUR_USER/H3CK-3NG1NE.svg?style=for-the-badge
[contributors-url]: https://github.com/YOUR_USER/H3CK-3NG1NE/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/YOUR_USER/H3CK-3NG1NE.svg?style=for-the-badge
[forks-url]: https://github.com/YOUR_USER/H3CK-3NG1NE/forks
[stars-shield]: https://img.shields.io/github/stars/YOUR_USER/H3CK-3NG1NE.svg?style=for-the-badge
[stars-url]: https://github.com/YOUR_USER/H3CK-3NG1NE/stargazers
[issues-shield]: https://img.shields.io/github/issues/YOUR_USER/H3CK-3NG1NE.svg?style=for-the-badge
[issues-url]: https://github.com/YOUR_USER/H3CK-3NG1NE/issues
[license-shield]: https://img.shields.io/github/license/YOUR_USER/H3CK-3NG1NE.svg?style=for-the-badge
[license-url]: https://github.com/YOUR_USER/H3CK-3NG1NE/blob/master/LICENSE
