#!/usr/bin/env bash
set -euo pipefail
while IFS=$'\t' read -r target sha mode parts; do
  [ -z "$target" ] && continue
  mkdir -p "$(dirname "$target")"
  : > .assemble.tmp
  for p in $parts; do
    case "$p" in
      *.q[0-9]*) base64 -d "$p" >> .assemble.tmp ;;
      *) cat "$p" >> .assemble.tmp ;;
    esac
  done
  if [ "$mode" = "gz" ]; then
    gunzip -c .assemble.tmp > "$target"
    rm -f .assemble.tmp
  else
    mv .assemble.tmp "$target"
  fi
  got=$(sha1sum "$target" | cut -d' ' -f1)
  if [ "$got" != "$sha" ]; then
    echo "sha1 mismatch for $target: $got != $sha" >&2
    exit 1
  fi
  echo "assembled $target $(wc -c < "$target") bytes sha1 ok"
done < parts/MANIFEST.tsv
rm -rf parts build.sh README.md vercel.json
