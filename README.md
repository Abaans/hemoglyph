<p align="center"><a href="https://hemoglyph.abaans.dev/"><picture>
  <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: light)" srcset="docs/images/hero-light.png">
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/images/hero.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/images/hero-light.webp">
  <img src="docs/images/hero.webp" alt="Hemoglyph. Blood pours from the half-drawn heart in the name, with glass icons floating around it. 10,431 animated icons, free for humans and AI agents.">
</picture></a></p>

<p align="center">
  <a href="https://github.com/Abaans/hemoglyph/releases/latest"><b>Download</b></a> ·
  <a href="https://hemoglyph.abaans.dev/">Website</a> ·
  <a href="docs/guide.md">Guide</a> ·
  <a href="skills/hemoglyph/SKILL.md">Agent skill</a> ·
  <a href="docs/benchmark.md">Benchmark</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

<p align="center"><a href="https://bloodbuilds.com/tools/hemoglyph?ref=badge"><img src="https://bloodbuilds.com/badge/hemoglyph/rank.svg" alt="Hemoglyph on BloodBuilds" height="28"></a></p>

**Hemoglyph is a free, open source icon maker for humans and AI agents.** It draws matching, animated icons from short text recipes and exports them as SVG, animated SVG, PNG, animated PNG and Lottie. You draw an icon once, as lines on a 24 unit canvas. The engine works out the outline, filled, duo and glass looks, every weight, the motion and the exports.

There is a native Mac app for humans and a command for agents. Both use the same engine and the same files, so you can fix by hand what an agent drew, and the other way round.

It comes with **10,431 icons**, and every one is animated. All of it is written in [Blood](https://blood-lang.org), with no web view and no other icon library. The Mac app is a 4 MB download.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/looks-light.svg">
  <img src="docs/images/looks.svg" alt="One recipe drawn in three looks and three weights">
</picture>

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

`hemoglyph guide` prints the whole language and workflow.

## For your agent

One line installs the command, the 10,431 icons and a skill that teaches your agents to use them:

```sh
curl -fsSL https://raw.githubusercontent.com/Abaans/hemoglyph/main/install.sh -o /tmp/hemoglyph.sh && sh /tmp/hemoglyph.sh
```

Then ask Claude Code, Codex, Cursor or Gemini CLI for an icon, in any project. The skill tells the agent to look in the library first, to draw what is missing, and to look at its own work before it calls an icon finished. If you have the command already, `hemoglyph skill install` adds the skill alone.

### Icons that match, every time

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/consistency-light.png">
  <img src="docs/images/consistency.png" alt="Ten icons drawn by an AI model one at a time, in a mix of styles, above the same ten from Hemoglyph, which match">
</picture>

Ask a model for one SVG and it may look fine. Ask for ten and the styles drift. The top row is one model, one prompt an icon, with the first answers unedited, except that dark lines turn light in dark mode. Nothing tells the model that they do not belong together.

With Hemoglyph the agent writes a recipe, and the engine measures it. `apply --strict` does not save an icon that breaks a rule of the family, on line weight, size, gaps, balance or motion. It names the line and the fix, and the agent tries again. The same recipe always gives the same file. Every icon comes in four looks and any weight, and it can move.

What a check cannot judge is whether a drawing looks like its name, so the skill makes the agent look at a sheet of its work.

### Headless, or over MCP

Every verb works without a window and never asks a question, so it fits a script, a build server or an agent. `bundled` stands for the icons that come with the command:

```sh
hemoglyph list bundled bell
hemoglyph render bundled bell --format motion --play hover -o bell.svg
```

`hemoglyph mcp` serves the same work as tools, on stdin and stdout. `icon_apply` is always strict, and `icon_sheet` hands the picture straight to the model.

```sh
claude mcp add hemoglyph -- hemoglyph mcp
codex mcp add hemoglyph -- hemoglyph mcp
```

Any other client takes the command `hemoglyph` with the argument `mcp`.

## Glass

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/glass-light.png">
  <img src="docs/images/glass.png" alt="Icons drawn as sheets of red glass on dark tiles">
</picture>

`--look glass` draws any of the 10,431 icons as sheets of coloured glass that bend what is under them and catch light on their edges. One rule makes them all, so nobody drew them twice. Any colour, with a tile or on nothing, still or moving:

```sh
hemoglyph render bundled coin-dollar --look glass --format apng --size 512 -o coin.png
```

The glass is drawn by [Liquid Blood](https://liquidblood.abaans.dev/), a renderer of our own that is also written in Blood.

## Icons that move

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/images/motion-light.svg">
  <img src="docs/images/motion.svg" alt="Twenty animated icons">
</picture>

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

**Command.** For macOS on Apple silicon and Linux on x86-64, with the icons and the [agent skill](#for-your-agent):

```sh
curl -fsSL https://raw.githubusercontent.com/Abaans/hemoglyph/main/install.sh -o /tmp/hemoglyph.sh && sh /tmp/hemoglyph.sh
```

What it installs, what it cannot do and how to remove it: [Is it safe?](https://hemoglyph.abaans.dev/safe/)

It writes to `~/.local`, and to the skills folders `~/.claude/skills` and `~/.agents/skills`. Put `HEMOGLYPH_SKILL=0` before `sh` to leave your agents alone. The Mac app carries the command too, at `Hemoglyph.app/Contents/MacOS/hemoglyph`.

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

## Questions

### What is Hemoglyph?

A free, open source icon maker with a native Mac app for humans and a command line tool and MCP server for AI agents. It comes with 10,431 animated icons under the MIT license, and it draws new ones that match them. It is written in the Blood programming language.

### How do I make animated SVG icons with Claude Code?

Install Hemoglyph with the [one line above](#for-your-agent). Then ask Claude Code in plain words, or name the skill:

```text
/hemoglyph Give my app 1,000 animated icons
```

Claude Code takes icons from the library when they are there and draws the ones that are missing. The same skill works for Codex, Cursor and Gemini CLI. [More on animated SVG icons](https://hemoglyph.abaans.dev/animated-svg-icons/).

### Why do AI-generated icons not match, and how do I fix it?

A model draws each SVG on its own, so line weight, size and corners drift from one icon to the next. Hemoglyph has the agent write a recipe instead. The engine draws it, measures it against the rules of the family, and refuses to save it until it fits. [More on making icons with AI](https://hemoglyph.abaans.dev/ai-icon-generator/).

### Can I use the icons in a commercial project?

Yes. The code and the icons are under the [MIT license](LICENSE). Keep its notice when you pass on copies.

### Do I need the app, or an AI agent?

Neither. The command works alone, and every release has the icons as a zip of ready SVG files.

### How do I get one icon as an animated SVG?

```sh
hemoglyph list bundled bell
hemoglyph render bundled bell --format motion --play hover -o bell.svg
```

The file moves with CSS and holds no script. Use `--format lottie` for Lottie JSON or `--format apng` for an animated PNG. [More on Lottie icons](https://hemoglyph.abaans.dev/lottie-icons/).

### Is there an MCP server for icons?

Yes, `hemoglyph mcp`. An agent can use it to search, draw, check, look at and export icons. See [Headless, or over MCP](#headless-or-over-mcp), or [the icon MCP server](https://hemoglyph.abaans.dev/icon-mcp-server/) on the website.

### Which systems does it run on?

The app needs macOS 14 on Apple silicon. The command runs on macOS on Apple silicon and on Linux on x86-64. There is no Windows version yet.

## Limits

- This is version 0.7. The recipe language may still change.
- SVG import skips style sheets, masks and gradients, and says so.
- The library leaves out logos and brand marks.
- Some drawings are weaker than others. [Tell us which](https://github.com/Abaans/hemoglyph/issues/new?template=icon.yml).

## License

[MIT](LICENSE), for the code and the icons. The name Hemoglyph and its mark identify this project, so give a fork its own.

Until version 0.3 this project was called Glyphemia. It is not related to the Hemoglyph interface package in [bloody-letters](https://github.com/EntasisLabs/bloody-letters).
