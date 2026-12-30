<p align="center"><a href="https://github.com/Abaans/hemoglyph/releases/latest"><img src="docs/images/hero.png" alt="hemoglyph. Native icon maker for humans and agents."></a></p>

<p align="center">
  <a href="https://github.com/Abaans/hemoglyph/releases/latest"><b>Download</b></a> ·
  <a href="docs/guide.md">Guide</a> ·
  <a href="skills/hemoglyph/SKILL.md">Agent skill</a> ·
  <a href="docs/benchmark.md">Benchmark</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

Hemoglyph draws icons from short text recipes. You draw an icon once, as lines on a 24 unit canvas. The engine works out the outline, filled and duo looks, every weight, the motion and the exports.

There is a native Mac app for humans and a command for agents. Both use the same engine and the same files, so you can fix by hand what an agent drew, and the other way round.

It comes with **10,431 icons**, and every one is animated. All of it is written in [Blood](https://blood-lang.org), with no web view and no other icon library. The Mac app is a 4 MB download.

![One recipe drawn in three looks and three weights](docs/images/looks.svg)

## The studio

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/studio-light.png">
  <img src="docs/images/studio-dark.png" alt="The studio, with the icon library on the left, the drawing in the middle and its settings on the right">
</picture>

- Draw with the pen, or with lines, rectangles, circles and dots. Drag any point.
- See every look and weight while you draw.
- Add motion from presets, then drag the keys on the timeline.
- Align, reorder, repeat and mirror layers.
- Import SVG files as editable shapes.
- When an agent changes the library on disk, the studio shows it at once.

## The command

```sh
hemoglyph new icons.gly --name acme

hemoglyph apply icons.gly --strict --json <<'GLY'
icon bell in=communication tags=notification,alert
  path M6.25 9a5.75 5.75 0 0 1 11.5 0c0 5 2 6 2 7.25H4.25c0-1.25 2-2.25 2-7.25z
  path M10 19.25a2.2 2.2 0 0 0 4 0
GLY

hemoglyph check icons.gly --json
hemoglyph sheet icons.gly -o sheet.png
hemoglyph build icons.gly -o dist --weights all
```

- `apply --strict` saves nothing while a recipe holds an error or breaks a rule of the family.
- `check` measures every icon: live area, gaps, line weight, balance, copies, and whether the folded path matches its layers. Each finding names a file, a line and a fix.
- `feel` follows an animation without drawing it, and says in words what a human would see and which laws of motion it breaks.
- `sheet` draws a labelled contact sheet, so an agent can look at its work.
- Every verb takes `--json` and answers with one object.

`hemoglyph guide` prints the whole language and workflow. To teach an agent, copy [`skills/hemoglyph`](skills/hemoglyph) into its skills folder.

## Icons that move

![Twenty animated icons](docs/images/motion.svg)

Motion is part of the recipe, and each move has the timing of the real thing: a struck bell swings, its clapper lags and the sound spreads, a dropped ball keeps half its speed, paper comes out of the slot. `hemoglyph check` warns when rain, sound or steam stands still beside something that moves.

An agent does not need a screen recording to check its work. `hemoglyph feel` follows points on every shape at 60 frames a second, straight from the recipe, and tests them against forces and the limits of the eye:

```text
rain: `line 8.5 17.25 7` goes back up by 2 units while it shows, and this is a thing that falls
gift: `path M4.75 11.75V18.5a2.5 …` is fixed to `rect 2.75 7.5 18.5` at rest and comes 2 units away from it at 483 ms
```

It catches broken motion. It does not know taste, and it does not know what a drawing shows.

The picture above is one SVG file made from the engine's own exports. It respects the reduced motion setting.

| Export | What you get |
| --- | --- |
| `svg` | Live strokes, or one clean outline with `--expand` |
| `motion` | Animated SVG with CSS, no script. `--play hover` or `--play press` makes it answer to the pointer |
| `png`, `apng` | Still and animated pixels at any size |
| `lottie` | Lottie JSON |
| `sprite` | One SVG file with a symbol for each icon |

## Install

**Mac app.** Download the zip from the [latest release](https://github.com/Abaans/hemoglyph/releases/latest) and move Hemoglyph to Applications. It needs macOS 14 on Apple silicon. The app is not notarized by Apple, so the first time macOS blocks it. Open System Settings, Privacy & Security, and choose Open Anyway.

**Command.** The app carries it:

```sh
ln -s /Applications/Hemoglyph.app/Contents/MacOS/hemoglyph /usr/local/bin/hemoglyph
```

**From source.** Install [Blood](https://blood-lang.org) 0.0.26, then:

```sh
git clone https://github.com/Abaans/hemoglyph && cd hemoglyph
blood build hemoglyph.cli.main --opt 1 --lto thin -o build/hemoglyph
scripts/app.sh
```

The command also builds on Linux. The studio is for the Mac only.

## How fast

Measured on an Apple M5 Pro with 18 cores. Median of 7 runs.

| Work | Time |
| --- | ---: |
| Check all 10,431 icons, and compare each with every other | 1.28 s |
| Work out 93,879 drawings, three looks in three weights | 1.32 s |
| The same, written to disk as 93,879 SVG files | 4.03 s |
| Draw 10,431 PNG files in memory at 96 px | 127 ms |

The 10,431 icons are different drawings. Looks and weights are never counted as icons. [The benchmark](docs/benchmark.md) has the method, the spread and the limits.

## Limits

- This is version 0.5. The recipe language may still change.
- SVG import skips style sheets, masks and gradients, and says so.
- The library leaves out logos and brand marks.
- Some drawings are weaker than others. [Tell us which](https://github.com/Abaans/hemoglyph/issues/new?template=icon.yml).

## License

[MIT](LICENSE), for the code and the icons. The name Hemoglyph and its mark identify this project, so give a fork its own.

Until version 0.3 this project was called Glyphemia. It is not related to the Hemoglyph interface package in [bloody-letters](https://github.com/EntasisLabs/bloody-letters).
