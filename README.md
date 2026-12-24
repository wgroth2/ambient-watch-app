# Station Watch for Ambient Weather (Wear OS + Phone Companion)

**Goal:** Unofficial companion app for Ambient Weather stations—a clean, **zero-bloat**, **free & open-source** (BSD 3-Clause) Wear OS watch app that puts your personal [Ambient Weather](https://ambientweather.net/) station's real sensor data right on your wrist—no ads, no telemetry, no subscriptions, and no middleman servers.

Built in Kotlin and Jetpack Compose for **Wear OS 3.0+ round watches (API 30+)**—including **Google Pixel Watch (1/2/3+)**, **Samsung Galaxy Watch (4/5/6/7/8/Ultra)**, and **OnePlus Watch (2/3)**—paired with any Android 8.0+ phone using the **Official Ambient Weather REST API v1**.

## Consumer Setup Flow

1. **Install on Phone & Watch** (from Google Play's single listing or sideloaded APKs).
2. **Add API Key on Phone:** Open **Station Watch for Ambient Weather** on your phone, paste your personal Ambient Weather **API Key**, and tap **Find Stations**. Your station(s) are discovered automatically by **Station Name** (auto-selected if you have one; pick from a list if you have multiple).
3. **Sync & Open on Watch:** Tap **Sync to Watch** (persistent via Google Play Services' Wearable `DataClient`, so it works even if you install the watch app *after* entering your key!). Open the watch app to view live weather.
4. **Watch-First Play Store Discovery:** If a user discovers and installs the app on their watch *first* (without the phone app), the watch detects the missing phone companion via `CapabilityClient` and shows an **"Install on Phone"** button that opens this app's Google Play Store listing directly on their paired phone. Once installed, it switches to **"Open on Phone"** and syncs automatically.

## Features

- **Phone Companion (`:mobile`):** Material 3 setup UI with direct link to `ambientweather.net/account`, automatic station discovery by name, live watch connection status, one-tap **Sync to Watch**, and **Install Watch App on Watch** prompt.
- **Wear OS App (`:wear`):** OLED-optimized round watch UI (`ScalingLazyColumn`, `TimeText`, `PositionIndicator`, `Vignette`) with responsive sizing for small (40mm) and large (44mm–47mm) round watches plus hardware rotary scrolling (Pixel Watch crown & Samsung rotating/touch bezel).
- **Watch Face Complications:** Supports `SHORT_TEXT` (`51°` / `80%`), `LONG_TEXT` (`50.9°F · RH 80% · SW 3 mph`), and `RANGED_VALUE` (temperature gauge arc) slots on any Wear OS 3.0+ watch face; refreshes every 15 minutes and immediately when synced from the phone.
- **Wear OS Tile:** Swipe right from the watch face for a glanceable ProtoLayout card showing station name, temperature, feels-like, humidity, wind, and daily rain, with a **Details** chip to open the full dashboard.
- **Rich US Imperial Metrics:** Outdoor temperature, feels-like, humidity, Wind (speed, gust, 16-point compass, daily max), Rain (daily, hourly, event, monthly), Solar & UV, Atmosphere (pressure & dew point), Soil Moisture + battery, and automatic Indoor readings.
- **Battery-Friendly:** On-demand refresh with a 60-second wake cooldown and zero background polling.
- **Shared Core (`:common`):** Single Ambient Weather REST API v1 client, JSON models, Data Layer constants, and JVM unit tests shared by both apps.

## Prerequisites

- **Android Studio** (Otter / 2026.x or newer, Android SDK Platform 36).
- **Any Wear OS 3.0+ (API 30+) watch** + **Android 8.0+ (API 26+) phone** (or paired Phone + Wear OS emulators in Android Studio).
- A developer **Ambient Weather Application Key** (`AMBIENT_APP_KEY`) from [ambientweather.net/account](https://ambientweather.net/account).

## 1. Developer Build Configuration

Only the developer **Application Key** (`AMBIENT_APP_KEY`) is required at build time. End users enter their own personal **API Key** in the phone companion app at runtime.

Copy `local.properties.example` to `local.properties` (gitignored):

```properties
sdk.dir=/Users/YOUR_USERNAME/Library/Android/sdk
AMBIENT_APP_KEY=your_developer_application_key_here

# Optional local-dev convenience pre-fill (leave blank for Play Store / public builds)
AMBIENT_API_KEY=
AMBIENT_MAC_ADDRESS=
```

## 2. Open and Debug in Android Studio

1. Open **Android Studio** and choose **Open** → select `~/code/ambient-watch-app`.
2. Wait for Gradle Sync to finish.
3. Three shared Run/Debug configurations in `.run/` appear automatically in the toolbar:
   - **Debug Phone Companion** (`:mobile`) — launches the Material 3 setup app on your phone/phone AVD.
   - **Debug Watch App** (`:wear`) — launches the Wear OS dashboard on your watch/watch AVD.
   - **Unit Tests** — runs `:common:testDebugUnitTest`.
4. **Testing Both Sides on Emulators:** In **Device Manager**, click **⋮** next to your Wear OS AVD (`Pixel Watch 2`) → **Pair Wearable** → pair with your Phone AVD (`Samsung S24`), then run **Debug Phone Companion** on the phone AVD and **Debug Watch App** on the watch AVD.

## 3. Sideloading onto Real Devices (Phone + Watch)

### Phone Companion (`:mobile`)
```bash
./gradlew :mobile:installDebug
```

### Wear OS Watch (`:wear`)
1. Enable Developer Options on the watch:
   - **Google Pixel Watch:** **Settings → System → About → Versions** → tap **Build number** 7 times.
   - **Samsung Galaxy Watch (4/5/6/7/8/Ultra):** **Settings → About watch → Software information** → tap **Software version** 5 times.
2. Go to **Settings → Developer options** → enable **ADB debugging** and **Wireless debugging**.
3. Pair, connect, and install over Wi-Fi:

```bash
adb pair <WATCH_IP>:<PAIR_PORT>
adb connect <WATCH_IP>:<CONNECT_PORT>
./gradlew :wear:installDebug
```

## 4. Run Unit Tests & Build Release APKs

```bash
./gradlew :common:testDebugUnitTest :wear:testDebugUnitTest :wear:assembleRelease :mobile:assembleRelease
```

## 5. Creating a GitHub Release

This repository includes [.github/workflows/release.yml](.github/workflows/release.yml), which builds and publishes both **Wear OS** (`-wear.apk`) and **Phone Companion** (`-phone.apk`) release APKs + SHA-256 checksums automatically whenever you push a `v*` tag:

```bash
git tag v1.0.0
git push origin v1.0.0
```

Add `RELEASE_KEYSTORE_BASE64`, `RELEASE_STORE_PASSWORD`, `RELEASE_KEY_ALIAS`, `RELEASE_KEY_PASSWORD`, and `AMBIENT_APP_KEY` under **GitHub → Settings → Secrets and variables → Actions** for signed releases.

## Project Structure

```text
ambient-watch-app/
├── common/     # Shared Ambient Weather API v1 client, models, Data Layer constants, unit tests
├── wear/       # Wear OS Compose watch app, DataStore, WearableListenerService
├── mobile/     # Material 3 Android phone companion for API key & station setup
├── .run/       # Shared Android Studio Run/Debug configurations
├── .github/workflows/release.yml
├── architecture.md
├── LICENSE
└── README.md
```

See [INSTALL_GUIDE.md](INSTALL_GUIDE.md) for end-user sideloading instructions (also accessible inside the phone companion app under **Documentation & Help**), [docs/privacy.html](docs/privacy.html) ([live Privacy Policy](https://wgroth2.github.io/ambient-watch-app/privacy.html)), and [architecture.md](architecture.md) for a detailed breakdown of the 3-module architecture and design decisions.

## License

Copyright (c) 2026 Bill Roth. Offered under the **BSD 3-Clause License**. See [LICENSE](LICENSE) for details.
