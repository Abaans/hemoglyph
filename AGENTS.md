# Working in this repository

Glyphemia is written in [Blood](https://blood-lang.org), version 0.0.26. Product code is Blood only: no other language, web view or icon library.

## Drawing icons

Run `glyphemia guide` or read [docs/guide.md](docs/guide.md). It holds the recipe language, the workflow and every finding code. The set lives in `library/`, one file per group of subjects.

After changing icons, run `glyphemia check library --strict` and look at a `glyphemia sheet`. A passing check does not mean the drawing reads as its name.

## Where things are

| Folder | Holds | May touch |
| --- | --- | --- |
| `engine/` | Recipes, geometry, looks, motion, exports, checks | Nothing outside memory |
| `store/` | Libraries on disk, builds | Files, threads |
| `cli/` | The `glyphemia` command | Files, threads, stdio |
| `studio/` | The window: `state` decides, `view` draws, `desk` talks to the system, `main` runs the loop | All of the above and the window |
| `library/` | The icon set | |

`engine/` declares no capabilities, and the compiler holds it to that. Keep it so.

## Before you finish

```sh
blood check .
blood test engine && blood test store && blood test cli && blood test studio
blood build glyphemia.cli.main --opt 1 --lto thin -o build/glyphemia
build/glyphemia check library --strict
build/glyphemia fmt library --check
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
