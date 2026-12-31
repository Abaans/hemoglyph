---
name: hemoglyph
description: Find, draw, animate, check and export icons with the hemoglyph command, so that every icon of a set follows the same design rules. Use when a page, app or document needs an icon, when asked to make an icon or an icon set, to animate one, to add to or change a .gly library, to turn SVG icons into editable recipes, or to export icons as SVG, PNG, animated SVG, animated PNG, Lottie or a sprite.
---

# Hemoglyph

Hemoglyph makes icons from recipes, which are plain text with one shape per line. You draw each icon once, as lines on a 24 unit canvas. The engine derives the outline, filled, duo and glass looks, every weight, the motion and the exports.

It runs without a window and never asks a question. Do not draw icon paths by hand or make them up as raw SVG when this command is here: a recipe is measured against the family rules before it is saved, and raw SVG is not.

If the command is missing, ask the user before you install it. This is the whole installation, for macOS on Apple silicon and Linux on x86-64:

```sh
curl -fsSL https://raw.githubusercontent.com/Abaans/hemoglyph/main/install.sh -o /tmp/hemoglyph.sh && sh /tmp/hemoglyph.sh
```

If `hemoglyph` is connected as an MCP server, the `icon_*` tools do the same work as the verbs below.

## When somebody just needs an icon

10,431 finished icons come with the command, and every one is animated. Look there first. `bundled` stands for that library wherever a verb asks for one:

```sh
hemoglyph list bundled bell
hemoglyph render bundled bell -o bell.svg
hemoglyph render bundled bell --format motion --play hover -o bell.svg
hemoglyph render bundled bell --look filled --weight bold --format png --size 256 -o bell.png
hemoglyph render bundled bell --look glass --format png --size 512 --color 1b6cff --bare -o bell.png
```

`glass` draws the icon as sheets of coloured glass. It is a picture, so it takes `png` and `apng` only. Without `--bare` it lies on a dark tile. `--color own` gives each group its colour, and `--color clear` makes clear glass.

Take every icon of one product from the same library, in one look and one weight. When the icon you need is not there, draw it in a library of your own, as below. `hemoglyph show bundled NAME` prints a recipe to start from.

Before you draw, run `hemoglyph guide` and read all of it. It holds the shapes, modifiers, finding codes and options. This page does not repeat them.

## The loop

1. **Find the library.** It is a `.gly` file or a folder of them. For a new one: `hemoglyph new icons.gly --name acme`.
2. **Learn the family.** Read the `library` block, run `hemoglyph list LIB WORDS` to see whether the icon exists, and `hemoglyph show LIB ICON` on two or three neighbours. Match how they are drawn.
3. **Apply.** Send recipes on stdin. With `--strict`, nothing is saved while they hold an error or break a family rule.

   ```sh
   hemoglyph apply icons.gly --strict --json <<'GLY'
   icon drawer in=objects tags=storage,cabinet
     rect 3.75 3.75 16.5 16.5 2.5
     line 3.75 12 20.25 12
     line 10 7.75 14 7.75
     line 10 16 14 16
   GLY
   ```

4. **Check.** `hemoglyph check LIB --json`. Each finding names a file, a line and a fix. Clear every error and warning: a family is held together by `check --strict`.
5. **Draw a sheet.** `hemoglyph sheet LIB --only WORDS -o sheet.png`.
6. **Look.** Open the PNG and view it. Ask of each icon: would somebody name it without the label? Does it weigh the same as its neighbours? Does the filled look still show the details? If not, go back to step 3.
7. **Move it as the thing moves.** Only when the thing has a motion of its own. Read "Moving well" in the guide. Say in one sentence what happens and why, then give every shape its part: held, driven, following or given off. Then run `hemoglyph feel LIB --only NAME,`: it says in words what a human would see move, in about a millisecond and without a picture. Compare that with your sentence, change the recipe, and run it again until they agree and no finding is left. Last, draw `hemoglyph sheet LIB --only NAME, --moments 12 --looks outline -o strip.png`, view it, and follow each part from left to right.
8. **Build.** `hemoglyph build LIB -o dist --weights all`. For one file, use `hemoglyph render`.

A passing check does not mean the drawing is right. Never call an icon finished before you have looked at it.

## Exit codes

0 is done. 1 means the recipes have errors, so read `findings`. 2 means the command could not run, so read `error`. With `--json`, stdout is always one JSON object.

## Family rules

- Do not change the `library` block to fix one icon. It changes every icon.
- Draw natural proportions, about 18.5 units on the longer side. The engine sizes every icon to look as large as the others.
- Follow "Drawing well" in the guide: corner radii by part, curves that flow, line ends that meet, solid small parts.
- Show a state with the shared signs: `use badge-plus over at=6.5,6`, `use mark-check`, `use slash over`.
- Leave 3 units between parallel lines, and never less than 2.5.
- Use whole, half and quarter units.
- Three to seven shapes, seen from the front. Show what names the thing and leave out the rest.
- Give every icon a group and two or more tags people would search for.
- Draw your own shapes. Do not copy path data from another icon set, and leave out logos.

## Pitfalls

- **Moving one part is not motion.** When a bell swings, its clapper follows and its sound spreads. When it rains, the drops fall. Go through every shape.
- **Order matters.** Draw the big shape first, then its details. The filled look decides what is solid and what is cut out from what already lies underneath.
- **Overlaps need `over`.** It clears a gap around the front shape. Without it, lines run into each other.
- **`apply` replaces the whole icon.** To edit, start from `show` and send every line back.
- **`mirror` runs last**, after `turn` and `at`, however you write the line.
- **`fit` ignores layers with `only=`.** It centers on what every look shows.
- **An open path stays a line** in the filled look. Add `body` when it should be solid.
- **`remove` and `rename` leave old exports behind.** Build into a fresh folder afterwards.
- **`import` adds no tags and skips some SVG features.** Read its warnings, compare a sheet with the original, and add tags.
