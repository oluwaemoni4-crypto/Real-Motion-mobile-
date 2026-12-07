# RealMotion AI Mobile — Build Guide

Native Android app (Kotlin + Jetpack Compose). All AI runs on-device.
This guide gets you from this source folder to an installable, signed APK.

> **Important:** this source was written but **not compiled** in the environment
> that produced it (no Android toolchain was available there). Build it once and
> fix any compile error your toolchain reports — see *Troubleshooting*.

---

## 1. What you need

| Tool | Version |
|---|---|
| JDK | 17 (Temurin or Android Studio's bundled JDK) |
| Android SDK | Platform 34, Build-Tools 34.0.0 |
| Gradle | 8.7 (the wrapper downloads it for you) |
| Android Studio | Ladybug (2024.2) or newer — optional, CLI works too |

Target device: **ARM64 (arm64-v8a)**, Android 8.0 (API 26) or newer, 8 GB RAM recommended.

---

## 2. Build with Android Studio (easiest)

1. **File → Open** and select this `RealMotionAI-Mobile` folder.
2. Let Gradle sync (it downloads the wrapper, AGP 8.5.2 and the dependencies).
3. **Build → Build Bundle(s) / APK(s) → Build APK(s)**.
4. The APK appears in `app/build/outputs/apk/`.

## 3. Build from the command line

```bash
# from this folder
export JAVA_HOME=/path/to/jdk-17
export ANDROID_HOME=/path/to/Android/Sdk

./gradlew assembleRelease        # signed release (see §4)
./gradlew assembleDebug          # quick debug build
```

Outputs (ABI splits are enabled):

```
app/build/outputs/apk/release/app-arm64-v8a-release.apk      <- install this on modern phones
app/build/outputs/apk/release/app-armeabi-v7a-release.apk
app/build/outputs/apk/release/app-universal-release.apk      <- works on any device
```

Install on a connected phone:

```bash
adb install -r app/build/outputs/apk/release/app-arm64-v8a-release.apk
```

---

## 4. Release signing

The build reads signing details from `keystore.properties` in the project root.
**If that file is absent, the release build is signed with the debug key** so you
still get an installable APK for testing. For a real release, create your own key.

### 4.1 Create a keystore (once)

```bash
./scripts/generate-keystore.sh
# or manually:
keytool -genkeypair -v -keystore realmotion-release.jks \
  -alias realmotion -keyalg RSA -keysize 2048 -validity 10000
```

### 4.2 Point the build at it

```bash
cp keystore.properties.example keystore.properties
# then edit keystore.properties with your paths and passwords
```

`keystore.properties`:

```properties
storeFile=realmotion-release.jks
storePassword=********
keyAlias=realmotion
keyPassword=********
```

### 4.3 Verify the signature

```bash
$ANDROID_HOME/build-tools/34.0.0/apksigner verify --print-certs \
  app/build/outputs/apk/release/app-arm64-v8a-release.apk
```

### 4.4 Keep the key safe

- **Back the keystore up offline** (a password manager or an encrypted drive).
  If you lose it you cannot ship updates to the same app id.
- **Never commit** `*.jks` / `*.keystore` / `keystore.properties` — they are in
  `.gitignore` already.
- **Never share** the keystore or its passwords. Anyone with them can sign an
  update that your users' phones will accept.
- For CI, store the keystore as a base64 secret (see §5).

---

## 5. Build the APK without a PC (GitHub Actions)

`.github/workflows/build-apk.yml` builds a **signed release APK** in the cloud.

1. Push this project to a GitHub repository.
2. Base64-encode your keystore and add four repository secrets
   (**Settings → Secrets and variables → Actions**):

   ```bash
   base64 -w0 realmotion-release.jks      # copy the output
   ```

   | Secret | Value |
   |---|---|
   | `KEYSTORE_BASE64` | the base64 output above |
   | `KEYSTORE_PASSWORD` | your store password |
   | `KEY_ALIAS` | `realmotion` |
   | `KEY_PASSWORD` | your key password |

3. Run the **Build APK** workflow (Actions tab → Run workflow).
4. Download the APK from the run's **Artifacts** section.

---

## 6. First run on the phone

1. Install the APK (you may need to allow "Install unknown apps" for your file manager).
2. Open **AI Model Library** and download the models you need (see
   `MODELS-AND-LICENCES.md`). The MediaPipe models are small and Apache-2.0.
3. The InSwapper / InsightFace / RVC models are **not bundled** — add them from
   their official sources or supply your own authorized files.
4. After the models are downloaded, the app works **offline**.

---

## 7. Troubleshooting

| Symptom | Fix |
|---|---|
| `Unsupported class file major version` | Use JDK 17, not 21+ |
| `SDK location not found` | Set `ANDROID_HOME` or add `local.properties` with `sdk.dir=...` |
| `Failed to find Build Tools 34.0.0` | Install it in the SDK Manager |
| Compile error in a screen | The code was not compiled before delivery; fix the reported line |
| App installs but a studio says "Model needed" | Download that model in AI Model Library |
| Face swap does nothing | InSwapper model not installed (licence-restricted) |

---

## 8. Project layout

```
app/src/main/java/com/realmotion/ai/
  MainActivity.kt            navigation + Compose host
  RealMotionApp.kt           application singletons
  core/                      ModelRegistry, ModelManager, HardwareCapabilities, SettingsStore
  ai/                        FaceEngine, FaceSwapEngine, ClothingEngine, VoiceEngine,
                             VoiceRecorder, NeuralVoiceConverter, VideoPipeline, ImageOps
  ui/screens/                Dashboard, Face, Clothing, Voice, LiveCamera, Video, ModelLibrary, Settings
  ui/components/             shared Compose widgets
  ui/theme/                  premium dark theme
app/src/main/res/            strings, colors, theme, launcher icon, file paths
```
