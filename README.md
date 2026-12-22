# Ambient Weather Watch App (Wear OS)

A standalone Wear OS app written in Kotlin and Jetpack Compose for Wear OS that displays live weather conditions from your personal [Ambient Weather](https://ambientweather.net/) station using the **Official Ambient Weather REST API v1**.

Built for **Wear OS 3.0+ round watches (API 30+)**—including **Google Pixel Watch (1/2/3+)**, **Samsung Galaxy Watch (4/5/6/7/8/Ultra)**, and **OnePlus Watch (2/3)**—and configured by default for the **2000 Block Cottle** station (with support for any station on your Ambient Weather account).

## Features

- **OLED-optimized round watch UI** built with Wear Compose (`ScalingLazyColumn`, `TimeText`, `PositionIndicator`, `Vignette`), with responsive sizing for both small (40mm) and large (44mm–47mm) round displays.
- **Hardware rotary scrolling** out of the box for both Pixel Watch crowns and Samsung Galaxy Watch rotating/touch bezels.
- **US Imperial units** (°F, mph, in, inHg) with temperature-reactive accent colors.
- **Hero glance view**: Station name, outdoor temperature, feels-like temperature, relative humidity, and last-updated timestamp.
- **Scrollable sensor cards**:
  - **Wind**: Sustained speed, current gust, 16-point compass direction & degrees, and daily max gust.
  - **Rain**: Daily, hourly rate, event, and monthly rainfall totals.
  - **Solar & UV**: UV index with EPA exposure category and solar radiation (W/m²).
  - **Atmosphere**: Relative barometric pressure (inHg) and dew point (°F, with Magnus-Tetens fallback).
  - **Soil Moisture**: Channel 1 soil humidity (`soilhum1`) and sensor battery status (`battsm1`).
  - **Indoor** *(automatic)*: Displayed automatically when your station reports indoor temperature/humidity.
- **Battery-friendly refresh**: Automatically refreshes when waking the app (with a 60-second cooldown to respect Ambient Weather API rate limits), plus a manual **Refresh** button.
- **Safe credential handling**: API keys are loaded from `local.properties` (gitignored) into `BuildConfig` — never committed to Git.

## Prerequisites

- **Android Studio** (Otter / 2026.x or newer recommended, with Android SDK Platform 36).
- **Any Wear OS 3.0+ (API 30+) watch** — e.g., Google Pixel Watch 1/2/3+, Samsung Galaxy Watch 4/5/6/7/8/Ultra, OnePlus Watch 2/3, or a Wear OS emulator. *(Older pre-2021 Tizen-based Samsung Galaxy Watch 3 and earlier are not supported.)*
- An **Ambient Weather API Key** and **Application Key** from your [Ambient Weather Account](https://ambientweather.net/account).

## 1. Configure Ambient Weather API Keys

1. Sign in at [ambientweather.net/account](https://ambientweather.net/account) and scroll to **API Keys**.
2. Create an **Application Key** (identifies this watch app) and an **API Key** (identifies your account).
3. Copy `local.properties.example` to `local.properties` (if not already present) and fill in your keys:

```properties
sdk.dir=/Users/YOUR_USERNAME/Library/Android/sdk
AMBIENT_API_KEY=your_ambient_api_key_here
AMBIENT_APP_KEY=your_ambient_application_key_here
AMBIENT_MAC_ADDRESS=F8:B3:B7:8E:50:34
```

> **Note:** `local.properties` is listed in `.gitignore` so your credentials will never be pushed to GitHub. You can also supply `AMBIENT_API_KEY` and `AMBIENT_APP_KEY` as environment variables if building from CI or the terminal.

## 2. Open and Debug in Android Studio

1. Open **Android Studio** and choose **Open** → select this folder (`~/code/ambient-watch-app`).
2. Wait for Gradle Sync to finish.
3. Two shared Run/Debug configurations are pre-configured in `.run/` and appear automatically in Android Studio's toolbar dropdown:
   - **Debug Watch App** — builds the `debug` variant, launches `MainActivity` with the Java/Kotlin debugger attached, and automatically opens & clears Logcat.
   - **Unit Tests** — runs `:app:testDebugUnitTest`.
4. Choose your target device in the toolbar (either your paired **Pixel Watch 2** or a **Wear OS Large Round** AVD created in **Device Manager**), then click **Debug 🐞** or **Run ▶**.
5. Or build a debug APK from the terminal:

```bash
./gradlew assembleDebug
```

The APK will be generated at:

```text
app/build/outputs/apk/debug/app-debug.apk
```

## 3. Sideload onto Your Wear OS Watch

Make sure your Mac and watch are connected to the **same Wi-Fi network**.

### Step A: Enable Developer Options & Wireless Debugging on the Watch

- **Google Pixel Watch:** Open **Settings → System → About → Versions**, then tap **Build number** 7 times.
- **Samsung Galaxy Watch (4/5/6/7/8/Ultra):** Open **Settings → About watch → Software information**, then tap **Software version** 5 times.

Then on either watch:
1. Go back to **Settings → Developer options**.
2. Enable **ADB debugging** and **Wireless debugging** (confirm *"Always allow on this network"*).

### Step B: Pair and Install via `adb`

1. In **Wireless debugging** on the watch, tap **Pair new device**. Note the **IP:port** and **6-digit pairing code**.
2. On your Mac, run:

```bash
adb pair <WATCH_IP>:<PAIR_PORT>
# Enter the 6-digit pairing code when prompted
```

3. Return to the main **Wireless debugging** screen on the watch and note the **IP address & Port** shown at the top (different from the pairing port), then connect and install:

```bash
adb connect <WATCH_IP>:<CONNECT_PORT>
adb devices
./gradlew installDebug
```

Or install the built APK directly:

```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

4. Open the **Ambient Weather** app from your Pixel Watch 2 app launcher!
5. *(Recommended)* Turn off **Wireless debugging** on the watch when finished to conserve battery.

## 4. Run Unit Tests

```bash
./gradlew testDebugUnitTest
```

## 5. Creating a GitHub Release

This repository is set up for both **local signed releases** and **automated GitHub Actions releases** via [.github/workflows/release.yml](.github/workflows/release.yml).

### One-Time: Generate a Release Signing Keystore

```bash
keytool -genkeypair -v \
  -keystore ~/.android/ambient-watch-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias ambientwatch
```

> Keep this `.jks` file backed up securely outside the repo (`*.jks` and `*.keystore` are gitignored).

### Option A: Automated Release via GitHub Actions (Recommended)

1. In your GitHub repo (**Settings → Secrets and variables → Actions**), add:
   - `RELEASE_KEYSTORE_BASE64` — output of `base64 -i ~/.android/ambient-watch-release.jks | pbcopy`
   - `RELEASE_STORE_PASSWORD`, `RELEASE_KEY_ALIAS` (`ambientwatch`), `RELEASE_KEY_PASSWORD`
   - *(Optional, for private personal builds)* `AMBIENT_API_KEY`, `AMBIENT_APP_KEY`, `AMBIENT_MAC_ADDRESS`
2. Tag and push a release:

```bash
git tag v1.0.0
git push origin v1.0.0
```

GitHub Actions will run the unit tests, build the minified signed APK (`ambient-watch-app-v1.0.0.apk`) + SHA-256 checksum, and publish a GitHub Release automatically.

### Option B: Build & Publish a Release Locally

1. Add the four `RELEASE_*` keys from `local.properties.example` to your local `local.properties`.
2. Build and publish with the GitHub CLI:

```bash
./gradlew testDebugUnitTest assembleRelease -PversionName=1.0.0
gh release create v1.0.0 \
  app/build/outputs/apk/release/app-release.apk#ambient-watch-app-v1.0.0.apk \
  --title "Ambient Weather Watch App v1.0.0" \
  --generate-notes
```

### Sideloading a Release APK

Download the `.apk` from the GitHub Releases page and install it onto your paired Pixel Watch 2:

```bash
adb install -r ambient-watch-app-v1.0.0.apk
```

## Project Structure

```text
ambient-watch-app/
├── app/
│   ├── build.gradle.kts
│   ├── proguard-rules.pro
│   └── src/
│       ├── main/
│       │   ├── AndroidManifest.xml
│       │   ├── java/com/billroth/ambientwatch/
│       │   │   ├── MainActivity.kt
│       │   │   ├── data/
│       │   │   │   ├── AmbientModels.kt
│       │   │   │   └── AmbientWeatherRepository.kt
│       │   │   └── ui/
│       │   │       ├── WeatherScreen.kt
│       │   │       ├── WeatherViewModel.kt
│       │   │       └── theme/Theme.kt
│       │   └── res/
│       └── test/java/com/billroth/ambientwatch/data/
│           └── AmbientModelsTest.kt
├── gradle/
│   └── libs.versions.toml
├── build.gradle.kts
├── settings.gradle.kts
├── local.properties.example
├── LICENSE
├── architecture.md
└── README.md
```

See [architecture.md](architecture.md) for a detailed breakdown of the app's MVVM structure, Wear OS UI choices, API/credential design, and extension points.

## License

Copyright (c) 2026 Bill Roth. Offered under the **BSD 3-Clause License**. See [LICENSE](LICENSE) for details.
