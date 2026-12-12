# Third-party code and credits

H3CK 3NG1NE is built on the work of the projects below. Keep this file updated whenever you copy code from somewhere.

| Project | Authors | License | How it is used here |
|-|-|-|-|
| [P-Slice](https://github.com/Psych-Slice/P-Slice) | Psych-Slice team | Apache-2.0 | This repository is a fork of it |
| [Psych Engine](https://github.com/ShadowMario/FNF-PsychEngine) | ShadowMario and contributors | Apache-2.0 | Base of P-Slice (comes through the fork) |
| [Friday Night Funkin'](https://github.com/FunkinCrew/Funkin) | The Funkin' Crew Inc. | Apache-2.0 for the code (game assets have their own terms) | V-Slice data formats; code comes through P-Slice |
| [Codename Engine](https://github.com/CodenameCrew/CodenameEngine) | CodenameCrew | Apache-2.0 (see their README for the extra credit rules) | Only the mod layout and file formats are supported (`data/states`, XML characters, chart JSON). No source code was copied |
| [hscript-iris](https://github.com/pisayesiwsi/hscript-iris) | crowplexus and contributors | see its repo | Scripting, through P-Slice |
| HaxeFlixel, OpenFL, Lime, Haxe | their authors | see each repo | Game framework, through P-Slice |
| [Claude](https://claude.ai) | Anthropic | n/a | AI assistant used for planning and writing parts of the code |

## Files copied from other projects

Write one line for every file you copy from another project. Keep the original copyright header in the file and add a short "modified by H3CK 3NG1NE" comment if you change it.

| File in this repo | Copied from | License | Notes |
|-|-|-|-|
| _(none yet)_ | | | |

## Files changed from P-Slice

These P-Slice files were modified and carry a `H3CK 3NG1NE: modified` comment (Apache-2.0 section 4b):

- `source/objects/Character.hx` (characters from V-Slice / Codename)
- `source/backend/Song.hx` (charts from V-Slice / Codename)
- `source/backend/Paths.hx` (Codename song audio folder)
- `source/psychlua/HScript.hx` (`ModState` and `H3ck` exposed to scripts)
- `Project.xml` (app title)
- `.github/workflows/main.yml` (artifact and cache names)
