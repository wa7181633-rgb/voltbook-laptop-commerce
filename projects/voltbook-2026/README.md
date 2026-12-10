# VoltBook 2026

Standalone Flutter laptop-commerce workspace. Uses Flutter 3 / Dart 3, Riverpod 2.6 and Dio 5.7, matching the existing VoltBook mobile stack without editing the existing app.

## Modules
- 2026-inspired dark bento storefront with adaptive product grid.
- Deterministic explainable AI-style recommender (no paid API key).
- Interactive side-by-side specs comparison, up to four devices.
- Gesture-driven perspective showcase. This is a 3D-style Flutter transform, not a photorealistic GLB/GLTF mesh renderer.
- Cart and local demo checkout. No real payment is collected.
- Modular Antigravity-ready source and widget test.

## Run
```bash
cd projects/voltbook-2026
flutter pub get
flutter analyze
flutter test
flutter run
```

## Production requirements
Connect a trusted inventory API; enforce stock reservation and order validation server-side; add authenticated checkout and verified payment webhooks; store payment credentials only on the server; replace demo product imagery with owned/CDN-hosted assets. The current checkout is deliberately local-only.
