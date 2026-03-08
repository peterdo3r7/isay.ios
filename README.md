# isay.ios

SwiftUI iOS client for WhisperLiveKit (`wlk`) + Ollama.

This repo is a Swift package that contains a minimal SwiftUI app demonstrating:

- Microphone capture (AVAudioEngine)
- Streaming audio to WhisperLiveKit via WebSocket
- Receiving live transcription events
- Sending transcripts to Ollama via HTTP

## Getting started

### 1) Open in Xcode

You can open this as a Swift Package in Xcode (recommended):

1. Open Xcode.
2. Choose **File > Open...** and select `Package.swift` in this folder.

Alternatively, generate an Xcode project:

```bash
swift package generate-xcodeproj
open isay.xcodeproj
```

### 2) Configure app settings

- Add a **Microphone Usage Description** to your app's `Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Needed to send audio to the transcription server.</string>
```

- Update network settings if needed (App Transport Security / local server).

### 3) Run the app

By default the app connects to:
- WhisperLiveKit: `ws://localhost:8000/asr`
- Ollama (text LLM): `http://localhost:11434`

You can change those URLs in `SettingsView.swift`.

---

## Notes

This scaffold is a starting point. It’s intentionally minimal so you can adapt it to your needs (UI style, prompt logic, conversation context, etc.).
