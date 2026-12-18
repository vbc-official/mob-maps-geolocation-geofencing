# Battery-Safe Background Geolocation, Maps Clustering, and Geofencing (Định vị Nền Tiết kiệm Pin, Gom cụm Bản đồ và Geofencing)

> **Category / Danh mục:** Mobile, Desktop & Extensions | **Repository:** `vbc-official/mob-maps-geolocation-geofencing` | **License:** MIT

- **EN:** Implements battery-efficient foreground/background geolocation, OS-managed geofencing, and smooth 60fps map marker clustering across iOS and Android.
- **VI:** **Định vị Nền Tiết kiệm Pin, Gom cụm Bản đồ và Geofencing** - Triển khai định vị nền/tiền cảnh tiết kiệm pin, geofencing do hệ điều hành quản lý và gom cụm điểm đánh dấu bản đồ mượt mà 60fps trên iOS và Android.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Battery-Safe Background Geolocation, Maps Clustering, and Geofencing** (**Định vị Nền Tiết kiệm Pin, Gom cụm Bản đồ và Geofencing**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Building delivery tracking, fitness, or location-aware check-in features.
- Implementing background geofencing without draining battery via continuous GPS.
- Rendering hundreds or thousands of map markers smoothly with clustering.

**Sample Prompts (EN / VI):**
- *"Use `mob-maps-geolocation-geofencing` to execute Battery-Safe Background Geolocation, Maps Clustering, and Geofencing for my current project."*
- *"Áp dụng skill `mob-maps-geolocation-geofencing` (Định vị Nền Tiết kiệm Pin, Gom cụm Bản đồ và Geofencing) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Battery-Safe Background Geolocation, Maps Clustering, and Geofencing."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Use the lowest accuracy and coarsest update interval that satisfies the product requirement.
- Delegate geofence monitoring to OS hardware/radio APIs (CLCircularRegion / GeofencingClient) instead of polling GPS.
- Follow progressive permission escalation: When-In-Use first, Always/Background only with clear rationale.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Location Use Case** | One-shot lookup, active navigation, passive geofencing, or periodic fleet tracking. |
| **Accuracy & Latency** | Required accuracy (10m vs 100m vs 1km) and update cadence. |
| **Map SDK & Volume** | MapKit, Google Maps SDK, Mapbox, and max simultaneous marker count. |
| **Store Policy Constraints** | Background location justification required for App Store / Play Store review. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Location Use Case": "<One-shot lookup, active navigation, passive geof>",
  "Accuracy & Latency": "<Required accuracy (10m vs 100m vs 1km) and updat>",
  "Map SDK & Volume": "<MapKit, Google Maps SDK, Mapbox, and max simulta>",
  "Store Policy Constraints": "<Background location justification required for A>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Design Progressive Permission Flow
  - Request Approximate/When-In-Use location first at the moment of user intent.
  - Explain background value in a pre-prompt before requesting Always / ACCESS_BACKGROUND_LOCATION.

### Step 2: Configure Battery-Safe Location Providers
  - Use FusedLocationProviderClient (PRIORITY_BALANCED_POWER_ACCURACY) on Android and appropriate distanceFilter on iOS.
  - Stop location updates automatically when stationary or when tracking session ends.

### Step 3: Implement OS-Managed Geofencing
  - Register circular geofences within OS limits (20 regions on iOS, 100 on Android) with a >= 100-150m radius.
  - Handle geofence entry/exit events via BroadcastReceiver/WorkManager on Android and CLLocationManagerDelegate on iOS.

### Step 4: Optimize Map Rendering and Marker Clustering
  - Cluster dense markers on a background thread (Supercluster / MapKit clustering) before updating map annotations.
  - Throttle camera-move queries with debounce and viewport bounding-box filtering.

### Step 5: Test with Simulated Routes and Stationary Drift
  - Filter noisy GPS points by horizontalAccuracy threshold and impossible speed jumps.
  - Test background transitions, app termination recovery, and battery impact over 1-hour field runs.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- OS geofence limits: max 20 monitored regions per app on iOS, max 100 on Android; use dynamic nearest-N rotation for larger sets.
- Minimum reliable geofence radius is >= 100-150 meters to avoid missed triggers due to cell/Wi-Fi triangulation.
- Discard GPS fixes with horizontalAccuracy > 50-100m for precision tracking.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Requesting ACCESS_BACKGROUND_LOCATION at first launch, triggering immediate Play Store rejection.
- [!] Rendering 1,000+ unclustered custom View markers on the map, freezing the UI thread.
- [!] Trusting every raw GPS point without accuracy filtering, causing erratic route zig-zags indoors.

### Verification Checklist
- [ ] Progressive location permission flow with background rationale UI.
- [ ] Accuracy-filtered, battery-safe location service and dynamic geofence manager.
- [ ] Clustered map view with debounced viewport loading.
- [ ] Field/simulator test results for route accuracy, geofence triggers, and battery usage.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/mob-maps-geolocation-geofencing.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\mob-maps-geolocation-geofencing` (Windows) or `~/.gemini/config/plugins/mob-maps-geolocation-geofencing` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/mob-maps-geolocation-geofencing/` into `.agents/skills/mob-maps-geolocation-geofencing` or `.claude/skills/mob-maps-geolocation-geofencing`.

### Repository Layout / Cấu trúc tệp
```text
mob-maps-geolocation-geofencing/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/mob-maps-geolocation-geofencing/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
