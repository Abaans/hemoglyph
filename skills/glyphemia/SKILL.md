---
name: glyphemia
description: Draw, edit, check and export icons with the glyphemia command. Use when asked to make an icon or an icon set, add to or change a .gly library, turn SVG icons into editable recipes, or export icons as SVG, PNG, animated SVG, animated PNG, Lottie or a sprite.
---

# Glyphemia

Glyphemia makes icons from recipes, which are plain text with one shape per line. You draw each icon once, as lines on a 24 unit canvas. The engine derives the outline, filled and duo looks, every weight, the motion and the exports.

Run `glyphemia guide` first and read all of it. It holds the shapes, modifiers, finding codes and options. This page does not repeat them.

If the command is missing and you are in the Glyphemia repository, build it:

```sh
blood build glyphemia.cli.main --opt 1 --lto thin -o build/glyphemia
```

## The loop

1. **Find the library.** It is a `.gly` file or a folder of them. For a new one: `glyphemia new icons.gly --name acme`.
2. **Learn the family.** Read the `library` block, run `glyphemia list LIB WORDS` to see whether the icon exists, and `glyphemia show LIB ICON` on two or three neighbours. Match how they are drawn.
3. **Apply.** Send recipes on stdin. With `--strict`, nothing is saved while they hold an error or break a family rule.

   ```sh
   glyphemia apply icons.gly --strict --json <<'GLY'
   icon drawer in=objects tags=storage,cabinet
     rect 3.75 3.75 16.5 16.5 2.5
     line 3.75 12 20.25 12
     line 10 7.75 14 7.75
     line 10 16 14 16
   GLY
   ```

4. **Check.** `glyphemia check LIB --json`. Each finding names a file, a line and a fix. Clear every error and warning: a family is held together by `check --strict`.
5. **Draw a sheet.** `glyphemia sheet LIB --only WORDS -o sheet.png`.
6. **Look.** Open the PNG and view it. Ask of each icon: would somebody name it without the label? Does it weigh the same as its neighbours? Does the filled look still show the details? If not, go back to step 3.
7. **Move it as the thing moves.** Only when the thing has a motion of its own. Read "Moving well" in the guide. Say in one sentence what happens and why, then give every shape its part: held, driven, following or given off. Then run `glyphemia feel LIB --only NAME,`: it says in words what a person would see move, in about a millisecond and without a picture. Compare that with your sentence, change the recipe, and run it again until they agree and no finding is left. Last, draw `glyphemia sheet LIB --only NAME, --moments 12 --looks outline -o strip.png`, view it, and follow each part from left to right.
8. **Build.** `glyphemia build LIB -o dist --weights all`. For one file, use `glyphemia render`.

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
