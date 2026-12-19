# Unipapers Capture performance log

Measured 2026-12-18 on build `6f62d80` (macOS 26.5, Apple silicon, production `swiftc -O` build, fresh process each run).

| Phase | Measured | Verdict |
| --- | --- | --- |
| Idle footprint (app sitting in the menu bar) | 76 MB RSS, 0.0 % CPU, 0.15 s CPU total in the first 27 s | Nothing to cut |
| Launch: `CaptureController` init (window, views, SF Symbols) | 55–62 ms, once per launch | Not user-visible; no gain from deferring |
| Draw one popup state (offscreen) | 17–34 ms | No hotspot |
| `SFSpeechRecognizer` init + `isAvailable`, done on every ⌘U | 3.6–7.5 ms + 0.8–1.4 ms (6 fresh processes) | Pre-warming would save under 10 ms: not worth the code |
| Per keystroke (`refreshPlaceholder` trims the text) | O(n) on a prompt of a few hundred characters | Not measurable |

Removed already: the halftone background (`DitherView`) redrew about 3,400 rectangles on every draw. The popup now uses the OS material, so that cost is zero.

Not measured:
- **⌘U to listening on the mic path** (`AVAudioEngine` start). It needs the Microphone permission, and every rebuild is ad-hoc signed, so macOS asks again. Measure it on a build that already has the permission.
- **Hotkey to popup on screen.** It needs the app to take focus, which interrupts whatever is in front.

No change was made for performance: nothing measured is slow enough to win an alternated-pair comparison.
