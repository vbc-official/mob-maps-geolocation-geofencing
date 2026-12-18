#!/usr/bin/env python3
"""Python runner and input validator for mob-maps-geolocation-geofencing."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "095",
  "slug": "mob-maps-geolocation-geofencing",
  "title": "Battery-Safe Background Geolocation, Maps Clustering, and Geofencing",
  "description": "Implements battery-efficient foreground/background geolocation, OS-managed geofencing, and smooth 60fps map marker clustering across iOS and Android.",
  "category": "Mobile, Desktop & Extensions",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Location Use Case",
      "detail": "One-shot lookup, active navigation, passive geofencing, or periodic fleet tracking."
    },
    {
      "field": "Accuracy & Latency",
      "detail": "Required accuracy (10m vs 100m vs 1km) and update cadence."
    },
    {
      "field": "Map SDK & Volume",
      "detail": "MapKit, Google Maps SDK, Mapbox, and max simultaneous marker count."
    },
    {
      "field": "Store Policy Constraints",
      "detail": "Background location justification required for App Store / Play Store review."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Design Progressive Permission Flow",
      "actions": [
        "Request Approximate/When-In-Use location first at the moment of user intent.",
        "Explain background value in a pre-prompt before requesting Always / ACCESS_BACKGROUND_LOCATION."
      ]
    },
    {
      "stepTitle": "Configure Battery-Safe Location Providers",
      "actions": [
        "Use FusedLocationProviderClient (PRIORITY_BALANCED_POWER_ACCURACY) on Android and appropriate distanceFilter on iOS.",
        "Stop location updates automatically when stationary or when tracking session ends."
      ]
    },
    {
      "stepTitle": "Implement OS-Managed Geofencing",
      "actions": [
        "Register circular geofences within OS limits (20 regions on iOS, 100 on Android) with a >= 100-150m radius.",
        "Handle geofence entry/exit events via BroadcastReceiver/WorkManager on Android and CLLocationManagerDelegate on iOS."
      ]
    },
    {
      "stepTitle": "Optimize Map Rendering and Marker Clustering",
      "actions": [
        "Cluster dense markers on a background thread (Supercluster / MapKit clustering) before updating map annotations.",
        "Throttle camera-move queries with debounce and viewport bounding-box filtering."
      ]
    },
    {
      "stepTitle": "Test with Simulated Routes and Stationary Drift",
      "actions": [
        "Filter noisy GPS points by horizontalAccuracy threshold and impossible speed jumps.",
        "Test background transitions, app termination recovery, and battery impact over 1-hour field runs."
      ]
    }
  ],
  "rules": [
    "OS geofence limits: max 20 monitored regions per app on iOS, max 100 on Android; use dynamic nearest-N rotation for larger sets.",
    "Minimum reliable geofence radius is >= 100-150 meters to avoid missed triggers due to cell/Wi-Fi triangulation.",
    "Discard GPS fixes with horizontalAccuracy > 50-100m for precision tracking."
  ],
  "pitfalls": [
    "Requesting ACCESS_BACKGROUND_LOCATION at first launch, triggering immediate Play Store rejection.",
    "Rendering 1,000+ unclustered custom View markers on the map, freezing the UI thread.",
    "Trusting every raw GPS point without accuracy filtering, causing erratic route zig-zags indoors."
  ],
  "checklist": [
    "Progressive location permission flow with background rationale UI.",
    "Accuracy-filtered, battery-safe location service and dynamic geofence manager.",
    "Clustered map view with debounced viewport loading.",
    "Field/simulator test results for route accuracy, geofence triggers, and battery usage."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
