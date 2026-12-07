# Models and Licences

RealMotion AI Mobile runs every model **on the device**. This app **bundles no
model weights**. The AI Model Library downloads the open models from their
official sources and lets you add the restricted ones yourself.

> The download URLs below are the official sources recorded in
> `core/ModelRegistry.kt`. They were **not fetched or tested** in the
> environment that produced this source — verify each one before relying on it.

## Open models (downloaded by the app)

| Model | Category | Licence | Source |
|---|---|---|---|
| MediaPipe Face Detection (short-range) | face | Apache-2.0 | `storage.googleapis.com/mediapipe-models/face_detector/...` |
| MediaPipe Face Landmarker (478 pts) | face | Apache-2.0 | `storage.googleapis.com/mediapipe-models/face_landmarker/...` |
| MediaPipe Selfie / Body Segmentation | clothing | Apache-2.0 | `storage.googleapis.com/mediapipe-models/image_segmenter/...` |

These are small (1–4 MB), CPU-friendly and safe to redistribute under Apache-2.0.

## Restricted models (NOT bundled — you supply them)

| Model | Category | Licence | Where to get it |
|---|---|---|---|
| InSwapper 128 | face swap | InsightFace — **non-commercial** | Official InsightFace release; accept its terms |
| InsightFace Buffalo-L | face analysis | Non-commercial research | Official InsightFace model zoo |
| RVC voice model | voice | Depends on the voice | You supply a `.onnx` you are authorized to use |

RealMotion AI **does not redistribute** these weights. The app links to the
official source and stores the file locally once you obtain it. Respect each
licence — several forbid commercial use.

## What each model enables

- **Face detection + landmarks** → Face Studio detection/tracking, Live Camera
  tracking, Video Studio "Face landmarks" effect.
- **Selfie/body segmentation** → Clothing Studio segmentation, recolour and
  garment replacement.
- **InSwapper 128 (+ ArcFace embedding)** → Face Studio face swap. Without it,
  the swap button reports that the model is missing; it never fakes a result.
- **RVC voice model** → Voice Studio neural conversion. Without it, Voice Studio
  uses the built-in DSP engine (pitch, tone, presets).

## Adding a model manually

1. Open **AI Model Library** and note the file path shown for the model.
2. Place the file in the app's private `models/` folder (or use the in-app
   download for the open models).
3. Tap **Verify** to confirm it is present.

## Responsible use

Use reference faces, garments and voices only when you own them or have explicit
permission. RealMotion AI is not built for deceptive impersonation or
non-consensual identity manipulation.
