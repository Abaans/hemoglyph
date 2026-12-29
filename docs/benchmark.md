# Benchmark

This page says how long Glyphemia takes, how it was measured, and what the numbers do not show.

Run it again with:

```sh
scripts/bench.sh > results.md
```

The script builds the command, times it on `library/`, and prints the tables under [Results](#results). It takes about two minutes. `glyphemia bench library --json` gives the stage timings alone, for programs.

## What is counted

**Authored** is what somebody wrote: files, bytes, icons, parts and layers. A layer is one shape line.

**Derived** is what the engine makes from it. A drawing is one icon in one look at one weight. Drawings are never counted as icons.

**Distinct concepts** is the number of icons left after exact copies are taken away. Copies and near-duplicates are found by comparing the drawn shapes. Two different drawings of the same idea both count, so read this as distinct drawings of named things, not as a judgement of meaning.

## How it is timed

- Each stage runs once to warm up, then seven times. The tables give the median, with the fastest and slowest run.
- Each stage runs on one worker and on every core. Reading recipes and comparing icons always run on one.
- `parse`, `draw+fold`, `svg`, `png`, `validate` and `compare` run in memory. `parse` leaves out reading the files from disk.
- `svg` and `png` include drawing, and `build` includes everything. The stages overlap, so do not add them up.
- `build` writes to disk over the files of the warm-up run. It does not wait for the disk to confirm each file.
- Peak memory is the largest resident size that `/usr/bin/time -l` reports for a whole command. It was read once.

## Results

### Machine

| What | Value |
| --- | --- |
| Processor | Apple M5 Pro, 18 cores |
| Memory | 48 GiB |
| System | macOS 27.2.1 |
| Compiler | blood 0.0.26 (#26b18274, store vintage #33f2e756) |
| Load average before the run | 2.70 |
| Size of the `glyphemia` binary | 1.79 MiB |
| Peak memory, `check` | 47.2 MiB |
| Peak memory, `build` of every drawing as SVG | 30.9 MiB |

### Stages

| What | Amount |
| --- | --- |
| Authored: recipe files | 11, 343.73 KiB |
| Authored: icons | 1475 in 27 groups, 281 with motion |
| Authored: parts | 39 |
| Authored: layers | 5963 |
| Distinct concepts | 1475; 0 exact copies, 0 near-duplicate pairs |
| Derived: drawings | 13275 (1475 icons x 3 looks x 3 weights) |
| Derived: SVG text | 12741.41 KiB |
| Derived: files on disk | 13276, 12927.26 KiB |

Milliseconds: median (fastest to slowest) of 7 runs after one warm-up.

| Stage | Covers | Items | 1 worker | 18 workers |
| --- | --- | ---: | ---: | ---: |
| parse | recipe text to a library in memory | 1475 | 3.49 (3.43 to 3.52) | runs on one |
| draw+fold | every drawing resolved and folded into one path | 13275 | 1255.34 (1225.34 to 1269.99) | 120.72 (118.29 to 122.28) |
| svg | draw+fold again, then SVG text, in memory | 13275 | 1447.46 (1396.46 to 1458.73) | 134.22 (130.2 to 139.08) |
| png | one 96 px outline PNG per icon, encoded, in memory | 1475 | 162.68 (156.09 to 163.67) | 14.22 (13.78 to 14.74) |
| validate | every measurement `check` makes of an icon | 1475 | 779.88 (732.92 to 785.18) | 59.54 (57.34 to 63.79) |
| build | every drawing as an SVG file on disk, and a manifest | 13275 | 2298.31 (2237.92 to 2335.95) | 678.09 (630.26 to 741.36) |
| compare | every icon against every other, for copies | 1475 | 7.06 (6.93 to 7.09) | runs on one |

### Beside another renderer

200 outline icons as 96 px PNG. Milliseconds for each icon: median (fastest to slowest) of 5 runs after one warm-up.

| Command | Work | ms per icon |
| --- | --- | ---: |
| `rsvg-convert ICON.svg` | one process per icon: start, read an SVG, draw, write a PNG | 11.94 (11.90 to 12.21) |
| `rsvg-convert` on an empty SVG | one process per icon: start, write a blank PNG | 11.72 (11.62 to 11.76) |
| `glyphemia render` | one process per icon: start, read a recipe, derive the drawing, draw, write a PNG | 2.65 (2.64 to 2.67) |
| `glyphemia --version` | one process per icon: start only | 2.37 (2.35 to 2.38) |
| `glyphemia build --formats png` | all 200 icons in one process, on every core | 0.08 (0.07 to 0.08) |

Drawn with rsvg-convert version 2.62.4.

## Reading the comparison

The last table puts `glyphemia render` beside `rsvg-convert`, a general SVG renderer. Each row that says "one process per icon" starts the program again for every icon, one after another, the way a simple shell loop would.

What is comparable: the same icons, the outline look, 96 px PNG output, the same machine, the same loop.

What is not:

- The inputs differ. `rsvg-convert` reads the SVG that Glyphemia exported. Glyphemia reads the recipe and works out the drawing first.
- The jobs differ. `rsvg-convert` handles most of SVG, with text, filters and styles. Glyphemia draws only its own shapes.
- Starting the program is most of the time in both. The rows for an empty SVG and for `--version` show how much. The gap between the two programs is mainly the libraries each one loads, not how fast it draws.
- The PNG files are encoded differently, and their pixels are not compared here.
- The `build` row uses one process and every core. It shows what a batch saves. It is not a comparison with `rsvg-convert`.

So the table supports one statement: for this loop, on this machine, one command took this long for each icon. It says nothing about which renderer draws faster.

## Limits

- One machine, one library. Icons with more layers take longer.
- Other programs were running. The load average before the run is in the first table.
- Times depend on heat, power settings and the file system. Compare two versions only when both were measured on the same machine on the same day.
- The comparison leaves out icons that use another icon, because each recipe has to stand in a file of its own. It takes the first 200 of the rest by name.
- Animated PNG and Lottie are not timed.
