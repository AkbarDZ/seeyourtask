# SeeYourTask — System Requirements (Android)

Minimum and recommended device specifications for running **SeeYourTask** (built with Flutter 3.41.6, Supabase Realtime, custom avatar cropping, and task image/document artifacts).

---

## Minimum vs. Recommended Specifications

| Component | Minimum | Recommended |
| :--- | :--- | :--- |
| **Android Version** | **Android 7.0 (Nougat, API 24)**<br>*(Flutter 3.41.6 default `minSdk`)* | **Android 11.0+ (API 30+)**<br>*(Optimized for Android 11–16)* |
| **CPU / Architecture** | **Quad-core 1.5 GHz**<br>ARMv7 (32-bit) or ARM64 (64-bit) | **Octa-core 2.0 GHz+**<br>ARM64 (64-bit) for smooth 60–120 FPS Kanban/Timeline scrolling & avatar cropping |
| **RAM** | **2 GB RAM** | **4 GB+ RAM**<br>*(Recommended for decoding/cropping high-resolution photos & viewing image/PDF artifacts)* |
| **Storage (Free Space)** | **150 MB free internal storage**<br>*(~67 MB universal release APK + extracted runtime & cache)* | **300 MB+ free internal storage**<br>*(Headroom for cached avatars, temporary artifact previews up to 3 MB each, and future updates)* |

---

## Additional Requirements & Notes

- **Network Connection:** Active Wi-Fi or 4G/5G mobile data is required for Supabase Authentication, Realtime board/client-request updates, and uploading/downloading avatars and task artifacts. *(Offline Demo Mode can be explored without internet.)*
- **Optional Hardware & Permissions:** Camera and Media/Gallery access are only required when uploading a custom profile picture or attaching images/documents to tasks.
- **APK Size Optimization Tip:** The universal release APK (`flutter build apk --release`) bundles all CPU architectures (~67 MB). Building with `flutter build apk --release --split-per-abi` reduces the per-device APK size to roughly **22–28 MB**.
