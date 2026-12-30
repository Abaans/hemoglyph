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
| Load average before the run | 3.53 |
| Size of the `glyphemia` binary | 1.83 MiB |
| Peak memory, `check` | 58.5 MiB |
| Peak memory, `build` of every drawing as SVG | 34.7 MiB |

### Stages

| What | Amount |
| --- | --- |
| Authored: recipe files | 11, 414.99 KiB |
| Authored: icons | 1618 in 27 groups, 287 with motion |
| Authored: parts | 58 |
| Authored: layers | 6951 |
| Distinct concepts | 1618; 0 exact copies, 0 near-duplicate pairs |
| Derived: drawings | 14562 (1618 icons x 3 looks x 3 weights) |
| Derived: SVG text | 17183.26 KiB |
| Derived: files on disk | 14563, 17388.06 KiB |

Milliseconds: median (fastest to slowest) of 7 runs after one warm-up.

| Stage | Covers | Items | 1 worker | 18 workers |
| --- | --- | ---: | ---: | ---: |
| parse | recipe text to a library in memory | 1618 | 4.24 (4.18 to 4.28) | runs on one |
| draw+fold | every drawing resolved and folded into one path | 14562 | 1848 (1772.24 to 1855.02) | 156.57 (149.87 to 158.06) |
| svg | draw+fold again, then SVG text, in memory | 14562 | 2078.58 (2001.09 to 2087.99) | 173.51 (166.13 to 176.88) |
| png | one 96 px outline PNG per icon, encoded, in memory | 1618 | 228.77 (218.65 to 229.37) | 18.33 (17.46 to 19.77) |
| validate | every measurement `check` makes of an icon | 1618 | 1435.89 (1358.53 to 1441.8) | 109.62 (104.21 to 110.44) |
| build | every drawing as an SVG file on disk, and a manifest | 14562 | 2937.79 (2889.1 to 3009.83) | 703.23 (644.4 to 824.04) |
| compare | every icon against every other, for copies | 1618 | 9.92 (9.84 to 10.04) | runs on one |

### Beside another renderer

200 outline icons as 96 px PNG. Milliseconds for each icon: median (fastest to slowest) of 5 runs after one warm-up.

| Command | Work | ms per icon |
| --- | --- | ---: |
| `rsvg-convert ICON.svg` | one process per icon: start, read an SVG, draw, write a PNG | 11.70 (11.54 to 11.86) |
| `rsvg-convert` on an empty SVG | one process per icon: start, write a blank PNG | 11.81 (11.69 to 11.85) |
| `glyphemia render` | one process per icon: start, read a recipe, derive the drawing, draw, write a PNG | 2.82 (2.81 to 2.88) |
| `glyphemia --version` | one process per icon: start only | 2.48 (2.44 to 2.49) |
| `glyphemia build --formats png` | all 200 icons in one process, on every core | 0.08 (0.07 to 0.39) |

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
- Other programs were running, one of them on four cores. The load average before the run is in the first table.
- Times depend on heat, power settings and the file system. Compare two versions only when both were measured on the same machine on the same day.
- The comparison leaves out icons that use another icon, because each recipe has to stand in a file of its own. It takes the first 200 of the rest by name.
- Animated PNG and Lottie are not timed.
