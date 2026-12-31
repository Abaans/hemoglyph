# Hemoglyph guide

Hemoglyph draws icons from recipes. A recipe is plain text: one icon, one shape per line. You describe the drawing once, as lines on a 24 unit canvas. The engine derives the outline, filled and duo looks, every weight, the motion and the exports. No command here asks a question or opens a window.

## The loop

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

1. `apply` adds or replaces icons by name. Run `list icons.gly bell` first to see whether the name, or the thing under another name, is already there. It checks what you sent, and saves only when it finds no errors. With `--strict` it saves only when there are no warnings either, so nothing that breaks a family rule gets in. Use it for every icon that is meant to last.
2. `check` measures the whole library and compares every icon with every other. Each finding has a `code`, a `file` and `line`, a `message` and a `fix`. A place in a message is in recipe units, after `at=`, `turn=` and `scale=` have moved the shape. For icons just sent to `apply`, `file` is `stdin` and lines count from the top of what you sent.
3. `sheet` draws icons with labels on one PNG. Look at both looks: `--looks outline,filled`. Checks measure. They do not see whether a drawing reads as a bell.
4. When it moves, run `feel`. It follows every part through the loop and tells you in words what a human would see, with no picture to look at. Then look at the motion once: `sheet --moments 12` draws each moving icon at twelve moments. See [Moving well](#moving-well).
5. Repeat until the sheet is right, then `build`.

`--only` takes words that every icon must match, or a list of names with commas: `--only bell,lock,`. `sheet`, `check` and `build` all take it.

To change an icon, print its recipe with `show`, edit the text, and send it back through `apply`. The whole icon is replaced, so send every line of it.

### Exit codes and JSON

| Exit | Means | Read |
| --- | --- | --- |
| 0 | Done. | |
| 1 | The recipes have errors. With `check --strict` or `apply --strict`, or warnings. With `fmt --check`, or a file would change. | `findings` |
| 2 | It could not run: a wrong argument, a missing file, a folder it cannot write. | `error` |

With `--json`, stdout is one JSON object whatever happens. `ok` is true when the exit code is 0. A command that stopped gives `error`, which names the problem and the fix, and `findings`. Without `--json`, problems with the command go to stderr. Notes, the mildest findings, are only listed in JSON.

## A library

A library is one `.gly` file, or a folder of them read together. One file holds the `library` block, which sets the rules every icon shares. A second block is an error. Every icon name is used once across the folder.

```gly
library acme author=Acme license=MIT
  grid 24
  live 23
  size 19
  weights light=1.25 regular=1.5 bold=2
  detail 0.8
  corners round
  radius 0.8
  bends smooth
  cut 0.8
  gap 1.25
  dot 0.8
  digits 2
  motion some
```

| Rule | Meaning |
| --- | --- |
| `grid` | Canvas side in units. |
| `live` | Ink stays inside a centered square this wide. |
| `size` | How wide a plain circle comes out. Every other shape is sized to look as large as that circle. `0` draws shapes exactly as written. |
| `weights` | Line widths by name. You draw at `regular`, or at the middle one when none has that name. Heavier lines grow inward, so the outer size holds. |
| `detail` | Width of the finest lines inside a closed shape, as a multiple of the line width. |
| `corners` | `round` or `sharp` ends and joins. |
| `radius` | The share of a written corner radius that is drawn. |
| `bends` | `smooth` corners ease into their turn. `plain` corners are arcs. |
| `cut` | Width of a cutout that parts a solid in the filled look, as a multiple of the line width. |
| `gap` | Clear space around `over` layers, in units. |
| `dot` | Dot radius as a multiple of the line width. |
| `digits` | Decimal places in exports, 0 to 4. |
| `motion` | `every` makes `check` warn about an icon that stands still. `some` leaves it to you. |

Every rule is optional and has the value shown above. `new` also writes the signs that states share, listed under [Parts](#parts). `apply` never changes the `library` block. Edit it in the file, then run `check`, because a rule changes every icon.

## An icon

```gly
# A note that travels with the icon.
icon badge in=shapes tags=label,round fit=auto
  circle 12 12 9.25
  line 8 12 16 12
```

The first line is `icon`, a name, then `in=group`, `tags=word,word` and `fit=`, all optional. Each indented line is a shape: its word, its numbers, its modifiers.

Names use lowercase letters, digits and dashes. Attributes hold no spaces. `;` separates shapes on one line. `#` starts a note. Coordinates start at the top left, and y grows downward.

The engine sizes every icon: a square comes out smaller than a circle, a wide card wider, a tall phone taller, so that all look equally large. So draw natural proportions and do not stretch a thing to fill the canvas. The first layer sets the size when it is most of the drawing. A drawing may sit up to half a unit off the middle on purpose.

`fit=auto` centers the ink exactly. `fit=drawn` turns sizing off, for a thing that is meant to be small. `fit=circle`, `fit=square`, `fit=wide` and `fit=tall` scale to a keyline of that shape instead. Lines keep their width. `fit` measures the layers that every look shows and ignores layers with `only=`, so all looks stay in the same place.

### Shapes

| Shape | Written as |
| --- | --- |
| `line` | `x y x y ...`, open |
| `poly` | `x y x y x y ...`, closed |
| `rect` | `x y width height [radius]` |
| `circle` | `x y radius` |
| `ellipse` | `x y rx ry` |
| `arc` | `x y radius from to`, degrees clockwise from three o'clock, open |
| `dot` | `x y [radius]`, solid. Without a radius it follows the line weight. |
| `star` | `x y outer inner points` |
| `ngon` | `x y radius sides` |
| `gear` | `x y outer inner teeth` |
| `path` | SVG path data, all commands |
| `use` | the name of a `part` or another icon |

One of each:

```gly
icon shapes-lines in=samples tags=line,arc
  line 3 5 12 3 21 5
  arc 12 13 7 0 180
  ellipse 12 13 3 2

icon shapes-closed in=samples tags=poly,rect
  rect 3 3 18 18 3
  poly 7 16 12 8 17 16 r=1

icon shapes-round in=samples tags=gear,dot
  gear 12 12 9.25 7 8 r=1
  dot 12 12

icon shapes-points in=samples tags=star
  star 12 12.6 9.6 4.6 5 r=1

icon shapes-sides in=samples tags=hexagon
  ngon 12 12 9.25 6 r=1.5
  path M9 12l2 2 4-4
```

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

What this means in practice:

- A `dot`, or any closed shape, on top of a solid becomes a hole in it. Buttons and eyes work without a role.
- For a bar thicker than a line, use a `rect` or `poly` with `full w=0`. A line with a large `w=` has a large round end, which sticks out of the line it meets.
- A layer with the role `line` disappears where it lies on a solid. Use `cut` there.
- `over` clears whatever came before it. Put what lies in front last, and draw the parts that must not be cleared, such as the arms that hold an oar, after it.
- A detail that only confuses the solid gets `only=outline`. When the filled look needs its own drawing, give the outline version `only=outline,duo` and add `only=filled` layers.

A cut that stops at the edge of a solid runs on past it by about a line width. Otherwise a thin sliver of ink would stay at the edge. So a line from side to side splits the solid in two, and you do not need to overshoot by hand:

```gly
icon drawer in=objects tags=storage,cabinet
  rect 3.75 3.75 16.5 16.5 2.5
  line 3.75 12 20.25 12
```

### Modifiers

| Modifier | Effect |
| --- | --- |
| `body` `hole` `cut` `line` `invert` | Set the role. |
| `full` | Solid inside in every look. One `full` inside another cannot be seen: use `cut` for the inner one. |
| `over` | In front: clears a gap around itself. Use it wherever shapes overlap. |
| `only=outline` | Appears only in the looks you name: `outline`, `filled`, `duo`, or two of them, as in `only=outline,duo`. The glass look follows `filled`. |
| `glass=front` | How the layer lies in the glass look. See [The glass look](#the-glass-look). |
| `r=1` | Rounds the straight corners of `line`, `poly`, `star`, `ngon`, `gear` and `path`. On `rect` it means the same as the fifth number. |
| `w=0.75` | Line width as a multiple. |
| `at=2,-1` | Moves it. |
| `scale=0.5` or `scale=-1,1` | Scales it about the pivot. |
| `turn=45` | Turns it, degrees clockwise. |
| `about=12,12` | The pivot. The middle of the canvas by default. |
| `repeat=8` | Copies spread evenly around the pivot. |
| `repeat=3 step=4,0` | Copies in a row. |
| `repeat=3 step=4,0 stagger=.3` | Each copy moves this much later in the loop than the one before. |
| `inside=0,0,24,12` | While it moves, the layer shows only inside this box, given as left, top, right, bottom. |
| `held` | Stands still on purpose while the rest moves. It turns off `motion.left` for this layer. On a `use` line it also stops the motion the used icon brings. |
| `apart` | Comes off what it touches in real life, as a lid or a pressed key does. It turns off `feel.loose` for this layer. |
| `mirror=12` | Adds a reflection across the vertical line at x. |

Placement runs in one fixed order, however you write it: `scale`, `turn`, `at`, `repeat`, then `mirror`. So `mirror` reflects the shape after it was turned:

```gly
icon wings in=shapes tags=roof,pair
  line 14 8 20 8 turn=30 about=14,8 mirror=12
  line 12 4 12 20
```

`w=0` takes the line away and leaves the surface. With `full`, that surface is solid in every look. Without `full`, the outline look shows nothing of the layer, while the filled look still fills it. SVG shapes that have a fill and no stroke are imported as `full w=0`.

An icon needs something in the outline look. If every layer has `only=filled`, `check` reports `icon.empty`.

### Parts

```gly
part folder
  path M3 7a2 2 0 0 1 2-2h4l2 2.5h8a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z

icon folder-star in=files tags=favorite,directory
  use folder
  star 12 13.5 3 1.4 5 r=.4 full w=0
```

A part is drawn once and used by name. It takes the roles, `over`, `only=`, `w=` and every placement modifier. `full` and `r=` belong on the shapes inside the part. A new library holds these parts. Use them for every state, so that the same state looks the same everywhere:

| Part | For |
| --- | --- |
| `badge-plus` `badge-minus` `badge-check` `badge-x` `badge-lock` | A state in the corner: `use badge-plus over at=6.5,6`. |
| `mark-plus` `mark-minus` `mark-check` `mark-x` | The same signs in the middle of a circle, shield or clipboard. |
| `slash` | Off or not available: `use slash over`, last. |

When a part and an icon share a name, `use` means the part. Changing a part changes every icon that uses it.

### Motion

Motion lines under the `icon` line move the whole icon. Under a shape, they move that shape.

```gly
icon alarm in=communication tags=notification
  motion 1600
  path M6.25 9a5.75 5.75 0 0 1 11.5 0c0 5 2 6 2 7.25H4.25c0-1.25 2-2.25 2-7.25z
  play ring by=11 about=12,3
  path M10 19.25a2.2 2.2 0 0 0 4 0
  play ring by=20 about=12,3 delay=.05
```

`motion 1200` loops every 1200 ms. `motion 600 once` plays once. Without a `motion` line it loops every 1000 ms.

`play` names a move. Each one already has the timing of the real thing, so pick it by what happens, and not by how it looks:

| What happens | Moves |
| --- | --- |
| It hangs or stands on a pivot | `swing` goes back and forth for ever. `ring` is struck and dies out. `sway` bends in the wind from its foot. |
| It turns on an axle | `spin` runs. `tick` goes in steps, as a clock hand does: `times=12`. |
| It is flat and turns over in space | `flip` turns once about an upright axis and rests: a coin, a card, a sign, a logo. `tumble` does it about a level axis. The far side is the mirror image. |
| It is hit, dropped or pushed | `strike` lifts slowly, falls fast and recoils. `bounce` keeps half its speed each time. `press` goes down and comes back. `shake` rattles and settles. `vibrate` buzzes and rests. `wobble` is soft and jiggles. |
| It gives something off | `stream` runs past at one speed: rain, sand, speed lines. `drip` grows, lets go and falls faster and faster. `drift` floats down: snow, leaves. `rise` goes up and thins out: steam, smoke, bubbles. `radiate` spreads from its source: sound, signal, heat. `burst` flies out and drops: confetti, sparks. |
| It lives or burns | `beat` for a heart. `breathe` for lungs. `flap` for wings, folded about the body. `wink` for eyelids. `flicker` for a flame, from its foot. |
| It shines | `blink` for a lamp. `flash` for lightning. `twinkle` for a star. |
| A line is drawn | `draw` writes it. `flow` runs along it and leaves again: wind, water, current, a route. |
| It only points | `nudge-up` `nudge-down` `nudge-left` `nudge-right` `float` `pulse` `pop`. |

A move takes these, in any order:

| Word | Meaning |
| --- | --- |
| `by=` | How far. Degrees for a turn, units for a distance, and a direction as `by=-1.5,3.5`. For `pulse` `beat` `breathe` `flap` `twinkle` `radiate` it is the smallest size, as in `by=.9`. For `flicker` and `wobble` it is the share it stretches, as in `by=.15`. A minus sign turns the other way: `spin by=-360`. |
| `about=` | The pivot or the source, as `about=12,3`, or a side of the shape: `about=top`, `bottom`, `left`, `right`. The point is a place on the canvas, also when the shape has a `turn=`. Copies made with `repeat=` each turn on their own middle unless you give `about=`. To turn a whole ring, name its middle: `play spin about=12,12`. |
| `delay=` | How much later in the loop it runs, from 0 to 1. The loop stays whole. |
| `during=` | The share of the loop it takes, as `during=.4,.9`. It holds still before and after. This is how one thing causes the next: the drop lands at .4, the ring spreads from .4 on. |
| `times=` | How often in one loop. A quick flame can so burn on a slow balloon. |

How far they go by themselves: `ring` 16 degrees, `swing` 12, `sway` 5, `strike` -20, `spin` and `tick` 360. `float` 1.25 units up, `press` 1 down, `shake` 1.5, `vibrate` .6, `bounce` 3.5 up, `stream` and `drift` 4 down, `drip` 5 down, `rise` 3.5 up, `burst` 1.5 of fall, every `nudge` 2. A turn above zero is clockwise, so the head of a hammer that points left goes up with a plus and one that points right with a minus.

Several `play` lines under one shape add up. The first is the outermost. Things that move together are easiest as one `part`, placed with `use` and moved once.

What comes out of something, or goes into it, needs an edge to pass. `inside=` is that edge: toast in a slot, paper in a printer, the sun behind the horizon. The box is in the numbers of the drawing and does not move with the layer. Put its side on the centerline of the line the thing disappears behind, and let it hold the whole shape at rest:

```text
line 2.75 16.5 21.25 16.5
path M7 16.5a5 5 0 0 1 10 0 body inside=0,0,24,16.5
key y 0:5.75 .45:0:out 1:0
```

Or set keys yourself: `key turn 0:0 0.5:20 1:0 ease=sine about=12,12`. Properties: `turn` in degrees, `x` and `y` in units, `scale`, `wide`, `tall` and `fade` as multiples, `draw` from 0 to 1, and on to 2 as the line leaves again. Times run from 0 to 1. `about=` and `delay=` work as above. Eases: `linear in out inout back sine fall throw hold`. A key can have its own, which leads up to it: `key y 0:0 .4:-3:throw .8:0:fall 1:0`. `throw` and `fall` are what gravity does on the way up and on the way down, `sine` is a spring or a pendulum, and `hold` jumps at the end. Jump only while nothing shows, faded out or outside `inside=`: `key y 0:0 .4:-12:in .45:12:hold .8:0:out 1:0`. A line under `draw` shows nothing before about .17.

`wide`, `tall`, `flap`, `flip` and `wink` turn a flat shape away from the eye. They move its points and draw the line afterwards, so the line keeps its width, as a bent wire does. At 0 the shape is seen edge on and one line is left of it. Below 0 you see its far side. So a line that grows from nothing with `wide` or `tall` starts as a dot: let it `fade` in over the first few hundredths, or use `draw`. Only `scale` makes the line thinner too, because the whole thing goes farther away.

An icon placed with `use` brings its own motion as soon as the icon that uses it has a `motion` line. A `part` brings none: move the `use` line instead.

The formats `motion`, `apng` and `lottie` need an icon that moves. `render` refuses a still icon, and `build` skips it for those formats.

## The glass look

`glass` is the fourth look. It draws an icon as sheets of coloured glass that lie on each other, bend what is under them and catch light on their edges. Every icon has it, without a change to its recipe.

```sh
hemoglyph render bundled coin-dollar --look glass --format png --size 512 -o coin.png
hemoglyph render bundled bell --look glass --format apng --color 1b6cff --bare -o bell.png
hemoglyph build icons.gly -o dist --looks glass --formats png,apng --sizes 128,512
```

Glass is made of light, so it is a picture: `png` and `apng` only. It lies on a dark tile, and `--bare` leaves the tile out and the background see-through.

`--color` says how a set is coloured, and every icon follows it:

| `--color` | Gives |
| --- | --- |
| `1b6cff` | One colour for all of them. Without it that is red |
| `own` | A colour for each group: nature is green, weather is blue |
| `clear` | No colour. The tile turns into frosted glass, and what you lay the picture on shows through |

One rule makes the sheets. Each solid is a sheet. Lines and dots on it share a lighter one. What the filled look cuts out becomes a nearly white sheet on top. Where sheets overlap, the edge below bends under the one above. An icon built on one plain shape, like a coin, a camera or a lock, gets that shape once more behind it from 40 pixels up, so it reads as thick glass. An icon of several solids does not: they already lie on each other. Neither does a pair of like parts, a deeply bent shape, or a shape with many signs on it. When that does not suit an icon, say so in the recipe with `glass=` on a shape:

| Word | Effect |
| --- | --- |
| `front` `back` | The sheet lies above or below all the others. Put what is really behind there: the arms of glasses, the shackle of a lock, the handle of a cup. |
| `deep` `thin` | A wide round edge and a long shadow, or a narrow edge and a short one. |
| `dark` `light` `white` | How much white is in the colour. A `dark` opening is a hole to look into. |
| `off` | The glass look leaves the shape out. |

Put several together with commas. On the `icon` line, `glass=one` leaves out the second sheet and `glass=two` asks for it:

```gly
icon token in=money tags=coin,cash glass=one
  circle 12 12 9.25
  circle 12 12 5 glass=deep,light
  line 12 9.5 12 14.5
```

`glass=` belongs to the shapes of the icon itself. Inside a `part` it does nothing: write it on the `use` line. It never changes another look.

## Drawing well

One hand draws the whole set. The engine keeps line width, corner shape, gaps and size the same. The rest is up to you.

**Choose the picture.** Before you write a line, say in five words what a stranger sees. Draw the thing people recognize, flat, from its most telling side. When a thing has no telling side, draw what it does or what it comes with: a gearshift is its shift pattern, confetti flies out of a cone, a firework is its burst. Compare with the nearest thing it could be taken for, and draw the difference large: an oar has a wide blade, a rocket has fins and a window. Keep the two or three details that name it and drop the others. Three to seven shapes is usual. Do not float dots or stubs that explain nothing. Do not write letters unless the letter is the idea.

**Keep real proportions.** A phone is 11 by 19, a card 19 by 14, a book 15 by 18. A drawing 18.5 units across on its longer side is a good start: 2.75 to 21.25 for a circle or a wide card, 3.75 to 20.25 for a square.

**Build from plain geometry.** Straight lines, circles and corners of one radius. Write coordinates on whole, half or quarter units. Mirror what is symmetric with `mirror=12`, so both sides are the same.

**Give the outline a character.** Boxes and circles joined by sticks look assembled. Once the parts stand, shape them: taper a handle, slope a shoulder, swell a grip, curve a back, let a neck run into a body in one curve. One or two such shapes name the thing, and the rest stays plain. Parts that join share a line and have no small step beside the joint. Everything touches or is clearly apart: nothing that should hold together floats.

**Let curves flow.** Where a curve goes on into another piece, both run in the same direction at the point they share. Where they do not, make it a clear corner of 20 degrees or more. A slight angle shows as a lump.

**End a line somewhere.** It ends on the centerline of the line it meets, or at least 3 units away from it. Two shapes share one line where they touch. They do not run side by side.

**Round by the size of the part.**

| Corner | Radius |
| --- | --- |
| Outside of a card, screen, box or building | 2.5 to 3 |
| A smaller body, such as a handle or a lid | 1.5 to 2 |
| A part inside | 1 |
| The tip of a triangle, arrow, leaf or flame | 0.5 to 0.75 |

**Leave air.** 3 units between parallel centerlines, never less than 2.5. An opening narrower than a line closes at the heaviest weight. When it does not fit, take a detail out.

**Make small parts solid.** A knob, a pupil, a wheel hub, a pushpin head, the stripe of a card: anything under about 4 units across is `dot`, or `full w=0`, and not a ring. A solid accent also tells a part from the body, as in the header of a calendar or the pocket of a wallet. Use one or two at most.

**Give people a body.** A whole person in action is a solid figure in every look, not a stick man. Limbs are `line w=1.4`, the trunk is `line w=2`, and the head is a `circle` of about 1.9 units with `full w=0`, a line's width clear of the shoulders. All arms start at one point and all legs at another. The trunk runs between the two and starts and ends 0.45 units inside them, so that no lump shows. Things the person holds or rides keep the normal line:

```text
icon walking in=people tags=person,pedestrian fit=auto
  circle 13.2 4.1 1.9 full w=0
  path M12 9.2L11.5 13 line w=2
  path M11.4 13.4L14.4 16.6 15.3 20.6 line w=1.4 r=.5
  path M11.4 13.4L10.4 17 7.8 20.6 line w=1.4 r=.5
  path M12.1 8.8L8.9 9.7 8.1 13.1 line w=1.4 r=.5
  path M12.1 8.8L14.4 11.3 17.2 12.4 line w=1.4 r=.5
```

**Put things in front with `over`.** Only for a separate thing that covers another: a badge, a hand holding a card, a second window. Parts of one object join without a gap: they share a line. Where the filled look should still tell them apart, run a cut along that line with `cut only=filled`.

**Make the filled look read by itself.** The body is solid and the details are cut out of it. The gaps between solid parts are as wide as a line. Cuts part a solid cleanly or lie well inside it: keep 1.5 units of ink between a cut and any edge or other cut, and do not let two cuts run together in a point. Side by side parts, such as fingers, are separate solids with a gap between them. A shape that only an outline can tell needs a role or an `only=filled` layer.

**Keep the subject in the filled look.** Round holes in a block could be anything. Keep what names the thing: its silhouette, a ring instead of a hole (`circle 12 8 2.5 cut`), a cut where one part ends and the next begins. A line that crosses from ink to canvas and swaps color is hard to read. End it at the edge, or give it `over`.

**Look like the neighbours.** The same thing has the same shape in every icon: take it from a `part`, or `use` the icon itself. Before you draw a cloud, a person or a hand, run `list` and see how the set draws it.

Draw your own. Do not copy another set's path data, and leave out logos.

## Moving well

People know how things move before they know what they are looking at. A drawing that slides or fades where the real thing would swing or fall looks broken, however smooth it is. So work it out from the thing, and never start with a list of moves.

**Say what happens, in one sentence, with its cause.** "Someone struck the bell, so it swings on its hook, the clapper follows late, and the sound spreads." "Drops fall out of the cloud." If you cannot name the cause, ask what the thing is for, and show that. A thing with no motion of its own shows what happens when somebody uses it: a lid lifts, a button goes down, a page turns. A plain sign shows its meaning once and rests: an arrow goes a little way in its direction, lines of text are set one after another. A thing that only stands there shows what happens in it: lights go on in the windows, smoke leaves the chimney. The same state, such as a plus in the corner, moves the same way in every icon.

**Go through every shape and give it a part:**

1. *Held.* What is bolted down, stands on the ground or carries the rest does not move: the cloud, the lamp base, the axle, the dial.
2. *Driven.* What the cause moves. Put its pivot where the real hinge, hook, axle or foot is. Everything rigidly joined to it gets the same line, so it does not come apart.
3. *Following.* What hangs loose, such as a clapper, a tail, a tassel or liquid. It does what the driven part does, a little later and a little farther: the same move with a larger `by=` and `delay=.05`.
4. *Given off.* Rain, sound, steam, sparks, light, speed lines. It leaves its source, goes away from it and is gone. It never stands still beside a thing that moves, and never slides back.

**Get the forces right.**

- Falling speeds up and rising slows down. Use `drip`, `bounce`, or the eases `fall` and `throw`. Rain and snow fall at one speed.
- A swing passes the middle fast and stops at the ends. As it dies down the angle shrinks, and the time does not.
- Small and light is quick, large and heavy is slow. A wing 300 ms, a bell 450, a hanging lamp 1400, a ship 3000 for once back and forth. `motion` is the whole loop, so a `ring` with three swings and a rest is about 1600.
- Slow before fast: a hammer is lifted for longer than it falls. After a hit there is a small recoil.
- Things that touch stay in touch: a wheel turns as far as it rolls, meshed gears turn against each other, a lid stays on its hinge.
- Only soft things squash.

**Do not move as one.** Several drops, sparks or bubbles have different delays, uneven ones: `0`, `.4`, `.7`. Waves from one source start one after the other from the inside out: `0`, `.12`, `.24`. Copies in a row can do it with `stagger=`.

**Keep it clear at a glance.** One cause at a time. A quiet moment before it repeats, except for what never stops. At rest, and to people who asked for less motion, the plain drawing is shown, so draw that first.

```gly
icon rain in=weather tags=cloud,shower
  motion 900
  path M7.5 15a4 4 0 0 1-.4-8 5.5 5.5 0 0 1 10.6 1.2A3.4 3.4 0 0 1 17.25 15z
  line 8.5 17.5 7.25 20.5
  play stream by=-1.5,3.5
  line 12.75 17.5 11.5 20.5
  play stream by=-1.5,3.5 delay=.4
  line 17 17.5 15.75 20.5
  play stream by=-1.5,3.5 delay=.7
```

**Then let it be felt.** `hemoglyph feel icons.gly --only rain,` takes about a millisecond and draws nothing. It follows points on every shape at 60 frames a second, and answers with what a human would see:

```text
rain, 900 ms
  `line 8.5 17.25 7` travels 2.9 units down and left; shows for 80% of the loop, there from 100 ms, gone at 817 ms
```

Read each line against the sentence you began with. A part that is missing stands still. A wrong direction, pivot or order is there in words. The findings under it are laws of motion and limits of sight that the icon breaks. `check` gives the same findings. Change the recipe and run it again until the account is the sentence you meant.

It knows forces, joints, teeth, timing and a few things by name, such as rain, steam, bells and clocks. It does not know what the drawing shows, so a wing that beats like a door passes. For that, look once.

**Then watch it.** `hemoglyph sheet icons.gly --only rain, --moments 12 --looks outline -o strip.png` draws the icon at rest and then twelve moments of its motion. Follow each part from left to right. Does it come from somewhere and go somewhere? Does the pivot stay put? Do joined parts stay joined, and do parts stay clear of each other? Would a stranger say what is happening?

## Findings

| Code | Means |
| --- | --- |
| `syntax.*` `shape.*` `motion.*` `family.*` | The text cannot be read as meant. That line is left out of the drawing. |
| `shape.length` | A line of no length draws nothing with sharp corners. |
| `family.shared` | Two files have a `library` block. |
| `family.ignored` | `apply` was sent a `library` block, which it does not use. |
| `name.format` `name.duplicate` `name.shared` | Not a name, used twice in one file, or used in two files. |
| `use.missing` `use.cycle` | `use` names nothing, or ends up at itself. |
| `icon.empty` | The outline look shows nothing. |
| `bounds.clip` | Ink runs off the canvas. |
| `bounds.live` | Ink runs past the live area. |
| `optical.center` `optical.small` | Off middle, or too small beside its neighbours. |
| `counter.closed` | An opening disappears at the heaviest weight. |
| `detail.tight` | Lines too close to tell apart. |
| `corner.sharp` | A square corner in a round family. |
| `line.thin` | A line made too fine with `w=`. Keep it at 0.6 or more, or use `w=0`. |
| `path.kink` | A curve meets the next piece at a slight angle. |
| `joint.loose` | A line stops just beside the line it should meet. |
| `badge.own` | A state is drawn in its own way and not with the shared sign. |
| `size.drift` | `fit=drawn` leaves the icon much larger or smaller than the others. |
| `motion.left` | Rain, sound, sparks or steam stands still while the rest moves. |
| `motion.none` | A `motion` line, and nothing that moves. |
| `motion.still` | The icon stands still in a library that says `motion every`. |
| `motion.jump` | The loop does not end where it began. |
| `motion.clip` | The motion leaves the canvas. |
| `feel.still` | It moves too little to be seen. |
| `feel.unseen` | A plain circle turns, which looks like standing still. |
| `feel.teleport` | A part jumps between two frames while it shows. |
| `feel.blur` | A part crosses a third of the canvas in a tenth of a second. |
| `feel.strobe` | A wheel turns so fast for its spokes that it seems to run backwards. |
| `feel.flash` | Most of the icon flashes more than three times a second. |
| `feel.gone` | Nothing is left to see for a quarter of the loop. |
| `feel.bounce-off-air` | Something turns back at full speed at both ends, with nothing there to hit. |
| `feel.uneven-swing` | A thing that hangs does not keep its beat. |
| `feel.weightless` | A throw climbs at one speed. Real ones slow down toward the top. |
| `feel.odd-bounce` | A low bounce lasts too long, or a high one too short. |
| `feel.loose` | A line that is fixed to a shape comes away from it. |
| `feel.gears` | Meshed wheels turn the same way, or not as their teeth allow. |
| `feel.falls-up` `feel.sinks` | Rain rises, or steam sinks. |
| `feel.upside-down` | A bell or a lamp swings about a point below it. |
| `feel.backwards` | A hand of a clock runs backwards. |
| `feel.lockstep` | Drops or sparks move as one. |
| `fold.mismatch` | The combined path does not match its layers. |
| `ink.crumb` | A shape in front cuts a line almost to its end, and a scrap of ink is left over. |
| `filled.sliver` | A cut leaves a crumb, a thin bridge, a long needle or a hairline of ink in the filled look. |
| `duo.lost` | The duo look leaves out lines that the outline draws. Write `only=outline,duo` in place of `only=outline`. |
| `filled.empty` | The filled look came out blank. |
| `duplicate.exact` `duplicate.near` | Two icons draw the same in every look, or nearly the same. |
| `meta.tags` `meta.group` | Search will not find it. |
| `import.*` | Part of an SVG file was skipped, or read in a way that may be wrong. |

A file with lines that cannot be read is never rewritten, because saving would drop them. `apply`, `remove`, `rename`, `import` and `fmt` stop and list the lines. The exception is an icon you are replacing or removing: applying a good `bell` over a broken one is how to mend it.

## Verbs

| Verb | Does |
| --- | --- |
| `guide` | Prints this. |
| `new FILE [--name WORD]` | Starts a library, and its folder when there is none. |
| `check LIB [--only WORDS] [--strict] [--fast]` | Reads and measures. `--fast` only reads. |
| `feel LIB [--only WORDS] [--brief]` | Says what a human would see move, and what looks wrong about it. `--brief` leaves out the account. |
| `list LIB [WORDS]` | Lists icons, or those whose name, tags or group match every word, best first. |
| `show LIB ICON` | Prints the recipe of an icon or part. `--json` adds the file and the SVG. |
| `apply LIB [--into FILE] [--strict] [--dry-run] [--force]` | Adds or replaces icons and parts from stdin. `--strict` turns away warnings too. |
| `remove LIB ICON...` | Removes icons or parts nothing else uses. |
| `rename LIB FROM TO` | Renames an icon or part, and updates every `use`. |
| `render LIB ICON [-o FILE] [--format] [--look] [--weight] [--size] [--color] [--fps] [--play] [--expand]` | Writes one file, or text to stdout. |
| `build LIB [-o DIR] [--formats] [--looks] [--weights] [--sizes] [--only] [--fps] [--play] [--expand]` | Writes everything, in parallel, with a manifest. |
| `sheet LIB [-o FILE] [--only] [--looks] [--weight] [--size] [--columns] [--skip] [--limit] [--moments N] [--dark]` | Draws a labelled overview. `--moments` draws only icons that move, each at rest and at that many moments of its motion. |
| `import LIB SVG... [--group WORD] [--into FILE]` | Turns SVG files into editable recipes. |
| `fmt LIB [--check]` | Rewrites files in their canonical form. |
| `bench LIB [--runs N] [--out DIR] [--markdown]` | Times each stage. |
| `where` | Prints the folder of the bundled library. |
| `skill [install] [--project] [--force]` | Prints the agent skill, or writes it where agents look: `~/.claude/skills` and `~/.agents/skills`, or the same folders of this project. |
| `mcp` | Serves the verbs as tools over the Model Context Protocol, on stdin and stdout. |

Every verb takes `--json`, and `hemoglyph VERB --help` lists its options.

### The bundled library

10,431 icons come with the command. `bundled` stands for them wherever a verb asks for `LIB`, so look there before you draw: `hemoglyph list bundled bell`. It is for reading. To change one of its icons, print the recipe with `show bundled bell` and `apply` it to a library of your own. A command that was moved away from its library finds it through `HEMOGLYPH_LIBRARY`.

### mcp

One JSON-RPC message goes on each line. The tools are `icon_guide`, `icon_search`, `icon_show`, `icon_new_library`, `icon_apply`, `icon_check`, `icon_feel`, `icon_sheet`, `icon_render` and `icon_build`. Each runs the verb it is named for and answers with that verb's JSON. `icon_apply` and `icon_check` are always strict. `icon_sheet` answers with the picture too, and so does `icon_render` for a PNG when you name no `out`. Paths are read from the folder the server was started in.

### render

`--format` is `svg`, `motion`, `png`, `apng`, `lottie` or `path`. `--weight` is a weight name or a width in units. `--color` is six hex digits and colors `png` and `apng`. Glass also takes `own` and `clear`. The text formats use the color of the text around them. `--size` is in pixels, 96 for pictures and 240 for Lottie unless you say otherwise.

In a `motion` SVG, Chrome, Edge and Firefox bend the paths themselves. Safari cannot do that in CSS yet and scales the finished shape instead, so a line there thins while its shape is squeezed. PNG, APNG, Lottie and the app keep it even everywhere.

A plain SVG keeps live strokes where it can, so its `stroke-width` can still be changed. `--expand` folds them into one filled path. `--format path` prints that path's data alone.

`--play` says when a `motion` file moves. `loop` never stops. `hover` moves while the pointer or the keyboard focus is on the icon, or on the link or button around it. `press` moves while one of them is held down. Until then the plain drawing shows. Put the SVG inline in the page for this, because a browser sends no pointer to an `<img>`.

```sh
hemoglyph render icons.gly bell > bell.svg
hemoglyph render icons.gly bell --look filled --weight bold --expand -o bell-filled.svg
hemoglyph render icons.gly bell --format png --size 256 --color ff0055 -o bell.png
hemoglyph render icons.gly bell --format motion --play hover -o bell-hover.svg
```

### build

| Format | Written to |
| --- | --- |
| `svg` | `svg/outline/bell.svg` |
| `motion` | `motion/outline/bell.svg`, SVG with CSS animation |
| `png` | `png/outline-96/bell.png`, one folder per size |
| `apng` | `apng/outline-96/bell.png`, one folder per size |
| `lottie` | `lottie/outline/bell.json` |
| `sprite` | `sprite/outline.svg`, every icon as a `<symbol>` |

`--formats`, `--looks`, `--weights` and `--sizes` take lists with commas, such as `--formats svg,png --sizes 24,48`. The default formats are `svg,motion,sprite` in all three looks. Without `--weights` only the weight you draw at is written, in folders named for the look. With it, folders also carry the weight: `svg/outline-bold`. `manifest.json` lists the icons with their groups, tags and motion.

`build` overwrites its own files and removes nothing. After a `remove` or `rename`, build into a fresh folder.

### import

The file name becomes the icon name. The reader takes paths, basic shapes, groups, transforms, `viewBox`, and fill and stroke written as attributes or `style="..."`. It warns about what it passes over: `<use>`, `<style>` rules, masks, clips, text, images, gradients, opacity, percentages and units other than px. It adds no tags. Files it can read are saved even when others fail. Run `check` and look at a `sheet` afterwards.

### Several files

New icons and parts go to the last file of a folder, or beside the icons sent with them when those all live in one file, unless `--into arrows.gly` names another. A file that does not exist yet is made inside the library folder. Icons that already exist are replaced where they are. When two files share an icon name, `rename` and `remove` stop. Name one file as the library to change only that one.
