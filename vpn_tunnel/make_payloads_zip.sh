#!/usr/bin/env bash
# make_payloads_zip.sh
# Packages payload files into hc_httpinjector_payloads.zip
# Usage: ./make_payloads_zip.sh

set -euo pipefail

OUT=hc_httpinjector_payloads.zip
FILES=(http_injector_payload.txt http_custom_config.txt ssh_config readme.txt)

echo "Creating ${OUT} with: ${FILES[*]}"
zip -j "${OUT}" ${FILES[@]}
echo "Created ${OUT}"
