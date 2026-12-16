#!/usr/bin/env bash
# Export all Grafana dashboards to dashboards/<folder>/<title>.json.
#
# Required environment variables:
#   GRAFANA_URL    Base URL of Grafana, e.g. https://grafana.example.com
#   GRAFANA_TOKEN  Service account token (Viewer role is enough)
#
# Optional:
#   OUTPUT_DIR     Output directory (default: <repo>/dashboards)
set -euo pipefail

: "${GRAFANA_URL:?GRAFANA_URL is not set}"
: "${GRAFANA_TOKEN:?GRAFANA_TOKEN is not set}"

for cmd in curl jq; do
  command -v "$cmd" >/dev/null || { echo "error: $cmd is required" >&2; exit 1; }
done

GRAFANA_URL="${GRAFANA_URL%/}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${OUTPUT_DIR:-$SCRIPT_DIR/../dashboards}"
mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"

# Keep the token out of argv/logs by passing the header through stdin config.
api() {
  curl --silent --show-error --fail-with-body --max-time 30 \
    --retry 5 --retry-delay 2 --retry-connrefused --retry-all-errors \
    --config <(printf 'header = "Authorization: Bearer %s"\n' "$GRAFANA_TOKEN") \
    "$GRAFANA_URL$1"
}

slugify() {
  local s
  s="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"
  printf '%s' "${s:-untitled}"
}

# Collect every dashboard uid, paging through the search API.
uids=()
page=1
limit=500
while :; do
  result="$(api "/api/search?type=dash-db&limit=${limit}&page=${page}")"
  count="$(jq 'length' <<<"$result")"
  while IFS= read -r uid; do
    [ -n "$uid" ] && uids+=("$uid")
  done < <(jq -r '.[].uid' <<<"$result")
  [ "$count" -lt "$limit" ] && break
  page=$((page + 1))
done

declare -A written=()
for uid in "${uids[@]}"; do
  body="$(api "/api/dashboards/uid/${uid}")"
  title="$(jq -r '.dashboard.title' <<<"$body")"
  folder="$(jq -r '.meta.folderTitle // "General"' <<<"$body")"

  dir="$OUTPUT_DIR/$(slugify "$folder")"
  file="$dir/$(slugify "$title").json"
  # Disambiguate dashboards that share a folder and title.
  if [ -n "${written[$file]:-}" ]; then
    file="$dir/$(slugify "$title")-${uid}.json"
  fi

  mkdir -p "$dir"
  jq -S 'del(.dashboard.id, .dashboard.version) | .dashboard' <<<"$body" >"$file"
  written["$file"]=1
  echo "exported: ${file#"$OUTPUT_DIR"/}"
done

# Remove files for dashboards that no longer exist.
while IFS= read -r -d '' f; do
  if [ -z "${written[$f]:-}" ]; then
    rm -- "$f"
    echo "removed: ${f#"$OUTPUT_DIR"/}"
  fi
done < <(find "$OUTPUT_DIR" -type f -name '*.json' -print0)
find "$OUTPUT_DIR" -mindepth 1 -type d -empty -delete

echo "done: ${#uids[@]} dashboards"
