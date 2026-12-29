# Glyphemia guide

Glyphemia draws icons from recipes. A recipe is plain text: one icon, one shape per line. You describe the drawing once, as lines on a 24 unit canvas. The engine derives the outline, filled and duo looks, every weight, the motion and the exports. Nothing here asks a question or opens a window.

## The loop

```sh
glyphemia new icons.gly --name acme
glyphemia apply icons.gly --json <<'GLY'
icon bell in=communication tags=notification,alert
  path M6.25 10a5.75 5.75 0 0 1 11.5 0c0 5 2 6 2 7.25H4.25c0-1.25 2-2.25 2-7.25z
  path M10 20.25a2.2 2.2 0 0 0 4 0
GLY
glyphemia check icons.gly --json
glyphemia sheet icons.gly -o sheet.png
glyphemia build icons.gly -o dist --weights all
```

1. `apply` adds or replaces icons by name. It saves only when the checks find no errors.
2. `check` measures the drawings. Each finding has a `code`, a place, a `message` and a `fix`.
3. `sheet` draws icons with labels on one PNG. Look at it. Checks measure; they do not see whether a drawing reads as a bell.
4. Repeat until the sheet is right, then `build`.

Exit codes: 0 done, 1 the checks found errors, 2 it could not run. With `--json`, stdout is one JSON object.

## A library

A library is one `.gly` file, or a folder of them read together. One file starts with a `library` block, which sets the rules every icon shares.

```
library acme author=Acme license=MIT
  grid 24
  live 20
  weights light=1.25 regular=1.5 bold=2
  corners round
  cut 1
  gap 1.5
  dot 0.8
  digits 2
```

| Rule | Meaning |
| --- | --- |
| `grid` | Canvas side in units. |
| `live` | Ink stays inside a centered square this wide. |
| `weights` | Line widths by name. You draw at `regular`; heavier lines grow inward, so the outer size holds. |
| `corners` | `round` or `sharp` ends and joins. |
| `cut` | Cutout width in the filled look, as a multiple of the line width. |
| `gap` | Clear space around `over` layers, in units. |
| `dot` | Dot radius as a multiple of the line width. |
| `digits` | Decimal places in exports. |

## An icon

```
# A note that travels with the icon.
icon name in=group tags=word,word fit=auto
  shape numbers modifiers
```

Names use lowercase letters, digits and dashes. `;` separates shapes on one line. `#` starts a note. Coordinates start at the top left; y grows downward.

`fit` is optional. `auto` centers the ink. `circle`, `square`, `wide` and `tall` also scale it to a keyline of that shape. Lines keep their width.

### Shapes

| Shape | Written as |
| --- | --- |
| `line` | `x y x y ...`, open |
| `poly` | `x y x y x y ...`, closed |
| `rect` | `x y width height [radius]` |
| `circle` | `x y radius` |
| `ellipse` | `x y rx ry` |
| `arc` | `x y radius from to`, degrees clockwise from three o'clock, open |
| `dot` | `x y [radius]`, solid |
| `star` | `x y outer inner points` |
| `ngon` | `x y radius sides` |
| `gear` | `x y outer inner teeth` |
| `path` | SVG path data, all commands |
| `use` | the name of a `part` or another icon |

### Roles: what happens in the filled look

You draw lines. The filled look decides what to do with each layer, in order, from what is already inked under it:

| Where the layer lies | It becomes |
| --- | --- |
| A closed shape on empty canvas | `body`, a solid |
| A closed shape inside ink | `hole`, cut out |
| An open line inside ink | `cut`, cut out |
| An open line on empty canvas | `line`, stays a line |
| An open line crossing the edge of ink | `invert`, ink outside and cut inside |

This is right most of the time. When it is not, write the role as a modifier. Order matters: draw the big shape first, then its details.

An open `path` stays a line. Give it `body` when it should fill, such as an umbrella top.

### Modifiers

| Modifier | Effect |
| --- | --- |
| `body` `hole` `cut` `line` `invert` | Set the role. |
| `full` | Solid inside in every look. |
| `over` | In front: clears a gap around itself. Use it wherever shapes overlap. |
| `only=outline` | Appears in one look: `outline`, `filled` or `duo`. |
| `r=1` | Rounds the corners of `line`, `poly`, `star`, `ngon` and `gear`. |
| `w=0.75` | Line width as a multiple. `w=0` with `full` leaves only the surface. |
| `at=2,-1` | Moves it. |
| `scale=0.5` or `scale=-1,1` | Scales it about the pivot. |
| `turn=45` | Turns it, degrees clockwise. |
| `about=12,12` | The pivot. The middle of the canvas by default. |
| `repeat=8` | Copies spread evenly around the pivot. |
| `repeat=3 step=4,0` | Copies in a row. |
| `mirror=12` | Adds a reflection across the vertical line at x. |

### Parts

```
part folder
  path M3 7a2 2 0 0 1 2-2h4l2 2.5h8a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z

icon folder-plus in=files tags=new,directory
  use folder
  line 12 10.5 12 16
  line 9.25 13.25 14.75 13.25
```

A part is drawn once and used by name. It takes the same modifiers as a shape.

### Motion

Motion lines under the `icon` line move the whole icon. Under a shape, they move that shape.

```
icon bell in=communication tags=notification
  motion 1200
  path M6.25 10a5.75 5.75 0 0 1 11.5 0c0 5 2 6 2 7.25H4.25c0-1.25 2-2.25 2-7.25z
  play ring about=12,3
```

`motion 1200` loops every 1200 ms; `motion 600 once` plays once. Presets for `play`: `draw spin ring pulse beat bounce shake float blink pop nudge-up nudge-down nudge-left nudge-right`.

Or set keys yourself: `key turn 0:0 0.5:20 1:0 ease=inout about=12,3`. Properties: `turn` in degrees, `x` and `y` in units, `scale` and `fade` as multiples, `draw` from 0 to 1. Times run from 0 to 1. Eases: `linear in out inout back`. A shape turns and scales about its own middle unless `about` says otherwise.

## Drawing well

- Ink spans 2 to 22, so centerlines run from 2.75 to 21.25 at the regular weight.
- Match optical size: a circle has radius 9.25, a square runs from 3.75 to 20.25, a wide shape 2.75 to 21.25 by 5 to 19, a tall one the reverse.
- Put coordinates on whole, half or quarter units. Prefer whole and half for straight edges.
- Leave 3 units between parallel centerlines. 2.5 is the floor.
- Round outer corners by 2 to 2.5, inner ones by 1, tips by 0.5 to 1.
- Draw the thing people recognize, from its most telling side, with the two or three details that name it. Three to seven shapes is usual.
- Do not float dots or stubs that explain nothing. Do not write letters unless the letter is the idea.
- Keep one light source, one perspective: flat and frontal.
- Draw your own. Do not copy another set's path data, and leave out logos.

## Findings

| Code | Means |
| --- | --- |
| `syntax.*` `shape.*` `family.*` `name.*` `use.*` | The text cannot be read as meant. |
| `bounds.clip` | Ink runs off the canvas. |
| `bounds.live` | Ink runs past the live area. |
| `optical.center` `optical.small` | Off middle, or too small beside its neighbours. |
| `counter.closed` | An opening disappears at the heaviest weight. |
| `detail.tight` | Lines too close to tell apart. |
| `fold.mismatch` | The combined path does not match its layers. |
| `filled.empty` | The filled look came out blank. |
| `duplicate.exact` `duplicate.near` | Two icons draw the same, or nearly. |
| `meta.tags` `meta.group` | Search will not find it. |

## Verbs

| Verb | Does |
| --- | --- |
| `new FILE` | Starts a library. |
| `check LIB [--only WORDS] [--strict] [--fast]` | Reads and measures. |
| `list LIB [WORDS]` | Lists or searches names, tags and groups. |
| `show LIB ICON` | Prints one recipe; `--json` adds the SVG. |
| `apply LIB [--into FILE] [--dry-run] [--force]` | Upserts icons from stdin. |
| `remove LIB ICON...` | Removes icons nothing else uses. |
| `rename LIB FROM TO` | Renames, and updates every `use`. |
| `render LIB ICON [--format svg|motion|png|apng|lottie|path] [--look] [--weight] [--size] [-o FILE]` | Writes one file. |
| `build LIB [-o DIR] [--formats] [--looks] [--weights all] [--sizes]` | Writes everything, in parallel, with a manifest. |
| `sheet LIB [-o FILE] [--only] [--looks] [--size] [--columns] [--skip] [--limit] [--dark]` | Draws a labelled overview. |
| `import LIB SVG...` | Turns SVG files into editable recipes. |
| `fmt LIB [--check]` | Rewrites files in their canonical form. |
| `bench LIB [--runs] [--out DIR]` | Times each stage. |
