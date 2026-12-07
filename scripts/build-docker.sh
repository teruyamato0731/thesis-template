#!/bin/sh
set -eu

# Resolve the repository root even when called from another directory.
cd "$(dirname "$0")/.."

# Match the image bundled with the pinned CI action.
exec docker run --rm --network none \
  --user "$(id -u):$(id -g)" \
  --volume "$PWD:/work" \
  "${LATEX_IMAGE:-ghcr.io/teruyamato0731/latex-ja:0.3.0}" "$@"
