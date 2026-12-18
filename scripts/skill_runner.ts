import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
