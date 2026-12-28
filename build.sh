#!/usr/bin/env bash
set -euo pipefail
while IFS=$'\t' read -r target sha mode parts; do
  [ -z "$target" ] && continue
  mkdir -p "$(dirname "$target")"
  if [ "$mode" = "gz" ]; then
    cat $parts | base64 -d | gunzip > "$target"
  else
    cat $parts | base64 -d > "$target"
  fi
  got=$(sha1sum "$target" | cut -d' ' -f1)
  if [ "$got" != "$sha" ]; then
    echo "sha1 mismatch for $target: $got != $sha" >&2
    exit 1
  fi
  echo "assembled $target $(wc -c < "$target") bytes sha1 ok"
done < parts/MANIFEST.tsv
rm -rf parts build.sh README.md vercel.json
