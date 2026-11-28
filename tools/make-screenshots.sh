#!/usr/bin/env bash
# Renders the README screenshots for one or more languages from a demo environment
# (never from your real desktop):
#   tools/make-screenshots.sh DEMO_DIR [lang …]      e.g.  … /tmp/demo en ja fr
# DEMO_DIR holds config/ data/ state/ cache/ of a demo setup (Frieren, strict filter).
# Output: docs/screenshots/ (English) and docs/screenshots/<lang>/ (other languages).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
D="$(realpath "$1")"; shift
LANGS=("$@"); [[ ${#LANGS[@]} -gt 0 ]] || LANGS=(en de ja fr es pt_BR it pl nl ru zh_CN zh_TW ko)
declare -A LOC=([en]=en_US [de]=de_DE [ja]=ja_JP [fr]=fr_FR [es]=es_ES [pt_BR]=pt_BR [it]=it_IT
                [pl]=pl_PL [nl]=nl_NL [ru]=ru_RU [zh_CN]=zh_CN [zh_TW]=zh_TW [ko]=ko_KR)
# the "System" category of the launcher, found by its icon (names differ per language)
PICK='root.heroPick = 0; for (let i = 0; i < appsModel.count; ++i) { const ic = String(appsModel.data(appsModel.index(i, 0), Qt.DecorationRole)); if (ic.indexOf("applications-system") >= 0 || ic.indexOf("preferences-system") >= 0) { root.categoryRow = i; root.view = "category"; } }'
for L in "${LANGS[@]}"; do
    RAW="$D/raw/$L"; mkdir -p "$RAW"
    OUT="$ROOT/docs/screenshots"; [[ $L == en ]] || OUT="$OUT/$L"; mkdir -p "$OUT"
    export XDG_CONFIG_HOME=$D/config XDG_DATA_HOME=$D/data XDG_STATE_HOME=$D/state XDG_CACHE_HOME=$D/cache \
           XDG_DATA_DIRS=$D/data:/usr/share RENDER_SOFTWARE=1 LANG=${LOC[$L]}.UTF-8 LANGUAGE=${L}
    echo "▸ $L"
    RENDER_USER="Traveler" RENDER_JS="$PICK" "$ROOT/tools/render-widget.sh" launcher popup "$RAW/launcher.png" "$L" "" 7000 1100x680 >/dev/null
    "$ROOT/tools/render-widget.sh" clock pop "$RAW/calendar.png" "$L" "" 6000 440x560 >/dev/null
    "$ROOT/tools/render-widget.sh" system pop "$RAW/system.png" "$L" "" 9000 480x500 >/dev/null
    "$ROOT/tools/render-widget.sh" control win "$RAW/control-anime.png" "$L" 0 8000 1100x700 >/dev/null
    "$ROOT/tools/render-widget.sh" control win "$RAW/control-wallpaper.png" "$L" 3 8000 1100x700 >/dev/null
    unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME XDG_DATA_DIRS LANG LANGUAGE
    python3 "$ROOT/tools/screenshot-frame.py" "$RAW" "$OUT" >/dev/null
done
