# Benchmark

This page says how long Hemoglyph takes, how it was measured, and what the numbers do not show.

Run it again with:

```sh
scripts/bench.sh > results.md
```

The script builds the command, times it on `library/`, and prints the tables under [Results](#results). It takes about 13 minutes, most of it on one worker. `hemoglyph bench library --json` gives the stage timings alone, for programs.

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
| Load average before the run | 5.86 |
| Size of the `hemoglyph` binary | 2.07 MiB |
| Peak memory, `check` | 257.9 MiB |
| Peak memory, `build` of every drawing as SVG | 139.4 MiB |

### Stages

| What | Amount |
| --- | --- |
| Authored: recipe files | 81, 4738.75 KiB |
| Authored: icons | 10431 in 41 groups, 10431 with motion |
| Authored: parts | 480 |
| Authored: layers | 51885 |
| Distinct concepts | 10431; 0 exact copies, 0 near-duplicate pairs |
| Derived: drawings | 93879 (10431 icons x 3 looks x 3 weights) |
| Derived: SVG text | 125413.55 KiB |
| Derived: files on disk | 93880, 126927.95 KiB |

Milliseconds: median (fastest to slowest) of 7 runs after one warm-up.

| Stage | Covers | Items | 1 worker | 18 workers |
| --- | --- | ---: | ---: | ---: |
| parse | recipe text to a library in memory | 10431 | 45.2 (43.01 to 48.72) | runs on one |
| draw+fold | every drawing resolved and folded into one path | 93879 | 16472.32 (16221.23 to 17006.32) | 1322.65 (1284.96 to 1517.27) |
| svg | draw+fold again, then SVG text, in memory | 93879 | 18534.1 (18265.1 to 18822.73) | 1468.74 (1439.92 to 1609.65) |
| png | one 96 px outline PNG per icon, encoded, in memory | 10431 | 1640.52 (1619.51 to 1709.93) | 127.42 (124.83 to 152.66) |
| validate | every measurement `check` makes of an icon | 10431 | 15852.64 (15281.08 to 16286.63) | 1121.7 (1086.43 to 1273.58) |
| build | every drawing as an SVG file on disk, and a manifest | 93879 | 23292.49 (23100.84 to 23788.04) | 4029.99 (3786.92 to 4097.63) |
| compare | every icon against every other, for copies | 10431 | 155.51 (152.22 to 163.81) | runs on one |

### Beside another renderer

200 outline icons as 96 px PNG. Milliseconds for each icon: median (fastest to slowest) of 5 runs after one warm-up.

| Command | Work | ms per icon |
| --- | --- | ---: |
| `rsvg-convert ICON.svg` | one process per icon: start, read an SVG, draw, write a PNG | 14.34 (12.71 to 14.60) |
| `rsvg-convert` on an empty SVG | one process per icon: start, write a blank PNG | 13.59 (12.54 to 13.71) |
| `hemoglyph render` | one process per icon: start, read a recipe, derive the drawing, draw, write a PNG | 3.09 (3.02 to 3.27) |
| `hemoglyph --version` | one process per icon: start only | 2.77 (2.56 to 2.92) |
| `hemoglyph build --formats png` | all 200 icons in one process, on every core | 0.09 (0.09 to 0.10) |

Drawn with rsvg-convert version 2.62.4.

## Reading the comparison

The last table puts `hemoglyph render` beside `rsvg-convert`, a general SVG renderer. Each row that says "one process per icon" starts the program again for every icon, one after another, the way a simple shell loop would.

What is comparable: the same icons, the outline look, 96 px PNG output, the same machine, the same loop.

What is not:

- The inputs differ. `rsvg-convert` reads the SVG that Hemoglyph exported. Hemoglyph reads the recipe and works out the drawing first.
- The jobs differ. `rsvg-convert` handles most of SVG, with text, filters and styles. Hemoglyph draws only its own shapes.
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
