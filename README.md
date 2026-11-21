# climanet

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Web version on the local network

Build the site once, then serve it from a computer on the station's network:

```sh
flutter build web --release --no-web-resources-cdn
python3 -m http.server 8080 --bind 0.0.0.0 -d build/web
```

Open `http://<that-computer's-ip>:8080` in a browser on a phone, tablet or computer on the same
network. It connects to `broker.emqx.io` over WSS on its own (Conexión changes it). Serve it on the
local network only (spec 008 D9): it is plain http, and anyone who can open the page can drive the
gate. Stop the server with Ctrl+C.
