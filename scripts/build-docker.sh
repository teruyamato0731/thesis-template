#!/bin/sh
set -eu

# Resolve the repository root even when called from another directory.
cd "$(dirname "$0")/.."

# Keep the same released image for local Docker builds and CI.
exec docker run --rm --network none \
  --user "$(id -u):$(id -g)" \
  --volume "$PWD:/work" \
  "${LATEX_IMAGE:-ghcr.io/teruyamato0731/latex-ja:0.1.0}" "$@"
