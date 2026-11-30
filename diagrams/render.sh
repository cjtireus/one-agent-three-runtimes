#!/usr/bin/env bash
# Renders every .mmd diagram source in this directory to a PNG in
# ../images/, using the Mermaid CLI (installed on the fly via npx).
#
# Re-run this any time you edit a .mmd file.

set -euo pipefail
DIAGRAMS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGES_DIR="$(cd "${DIAGRAMS_DIR}/.." && pwd)/images"
mkdir -p "${IMAGES_DIR}"

for mmd in "${DIAGRAMS_DIR}"/*.mmd; do
  name="$(basename "${mmd}" .mmd)"
  out="${IMAGES_DIR}/${name}.png"
  echo "==> Rendering ${mmd} -> ${out}"
  npx -y @mermaid-js/mermaid-cli -i "${mmd}" -o "${out}" -b transparent -s 3
done

echo "Done. Rendered PNGs are in ${IMAGES_DIR}/"
