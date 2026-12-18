#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="095"
SKILL_SLUG="mob-maps-geolocation-geofencing"
REPO_URL="https://github.com/vbc-official/mob-maps-geolocation-geofencing.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Location Use Case" "One-shot lookup, active navigation, passive geofencing, or periodic fleet tracking."
  printf '  - %s: %s\n' "Accuracy & Latency" "Required accuracy (10m vs 100m vs 1km) and update cadence."
  printf '  - %s: %s\n' "Map SDK & Volume" "MapKit, Google Maps SDK, Mapbox, and max simultaneous marker count."
  printf '  - %s: %s\n' "Store Policy Constraints" "Background location justification required for App Store / Play Store review."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Progressive location permission flow with background rationale UI."
  printf '%s\n' "2. [ ] Accuracy-filtered, battery-safe location service and dynamic geofence manager."
  printf '%s\n' "3. [ ] Clustered map view with debounced viewport loading."
  printf '%s\n' "4. [ ] Field/simulator test results for route accuracy, geofence triggers, and battery usage."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
