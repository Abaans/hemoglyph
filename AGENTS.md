# Working in this repository

Hemoglyph is written in [Blood](https://blood-lang.org), version 0.0.26. Product code is Blood only: no other language, web view or icon library.

## Drawing icons

Run `hemoglyph guide` or read [docs/guide.md](docs/guide.md). It holds the recipe language, the workflow and every finding code. The set lives in `library/`, one file per group of subjects.

After changing icons, run `hemoglyph check library --strict` and look at a `hemoglyph sheet`. A passing check does not mean the drawing reads as its name.

## Where things are

| Folder | Holds | May touch |
| --- | --- | --- |
| `engine/` | Recipes, geometry, looks, motion, exports, checks | Nothing outside memory |
| `glass/` | The glass look: turns a drawing into sheets, which [Liquid Blood](https://github.com/Abaans/liquid-blood) draws | Threads |
| `store/` | Libraries on disk, builds | Files, threads |
| `cli/` | The `hemoglyph` command | Files, threads, stdio |
| `studio/` | The window: `state` decides, `view` draws, `desk` talks to the system, `main` runs the loop | All of the above and the window |
| `site/` | The [website](https://abaans.github.io/hemoglyph/). `live` is the pool of blood and every answer the page gives, `web` is that as WebAssembly, and the rest writes the pages | `web` memory, the rest files |
| `library/` | The icon set | |

`engine/` declares no capabilities, and the compiler holds it to that. Keep it so.

## Before you finish

```sh
blood check .
blood test engine && blood test glass && blood test store && blood test cli && blood test site/live && blood test studio
blood build hemoglyph.cli.main --opt 1 --lto thin -o build/hemoglyph
build/hemoglyph check library --strict
build/hemoglyph fmt library --check
```

- Fix the cause, not the finding. Do not loosen a check to make an icon pass.
- A change to geometry or exports needs a test that fails without it.
- Do not copy path data from another icon set, and do not add logos or brand marks.
- Numbers in the docs come from `scripts/bench.sh`. Measure again before you change one.

## Agent skills

### Issue tracker

Issues live in GitHub Issues. See [docs/agents/issue-tracker.md](docs/agents/issue-tracker.md).

### Triage labels

The five default labels. See [docs/agents/triage-labels.md](docs/agents/triage-labels.md).

### Domain docs

One context: `GLOSSARY.md` and `docs/adr/`. See [docs/agents/domain.md](docs/agents/domain.md).
