# Mods from other engines

H3CK 3NG1NE reads content made for Psych, V-Slice and Codename. Psych files are always used first. The other formats are only tried when no Psych file exists, so existing Psych mods behave exactly as before.

## Characters

| Engine | Where | What happens |
|-|-|-|
| Psych | `characters/<name>.json` | Used as is |
| V-Slice | `data/characters/<name>.json` | Converted to a Psych character when the character is loaded |
| Codename | `data/characters/<name>.xml` | Converted to a Psych character when the character is loaded |

Notes
- Animation offsets keep the same sign in all three engines, so they are copied as they are.
- Positions can need small manual tuning, because each engine places sprites a bit differently.
- V-Slice `multianimateatlas` characters only load their main atlas.
- V-Slice characters have no health bar color, so grey is used. Set it in the character if you want another one.
- Codename `isPlayer`/`flipX` are mapped to Psych's `flip_x`.

## Charts

| Engine | Where | What happens |
|-|-|-|
| Psych | `data/<song>/<song>-<diff>.json` | Used as is |
| V-Slice | `data/songs/<song>/<song>-chart.json` and `<song>-metadata.json` | Converted with P-Slice's V-Slice converter; events are merged into the chart |
| Codename | `songs/<song>/charts/<diff>.json` and `songs/<song>/meta.json` | Converted to a Psych chart |

Codename converter
- "Camera Movement" events become `mustHitSection`. The camera starts on the first strumline, like in Codename.
- Note types are copied by name. Other events are passed through as Psych events.
- Not converted yet: BPM Change events, girlfriend strumline notes, more than 4 keys.
- Song folders with spaces (`winter horrorland`) are found even though Psych looks for `winter-horrorland`.

Song audio can be `songs/<song>/Inst.ogg` (Psych / V-Slice) or `songs/<song>/song/Inst.ogg` (Codename).

A converted song still needs an entry in a week or Freeplay list to show up in the menus. Listing songs from other engines automatically is on the roadmap.

## Custom States

A state written as a script. Put it in a mod:

```
mods/<your mod>/data/states/MyState.hx
```

and open it from any script or from code:

```haxe
ModState.open('MyState');
// optional data for the state
ModState.open('MyState', {level: 3});   // read it in the state as stateData
```

Callbacks you can define: `create`, `postCreate`, `update(elapsed)`, `postUpdate(elapsed)`, `stepHit(step)`, `beatHit(beat)`, `sectionHit(section)`, `destroy`.

Inside the script `state` (also `game`) is the state itself, so `add`, `remove`, `insert` and the other public members of the state work directly. `stateName`, `stateData`, `ModState` and `MusicBeatState` are also available, plus everything P-Slice already gives to HScript.

If the script is not found, the state shows a message and BACK returns to the main menu. See `example_mods/h3ck-demo` for a small working example.

Codename state scripts use a different scripting library and some different function names, so complex Codename states will not run unchanged yet. Simple ones that use Flixel objects, `add` and the callbacks above should.

## Mod format detection

```haxe
H3ck.formatOf('mods/MyMod'); // 'psych', 'vslice', 'codename' or 'unknown'
```

It looks at the folder layout and returns its best guess. It is available for scripts and tools, the engine does not depend on it.
