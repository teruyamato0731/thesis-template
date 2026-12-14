#!/usr/bin/env bash
set -euo pipefail
root="$PWD"
result="$root/migration-study"
mkdir -p "$result"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
# Each engine starts with its own empty cache and home; warm trials reuse only that cache.
for variant in before after; do
    mkdir -p "$work/$variant"/{src,home,cache}
    source="$root"
    if [[ $variant == before ]]; then source="$root/.migration-baseline"; fi
    for item in .latexmkrc main.tex preamble.tex metadata.tex references.bib frontmatter chapters backmatter; do
        cp -R "$source/$item" "$work/$variant/src/"
    done
done
printf 'variant,trial,scenario,seconds\n' > "$result/timing.csv"
run() {
    local variant="$1" trial="$2" scenario="$3"
    local dir="$work/$variant" start end elapsed
    start="$(date +%s%N)"
    (
        cd "$dir/src"
        HOME="$dir/home" TEXMFVAR="$dir/cache" TEXMFCACHE="$dir/cache" latexmk -Werror
    ) > "$result/$variant-$trial-$scenario.log" 2>&1
    end="$(date +%s%N)"
    elapsed="$(awk -v start="$start" -v end="$end" 'BEGIN {printf "%.3f",(end-start)/1e9}')"
    echo "$variant,$trial,$scenario,$elapsed" | tee -a "$result/timing.csv"
}
for variant in before after; do
    run "$variant" 0 cold-clean
    src="$work/$variant/src"
    cp "$src/build/main.pdf" "$result/$variant.pdf"
    cp "$src/build/main.log" "$result/$variant-final.log"
    cp "$src/build/main.blg" "$result/$variant.blg"
    pdfinfo "$result/$variant.pdf" | tee "$result/$variant-info.txt"
    pdffonts "$result/$variant.pdf" | tee "$result/$variant-fonts.txt"
    pdftotext -layout "$result/$variant.pdf" "$result/$variant-text.txt"
    pdftotext -bbox-layout "$result/$variant.pdf" "$result/$variant-bbox.html"
    cp "$src/chapters/introduction.tex" "$work/$variant/original.tex"
done
# Alternate order to reduce systematic runner drift.
for trial in 1 2 3; do
    variants=(before after)
    if (( trial % 2 == 0 )); then variants=(after before); fi
    for variant in "${variants[@]}"; do
        src="$work/$variant/src"
        cp "$work/$variant/original.tex" "$src/chapters/introduction.tex"
        rm -rf "$src/build"
        run "$variant" "$trial" warm-clean
        run "$variant" "$trial" unchanged
        printf '\n追加の文章を記述する．\n' >> "$src/chapters/introduction.tex"
        run "$variant" "$trial" edited
    done
done
