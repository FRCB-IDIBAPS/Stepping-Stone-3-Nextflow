#!/usr/bin/env bash
# Download the image of steps 4 and 5 (needs internet): bash containers/pull_images.sh
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
image='community.wave.seqera.io/library/cowpy:1.1.5--3db457ae1977a273'
# The file name Nextflow expects
file="$here/$(printf '%s' "$image" | tr '/:' '--').img"

if [[ -s "$file" ]]; then
    echo "Already here: $file"
    exit 0
fi

tool=$(command -v apptainer || command -v singularity) || {
    echo "ERROR: apptainer was not found" >&2
    exit 1
}

# Temporary name first, so a broken download is never used
trap 'rm -f "$file.partial"' EXIT
"$tool" pull --force "$file.partial" "docker://$image"
mv "$file.partial" "$file"
echo "Done: $file"
