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

<!-- Paste the output of scripts/bench.sh from here down to "Limits". -->

### Machine

| What | Value |
| --- | --- |
| Processor | Apple M5 Pro, 18 cores |
| Memory | 48 GiB |
| System | macOS 27.2.1 |
| Compiler | blood 0.0.26 (#26b18274, store vintage #33f2e756) |
| Load average before the run | 3.41 |
| Size of the `glyphemia` binary | 1.79 MiB |
| Peak memory, `check` | 46.4 MiB |
| Peak memory, `build` of every drawing as SVG | 29.4 MiB |

### Stages

| What | Amount |
| --- | --- |
| Authored: recipe files | 11, 343.47 KiB |
| Authored: icons | 1474 in 27 groups, 280 with motion |
| Authored: parts | 39 |
| Authored: layers | 5961 |
| Distinct concepts | 1474; 0 exact copies, 0 near-duplicate pairs |
| Derived: drawings | 13266 (1474 icons x 3 looks x 3 weights) |
| Derived: SVG text | 12732.09 KiB |
| Derived: files on disk | 13267, 12917.81 KiB |

Milliseconds: median (fastest to slowest) of 7 runs after one warm-up.

| Stage | Covers | Items | 1 worker | 18 workers |
| --- | --- | ---: | ---: | ---: |
| parse | recipe text to a library in memory | 1474 | 3.53 (3.48 to 3.67) | runs on one |
| draw+fold | every drawing resolved and folded into one path | 13266 | 1270.13 (1251.81 to 1318.82) | 121.47 (117.74 to 124.36) |
| svg | draw+fold again, then SVG text, in memory | 13266 | 1454.48 (1431.67 to 1524.33) | 134.18 (129.99 to 138.28) |
| png | one 96 px outline PNG per icon, encoded, in memory | 1474 | 163.78 (160.21 to 179.04) | 14.43 (13.99 to 16.08) |
| validate | every measurement `check` makes of an icon | 1474 | 784.65 (777.65 to 825.96) | 60.22 (57.6 to 60.71) |
| build | every drawing as an SVG file on disk, and a manifest | 13266 | 2303.77 (2273.21 to 2428.5) | 709.34 (616.07 to 731.11) |
| compare | every icon against every other, for copies | 1474 | 7.15 (6.99 to 7.44) | runs on one |

### Beside another renderer

200 outline icons as 96 px PNG. Milliseconds for each icon: median (fastest to slowest) of 5 runs after one warm-up.

| Command | Work | ms per icon |
| --- | --- | ---: |
| `rsvg-convert ICON.svg` | one process per icon: start, read an SVG, draw, write a PNG | 12.24 (11.90 to 12.63) |
| `rsvg-convert` on an empty SVG | one process per icon: start, write a blank PNG | 11.71 (11.48 to 12.18) |
| `glyphemia render` | one process per icon: start, read a recipe, derive the drawing, draw, write a PNG | 2.95 (2.59 to 3.14) |
| `glyphemia --version` | one process per icon: start only | 2.33 (2.29 to 2.36) |
| `glyphemia build --formats png` | all 200 icons in one process, on every core | 0.09 (0.07 to 0.29) |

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
