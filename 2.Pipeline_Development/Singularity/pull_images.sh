#!/usr/bin/env bash
# Download the images listed in images.tsv (about 1 GB, needs internet): bash Singularity/pull_images.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

# One line per image: process, file, url, size_MB (the first line is the header)
while IFS=$'\t' read -r process file url size_MB; do
    if [[ -s "$file" ]]; then
        echo "Already here: $file"
        continue
    fi

    # Temporary name first, so a broken download is never used
    trap 'rm -f "$file.partial"' EXIT
    echo "Downloading: $file ($size_MB MB)"
    curl -fL --retry 3 -o "$file.partial" "$url"
    mv "$file.partial" "$file"
done < <(tail -n +2 images.tsv)

echo "Done: the images are in Singularity/"
