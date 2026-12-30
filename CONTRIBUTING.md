# Contributing

Thank you for helping. Icons, fixes and better words are all welcome.

## Set up

Install [Blood](https://blood-lang.org) 0.0.26. On macOS or Linux:

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
git clone https://github.com/Abaans/hemoglyph && cd hemoglyph
blood build hemoglyph.cli.main --opt 1 --lto thin -o build/hemoglyph
```

The studio builds on macOS: `scripts/app.sh` makes `Hemoglyph.app`. It needs the Xcode command line tools.

## Add or fix an icon

1. Read the drawing notes in [docs/guide.md](docs/guide.md#drawing-well).
2. Edit a file in `library/`, or send a recipe to `build/hemoglyph apply library --into <file>.gly`.
3. Run `build/hemoglyph check library --strict`.
4. Draw it with `build/hemoglyph sheet library --only <name> --looks outline,filled,duo` and put the picture in the pull request.

Draw your own work. We cannot take path data from other sets, or logos.

## Change the code

[AGENTS.md](AGENTS.md) lists the folders and the commands to run before you finish. It is written for agents and works for people too. Terms are in [GLOSSARY.md](GLOSSARY.md), and past decisions in [docs/adr](docs/adr).

Keep pull requests to one subject. Say what was wrong, what you changed, and how you know it works.

## Report a problem

Open an issue. For a drawing problem, include the recipe. `hemoglyph show <library> <icon>` prints it.
