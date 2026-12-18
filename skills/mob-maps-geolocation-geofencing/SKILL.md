---
name: mob-maps-geolocation-geofencing
description: >-
  Use when: Building delivery tracking, fitness, or location-aware check-in features. Implements battery-efficient foreground/background geolocation, OS-managed geofencing, and smooth 60fps map marker clustering across iOS and Android. Produces: Progressive location permission flow with background rationale UI. | Kích hoạt khi cần: Định vị Nền Tiết kiệm Pin, Gom cụm Bản đồ và Geofencing - Triển khai định vị nền/tiền cảnh tiết kiệm pin, geofencing do hệ điều hành quản lý và gom cụm điểm đánh dấu bản đồ mượt mà 60fps trên iOS và Android..
---

# Battery-Safe Background Geolocation, Maps Clustering, and Geofencing (Định vị Nền Tiết kiệm Pin, Gom cụm Bản đồ và Geofencing)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Mobile, Desktop & Extensions | **Repository:** `vbc-official/mob-maps-geolocation-geofencing`
> **VI Summary:** Triển khai định vị nền/tiền cảnh tiết kiệm pin, geofencing do hệ điều hành quản lý và gom cụm điểm đánh dấu bản đồ mượt mà 60fps trên iOS và Android.

## 1. When to Use / Khi nào kích hoạt
- Building delivery tracking, fitness, or location-aware check-in features.
- Implementing background geofencing without draining battery via continuous GPS.
- Rendering hundreds or thousands of map markers smoothly with clustering.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Use the lowest accuracy and coarsest update interval that satisfies the product requirement.
- Delegate geofence monitoring to OS hardware/radio APIs (CLCircularRegion / GeofencingClient) instead of polling GPS.
- Follow progressive permission escalation: When-In-Use first, Always/Background only with clear rationale.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Location Use Case** | One-shot lookup, active navigation, passive geofencing, or periodic fleet tracking. |
| **Accuracy & Latency** | Required accuracy (10m vs 100m vs 1km) and update cadence. |
| **Map SDK & Volume** | MapKit, Google Maps SDK, Mapbox, and max simultaneous marker count. |
| **Store Policy Constraints** | Background location justification required for App Store / Play Store review. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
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

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- OS geofence limits: max 20 monitored regions per app on iOS, max 100 on Android; use dynamic nearest-N rotation for larger sets.
- Minimum reliable geofence radius is >= 100-150 meters to avoid missed triggers due to cell/Wi-Fi triangulation.
- Discard GPS fixes with horizontalAccuracy > 50-100m for precision tracking.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Requesting ACCESS_BACKGROUND_LOCATION at first launch, triggering immediate Play Store rejection.
- [!] Rendering 1,000+ unclustered custom View markers on the map, freezing the UI thread.
- [!] Trusting every raw GPS point without accuracy filtering, causing erratic route zig-zags indoors.

### Verification Checklist
- [ ] Progressive location permission flow with background rationale UI.
- [ ] Accuracy-filtered, battery-safe location service and dynamic geofence manager.
- [ ] Clustered map view with debounced viewport loading.
- [ ] Field/simulator test results for route accuracy, geofence triggers, and battery usage.
