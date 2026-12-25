# Alerty — *"Hazard alerts, near you."*

**Alerty** is a hyperlocal hazard intelligence and live alerting platform built with **Flutter** and **Serverpod 4.2.0**, deployed on **Serverpod Cloud** (`alerty-sentinel`).

- **Live Web App (hosted on Serverpod Cloud):** https://alerty-sentinel.serverpod.space/
- **Live Serverpod API:** https://alerty-sentinel.api.serverpod.space/

---

## Problem Statement

Global earthquake and weather dashboards show raw, unpersonalized feeds without telling residents *what it means for their exact location* or notifying them in real time when a dangerous threshold is crossed nearby. **Alerty** keeps all geospatial filtering, risk scoring, subscription matching, caching, authentication, and real-time alert delivery on a **Serverpod** backend, giving users a live map, an explainable `0–100` risk score with plain-language advice, and instant WebSocket alert pushes.

---

## Features

- **Live USGS Earthquake Ingestion:** Automatically fetches the USGS GeoJSON `all_day` feed, deduplicates via unique `externalId`, and persists events in PostgreSQL.
- **Extreme Heat + Weather Awareness:** Queries Open-Meteo current temperature and apparent ("feels like") temperature per location (no API key), cached for 10 minutes in Serverpod's cache.
- **Explainable `0–100` Risk Score:** Server-side `RiskCalculator` combines magnitude-, distance-, and recency-weighted earthquakes with apparent-temperature heat thresholds (`>=35°C` Moderate, `>=40°C` High, `>=45°C` Severe) and generates tailored safety advice.
- **Hyperlocal Subscriptions & Live Streaming Alerts:** Users configure monitored coordinates (GPS or manual fallback), radius, and minimum magnitude. New or simulated events matching a subscription persist an `Alert` row and stream instantly over `AlertEndpoint.watchAlerts`.
- **Interactive Telemetry Map (English & Local Labels):** `flutter_map` with `Dark (EN)` (Esri Dark Gray Canvas + English labels), `Light (EN)` (Esri Light Gray Canvas + English labels), and `Local (OSM)` switcher, radius ring, magnitude-scaled markers, and distance-to-user calculation.
- **Role-Scoped Admin Simulator:** Accounts with `Scope.admin` unlock the Admin panel to trigger `AdminEndpoint.simulateEarthquake`, driving the exact same alert-matching and live-streaming pipeline as real USGS ingestion.

---

## Architecture

![Alerty Architecture](docs/architecture.png)

<details>
<summary>Mermaid diagram source (for GitHub / Mermaid-enabled viewers)</summary>

```mermaid
flowchart LR
    USGS["USGS GeoJSON Feed"] -->|10m FutureCall / Fallback Timer| Ingest["HazardIngestService"]
    OpenMeteo["Open-Meteo API"] -->|On Demand + 10m Cache| HazardEP["HazardEndpoint"]
    Ingest -->|Idempotent Insert| PG[("PostgreSQL<br/>HazardEvent, Subscription, Alert")]
    Ingest -->|New Events| Pipeline["AlertPipelineService"]
    Admin["Admin User (Scope.admin)"] -->|simulateEarthquake| AdminEP["AdminEndpoint"]
    AdminEP -->|Insert + Cache Invalidate| PG
    AdminEP --> Pipeline
    Pipeline -->|Persist Alert| PG
    Pipeline -->|postMessage per user| MC["Serverpod MessageCentral"]
    MC -->|Stream Alert WebSocket| AlertEP["AlertEndpoint.watchAlerts"]
    RateLimit["RateLimitMiddleware"] -->|/hazard guard| HazardEP
    Flutter["Flutter Web & Mobile Client<br/>(Generated Serverpod Client)"] -->|Auth / RPC / Stream| RateLimit
    Flutter -->|JWT Bearer| SubEP["SubscriptionEndpoint"]
    Flutter <-->|WebSocket Stream| AlertEP
    Flutter -->|Admin RPC| AdminEP
```

</details>

---

## How We Used Serverpod

Every Serverpod capability below is wired into the live backend and verified by automated tests:

| Serverpod Feature | Implementation & Purpose | File & Lines |
| --- | --- | --- |
| **Protocol Models (`.spy.yaml`) & Codegen** | Tables `HazardEvent`, `Subscription`, `Alert`; non-table DTO `RiskResult`; `serverOnly` cache wrappers `NearbyHazardsCache` and `WeatherSnapshot` | [hazard_event.spy.yaml](hello_serverpod_server/lib/src/hazards/hazard_event.spy.yaml#L1-L20), [subscription.spy.yaml](hello_serverpod_server/lib/src/subscriptions/subscription.spy.yaml#L1-L13), [alert.spy.yaml](hello_serverpod_server/lib/src/alerts/alert.spy.yaml#L1-L17), [risk_result.spy.yaml](hello_serverpod_server/lib/src/hazards/risk_result.spy.yaml#L1-L11) |
| **PostgreSQL Relations, Indexes & Migrations** | Unique `externalId` index on `HazardEvent`; `Subscription -> AuthUser` FK; `Alert -> HazardEvent` & `Alert -> Subscription` FKs with composite unique index; 2 committed migrations | [20261225090850987-add-hazard-event](hello_serverpod_server/migrations/20261225090850987-add-hazard-event/migration.sql#L1-L26), [20261225110931835-add-auth-subscriptions-alerts](hello_serverpod_server/migrations/20261225110931835-add-auth-subscriptions-alerts/migration.sql#L34-L72) |
| **RPC Endpoints** | Server-side Haversine filtering, risk computation, subscription upsert, alert history, and admin simulation | [hazard_endpoint.dart](hello_serverpod_server/lib/src/hazards/hazard_endpoint.dart#L19-L133), [subscription_endpoint.dart](hello_serverpod_server/lib/src/subscriptions/subscription_endpoint.dart#L8-L103), [alert_endpoint.dart](hello_serverpod_server/lib/src/alerts/alert_endpoint.dart#L8-L37), [admin_endpoint.dart](hello_serverpod_server/lib/src/admin/admin_endpoint.dart#L11-L75) |
| **Recurring `FutureCall` + Starter Fallback** | `HazardIngestFutureCall` scheduled via `pod.futureCalls.callRecurring(...).every(10m)` on monolith/local/Growth+, with automatic in-process fallback timer when Starter Cloud sets `futureCallExecutionEnabled=false` | [hazard_ingest_future_call.dart](hello_serverpod_server/lib/src/hazards/hazard_ingest_future_call.dart#L6-L31), [server.dart](hello_serverpod_server/lib/server.dart#L105-L143) |
| **Real-Time Streaming & MessageCentral** | `AlertPipelineService` pushes new `Alert` objects to `alerts:<authUserId>` via `session.messages.postMessage`; `AlertEndpoint.watchAlerts` returns `Stream<Alert>` from `session.messages.createStream` | [alert_pipeline_service.dart](hello_serverpod_server/lib/src/alerts/alert_pipeline_service.dart#L11-L86), [alert_endpoint.dart](hello_serverpod_server/lib/src/alerts/alert_endpoint.dart#L40-L48) |
| **Authentication & Scopes (`serverpod_auth_idp`)** | `JwtConfigFromPasswords` + `ServerpodCloudEmailIdpConfig`, `requireLogin => true` on user endpoints, `requiredScopes => {Scope.admin}` on `AdminEndpoint`, plus idempotent demo user/admin seeding | [server.dart](hello_serverpod_server/lib/server.dart#L21-L29), [admin_endpoint.dart](hello_serverpod_server/lib/src/admin/admin_endpoint.dart#L12-L16), [auth_bootstrap.dart](hello_serverpod_server/lib/src/auth/auth_bootstrap.dart#L12-L90) |
| **Serverpod Local Caching** | 5-min nearby-events cache (`nearby-hazards` group invalidated on ingestion/simulation) and 10-min Open-Meteo & `RiskResult` caches via `session.caches.local` + `CacheMissHandler` | [hazard_endpoint.dart](hello_serverpod_server/lib/src/hazards/hazard_endpoint.dart#L43-L154), [hazard_ingest_service.dart](hello_serverpod_server/lib/src/hazards/hazard_ingest_service.dart#L63-L69) |
| **Middleware & Rate Limiting** | Relic `RateLimitMiddleware` registered on `pod.server.addMiddleware` capping `/hazard` bursts at 60 req/min per IP with HTTP `429` + `Retry-After` | [rate_limit_middleware.dart](hello_serverpod_server/lib/src/middleware/rate_limit_middleware.dart#L6-L90), [server.dart](hello_serverpod_server/lib/server.dart#L31-L32) |
| **Structured Logging** | `session.log` + `[Alerty]` logs reporting fetched/inserted/skipped counts and dispatched alert counts | [hazard_ingest_service.dart](hello_serverpod_server/lib/src/hazards/hazard_ingest_service.dart#L72-L77), [alert_pipeline_service.dart](hello_serverpod_server/lib/src/alerts/alert_pipeline_service.dart#L89-L93) |
| **Serverpod Cloud Web Hosting** | `FlutterRoute` serves the compiled Flutter Web app from `web/app` and `AppConfigRoute` injects the live API URL at `/assets/assets/config.json` | [server.dart](hello_serverpod_server/lib/server.dart#L51-L61), [app_config_route.dart](hello_serverpod_server/lib/src/web/routes/app_config_route.dart#L11-L21) |

---

## Project Setup & Local Run (Windows PowerShell 5.1)

### Prerequisites
- Dart SDK (`3.14+`), Flutter SDK (`3.44+` for building/running the Flutter client), `serverpod_cli 4.2.0`, and `serverpod_cloud_cli` (`scloud`).

### 1. Configure Local Secrets (Gitignored)
Create `hello_serverpod_server/config/passwords.yaml`:

```yaml
development:
  database: 'local_dev_db_password'
  serviceSecret: 'local_dev_service_secret_alerty_2026'
  jwtHmacSha512PrivateKey: 'replace_with_32_plus_char_local_dev_jwt_secret'
  jwtRefreshTokenHashPepper: 'replace_with_32_plus_char_local_dev_refresh_pepper'
  emailSecretHashPepper: 'replace_with_32_plus_char_local_dev_email_pepper'

test:
  database: 'local_test_db_password'
  serviceSecret: 'local_test_service_secret_alerty_2026'
  jwtHmacSha512PrivateKey: 'replace_with_32_plus_char_local_test_jwt_secret'
  jwtRefreshTokenHashPepper: 'replace_with_32_plus_char_local_test_refresh_pepper'
  emailSecretHashPepper: 'replace_with_32_plus_char_local_test_email_pepper'
```

### 2. Run Server Tests & Local Backend
Embedded PostgreSQL runs automatically in Serverpod 4.2.0 (`dataPath` configured in `development.yaml` / `test.yaml`).

```powershell
cd hello_serverpod_server
dart test
dart run bin/main.dart --apply-migrations
```

### 3. Run or Build the Flutter App (Workspace Toggle Gotcha)
The root [pubspec.yaml](pubspec.yaml) excludes `hello_serverpod_flutter` by default so `scloud deploy`'s `dart pub get --enforce-lockfile` succeeds without Flutter SDK resolution errors.

- **To run/build Flutter locally:**
  1. Temporarily add `- hello_serverpod_flutter` back under `workspace:` in root `pubspec.yaml`.
  2. Run `flutter pub get` from repo root.
  3. Run `flutter run -d chrome --dart-define=SERVER_URL=http://localhost:8080` inside `hello_serverpod_flutter` (or build web via `flutter build web --base-href /` and copy `build/web` to `hello_serverpod_server/web/app`).
  4. **Before every `scloud deploy`:** remove `- hello_serverpod_flutter` from root `pubspec.yaml` and run `dart pub get`.

---

## Deploy to Serverpod Cloud

1. Ensure the 3 auth secrets are set once on Serverpod Cloud (`hello_serverpod_server`):

```powershell
$rng = New-Object System.Security.Cryptography.RNGCryptoServiceProvider
function New-Secret { $b = New-Object byte[] 32; $rng.GetBytes($b); [Convert]::ToBase64String($b) }
scloud --token $env:SERVERPOD_CLOUD_TOKEN password set jwtHmacSha512PrivateKey (New-Secret) --project alerty-sentinel
scloud --token $env:SERVERPOD_CLOUD_TOKEN password set jwtRefreshTokenHashPepper (New-Secret) --project alerty-sentinel
scloud --token $env:SERVERPOD_CLOUD_TOKEN password set emailSecretHashPepper (New-Secret) --project alerty-sentinel
```

2. Ensure `hello_serverpod_flutter` is excluded from root `pubspec.yaml` and `dart pub get --enforce-lockfile` passes.
3. Deploy from `hello_serverpod_server`:

```powershell
scloud --token $env:SERVERPOD_CLOUD_TOKEN --yes --non-interactive deploy alerty-sentinel
```

---

## 60–90 Second Demo Script

1. **Live Web App & Map (0:00–0:20):** Open https://alerty-sentinel.serverpod.space/ and click **Demo User** (or sign up via email) to enter the **Map & Risk** dashboard. Switch cities (`Tokyo` / `Gwalior` / `SF`) and toggle `Dark (EN)` / `Light (EN)` / `Local (OSM)` to show real USGS earthquakes plotted with distance and magnitude colors.
2. **Explainable Risk Score & Caching (0:20–0:35):** Point to the top `0–100` Risk Arc Gauge showing live **Open-Meteo** temperature/apparent temperature, seismic score, heat score, and rule-based safety advice.
3. **Serverpod Cloud Logs & Ingestion (0:35–0:50):** In PowerShell, run:
   ```powershell
   scloud --token $env:SERVERPOD_CLOUD_TOKEN log --project alerty-sentinel --since 30m --limit 30
   ```
   Show the `[Alerty] USGS ingestion complete: fetched=..., inserted=..., skipped=...` logs and database migration output.
4. **Live Subscription + Admin Simulation + Real-Time Alert Stream (0:50–1:30):**
   - Open **Settings**, set a monitored location (e.g., Gwalior `26.2183, 78.1828`, radius `200 km`, min magnitude `3.0`), and click **Save Subscription**.
   - Sign out and click **Demo Admin** (unlocks the **Admin** tab via `Scope.admin`), save the same subscription for Admin, open the **Admin** tab, select **Strong (M5.8)**, and click **Simulate Earthquake Now**.
   - Show the **live red alert banner & snackbar** popping immediately over the WebSocket `watchAlerts` stream, the **Alerts** tab updating live, and the **Map & Risk** gauge jumping into **High/Severe** with the `[SIM]` marker on the map.
