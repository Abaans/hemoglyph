#!/bin/bash
# Measures Hemoglyph on this Mac and prints finished Markdown for docs/benchmark.md.
# usage: scripts/bench.sh [library] [runs] > results.md
# SAMPLE sets how many icons the renderer comparison uses, 200 unless given.
set -eu
cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"
lib=${1:-library}
runs=${2:-7}
sample=${SAMPLE:-200}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT TERM
load=$(sysctl -n vm.loadavg | tr -d '{}' | awk '{print $1}')

echo "building" >&2
blood build hemoglyph.cli.main --opt 1 --lto thin -o "$tmp/hemoglyph" >&2
g=$tmp/hemoglyph

# Peak memory of one command, in MiB.
peak() {
    /usr/bin/time -l "$@" > /dev/null 2> "$tmp/time" || { cat "$tmp/time" >&2; exit 1; }
    awk '/maximum resident set size/ { printf "%.1f MiB", $1 / 1048576 }' "$tmp/time"
}
mib() { awk -v n="$1" 'BEGIN { printf "%.2f MiB", n / 1048576 }'; }

echo "timing the stages, $runs runs" >&2
"$g" bench "$lib" --runs "$runs" --out "$tmp/bench" --markdown > "$tmp/stages.md"
check_peak=$(peak "$g" check "$lib")
build_peak=$(peak "$g" build "$lib" -o "$tmp/full" --formats svg --weights all --expand)


# The glass look, written to disk. The command says itself how long it took.
echo "timing the glass, $runs runs" >&2
"$g" build "$lib" -o "$tmp/glass" --looks glass --formats png --sizes 96 > /dev/null
for _ in $(seq "$runs"); do "$g" build "$lib" -o "$tmp/glass" --looks glass --formats png --sizes 96 | sed -n 's/.* in \([0-9.]*\) ms.*/\1/p'; done | sort -n > "$tmp/glass.ms"
glass=$(awk '{ t[NR] = $1 } END { printf "%s (%s to %s)", t[int((NR + 1) / 2)], t[1], t[NR] }' "$tmp/glass.ms")
glass_peak=$(peak "$g" build "$lib" -o "$tmp/glass" --looks glass --formats png --sizes 96)

echo "### Machine"
echo
echo "| What | Value |"
echo "| --- | --- |"
echo "| Processor | $(sysctl -n machdep.cpu.brand_string), $(sysctl -n hw.ncpu) cores |"
echo "| Memory | $(($(sysctl -n hw.memsize) / 1073741824)) GiB |"
echo "| System | macOS $(sw_vers -productVersion) |"
echo "| Compiler | $(blood --version | head -1) |"
echo "| Load average before the run | $load |"
echo "| Size of the \`hemoglyph\` binary | $(mib "$(stat -f %z "$g")") |"
echo "| Peak memory, \`check\` | $check_peak |"
echo "| Peak memory, \`build\` of every drawing as SVG | $build_peak |"
echo
echo "### Stages"
echo
cat "$tmp/stages.md"
echo
echo "### Glass"
echo
echo "Every icon in the glass look as a 96 px PNG file on disk, on every core. Milliseconds: median (fastest to slowest) of $runs runs after one warm-up."
echo
echo "| Icons | ms | Peak memory |"
echo "| ---: | ---: | ---: |"
echo "| $(find "$tmp/glass/png" -name '*.png' | wc -l | tr -d ' ') | $glass | $glass_peak |"

if ! command -v rsvg-convert > /dev/null; then
    echo "rsvg-convert is not installed, so the renderer comparison was left out" >&2
    exit 0
fi

# The comparison: the same drawings, one process per icon, one after another.
echo "comparing one process per icon" >&2
mkdir "$tmp/one"
"$g" build "$lib" -o "$tmp/plain" --formats svg --looks outline > /dev/null
: > "$tmp/names"
n=0
for f in "$tmp"/plain/svg/outline/*.svg; do
    [ "$n" -lt "$sample" ] || break
    name=$(basename "$f" .svg)
    "$g" show "$lib" "$name" > "$tmp/one/$name.gly"
    # An icon that uses another cannot stand in a file of its own.
    if grep -q '^ *use ' "$tmp/one/$name.gly"; then rm "$tmp/one/$name.gly"; continue; fi
    echo "$name" >> "$tmp/names"
    n=$((n + 1))
done
echo '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"/>' > "$tmp/empty.svg"

ours() { while read -r i; do "$g" render "$tmp/one/$i.gly" "$i" --format png --size 96 > "$tmp/out.png"; done < "$tmp/names"; }
ours_start() { while read -r i; do "$g" --version > "$tmp/out.txt"; done < "$tmp/names"; }
rsvg() { while read -r i; do rsvg-convert -w 96 -h 96 "$tmp/plain/svg/outline/$i.svg" > "$tmp/out.png"; done < "$tmp/names"; }
rsvg_empty() { while read -r i; do rsvg-convert -w 96 -h 96 "$tmp/empty.svg" > "$tmp/out.png"; done < "$tmp/names"; }
resvg_all() { while read -r i; do resvg -w 96 -h 96 "$tmp/plain/svg/outline/$i.svg" "$tmp/out.png"; done < "$tmp/names"; }
batch() { "$g" build "$tmp/one" -o "$tmp/batch" --formats png --sizes 96 --looks outline > /dev/null; }

# Median, fastest and slowest of five timed runs after one warm-up, in ms for each icon.
TIMEFORMAT=%3R
row() {
    "$3"
    : > "$tmp/times"
    for _ in 1 2 3 4 5; do { time "$3"; } 2>> "$tmp/times"; done
    sort -n "$tmp/times" | awk -v n="$n" -v a="$1" -v b="$2" \
        '{ t[NR] = $1 * 1000 / n } END { printf "| %s | %s | %.2f (%.2f to %.2f) |\n", a, b, t[3], t[1], t[5] }'
}

echo
echo "### Beside another renderer"
echo
echo "$n outline icons as 96 px PNG. Milliseconds for each icon: median (fastest to slowest) of 5 runs after one warm-up."
echo
echo "| Command | Work | ms per icon |"
echo "| --- | --- | ---: |"
row '`rsvg-convert ICON.svg`' 'one process per icon: start, read an SVG, draw, write a PNG' rsvg
row '`rsvg-convert` on an empty SVG' 'one process per icon: start, write a blank PNG' rsvg_empty
if command -v resvg > /dev/null; then row '`resvg ICON.svg`' 'one process per icon: start, read an SVG, draw, write a PNG' resvg_all; fi
row '`hemoglyph render`' 'one process per icon: start, read a recipe, derive the drawing, draw, write a PNG' ours
row '`hemoglyph --version`' 'one process per icon: start only' ours_start
row '`hemoglyph build --formats png`' "all $n icons in one process, on every core" batch
echo
echo "Drawn with $(rsvg-convert --version | head -1)."
