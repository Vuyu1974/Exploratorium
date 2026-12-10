#!/bin/bash

source $(dirname "$0")/common.sh

# Only projects with a gravity-tree/ directory (e.g. Theories) have one.
TREEDIR=$PROJECT_HOME/gravity-tree
OUTDIR=$SITEDIR/gravity-tree
[ -n "$PROJECT_HOME" ] && [ -d "$TREEDIR" ] || exit 0

mkdir -p "$OUTDIR"/Authors
grep 'xlink:href="Authors/' "$TREEDIR"/GravityTree2024Fotos.svg |
  cut -f2 -d\" |
  while read img; do
    if [ "$TREEDIR/$img" -nt "$OUTDIR/$img" ]; then
      convert "$TREEDIR/$img" -resize x50 "$OUTDIR/$img"
    fi
  done

if [ ! -e "$OUTDIR"/Blur ]; then
  cp -a "$TREEDIR"/Blur "$OUTDIR"
fi

for f in "$TREEDIR"/{config.js,style.css,fonts/*}; do
  install_file "$f" "$OUTDIR/${f#"$TREEDIR/"}"
done

# The text-to-path export is font-sensitive (see README), so its result
# is kept in the project and only regenerated when the source changes.
if [ "$TREEDIR"/GravityTree2024Fotos.svg -nt "$TREEDIR"/gravity-tree.svg ]; then
  INKSCAPE=$(require_inkscape) || exit 1
  "$INKSCAPE" "$TREEDIR"/GravityTree2024Fotos.svg \
              --export-filename="$TREEDIR"/gravity-tree.svg \
              --export-text-to-path \
              --export-plain-svg \
              --export-type=svg || exit 1
fi
install_file "$TREEDIR"/gravity-tree.svg "$OUTDIR"/gravity-tree.svg
