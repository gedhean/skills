#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
DOCS_DIR="$(cd -- "$SCRIPT_DIR/../references/docs" && pwd -P)"

usage() {
  echo "Usage: $(basename "$0") <query> [docs-subdirectory]" >&2
  echo "Search Markdown and MDX files under references/docs/." >&2
}

if [[ $# -lt 1 || $# -gt 2 || -z "$1" ]]; then
  usage
  exit 2
fi

QUERY="$1"
TOPIC="${2:-.}"
SEARCH_DIR="$(cd -- "$DOCS_DIR/$TOPIC" 2>/dev/null && pwd -P)" || {
  echo "Error: docs path not found: $TOPIC" >&2
  exit 2
}

case "$SEARCH_DIR/" in
  "$DOCS_DIR/"*) ;;
  *)
    echo "Error: search path must stay under references/docs/: $TOPIC" >&2
    exit 2
    ;;
esac

RELATIVE_DIR="${SEARCH_DIR#"$DOCS_DIR"/}"
if [[ "$SEARCH_DIR" == "$DOCS_DIR" ]]; then
  RELATIVE_DIR="."
fi

if command -v rg >/dev/null 2>&1; then
  if rg --ignore-case --line-number --context 2 --heading \
    --glob '*.md' --glob '*.mdx' -- "$QUERY" "$SEARCH_DIR"; then
    exit 0
  fi
else
  found=1
  while IFS= read -r -d '' file; do
    if grep -Hin -C 2 -e "$QUERY" "$file"; then
      found=0
    fi
  done < <(find "$SEARCH_DIR" -type f \( -name '*.md' -o -name '*.mdx' \) -print0)

  if [[ "$found" -eq 0 ]]; then
    exit 0
  fi
fi

echo "No matches for '$QUERY' under references/docs/$RELATIVE_DIR" >&2
exit 1
