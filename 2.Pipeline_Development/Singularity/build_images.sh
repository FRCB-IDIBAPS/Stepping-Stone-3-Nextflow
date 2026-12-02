#!/usr/bin/env bash
# Build the images from the .def files (needs internet): bash Singularity/build_images.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

for def in *.def; do
    sif="${def%.def}.sif"

    if [[ -s "$sif" ]]; then
        echo "Already here: $sif"
        continue
    fi

    # Temporary name first, so a broken image is never used
    trap 'rm -f "$sif.partial"' EXIT
    echo "Building: $sif"
    apptainer build --force "$sif.partial" "$def"
    mv "$sif.partial" "$sif"
done

echo "Done: $PWD"
