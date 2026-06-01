# Interval Fasting — iOS app

A native SwiftUI app for tracking intermittent fasting. Pick a protocol
(14:10, 16:8, 18:6, 20:4, OMAD, or a custom window), start the timer, and the
app tracks your progress, the fasting stage your body is in, your history, and
your streak — with a local notification when you hit your goal.

## Features

- **Live fasting timer** with a circular progress ring and time-to-goal.
- **Protocols**: built-in presets plus a custom fasting window.
- **Fasting stages**: shows what's happening in your body (fat burning,
  ketosis, autophagy, …) and what's next.
- **Editable start time** so you can back-date a fast you forgot to log.
- **History** of past fasts with goal-reached status, swipe to delete.
- **Stats**: current streak, completed fasts, longest and average fast.
- **Local notification** fired when the goal is reached.
- All data persists locally via `UserDefaults` (no account, no network).

## Project layout

```
ios/
├── project.yml                      # XcodeGen project definition
├── IntervalFasting/
│   ├── App/IntervalFastingApp.swift # @main entry + TabView root
│   ├── Models/                      # FastingProtocol, FastingSession, FastingStage
│   ├── Services/                    # FastingStore, NotificationManager, TimeFormatting
│   ├── Views/                       # Timer, Ring, ProtocolPicker, EditStart, History, Stats
│   └── Resources/                   # Info.plist, Assets.xcassets
└── IntervalFastingTests/            # Unit tests for the core logic
```

## Building & running

The project is defined with [XcodeGen](https://github.com/yonyz/XcodeGen) so the
`.xcodeproj` stays out of version control and is generated on demand.

```bash
brew install xcodegen        # one-time
cd ios
xcodegen generate            # creates IntervalFasting.xcodeproj
open IntervalFasting.xcodeproj
```

Then select the **IntervalFasting** scheme and run on an iOS 17+ simulator or
device (Cmd-R). Run the tests with Cmd-U.

If you prefer not to use XcodeGen, create a new iOS App project in Xcode
(SwiftUI lifecycle, iOS 17+) and drag the contents of `IntervalFasting/` into
it, then add `IntervalFastingTests/` to a unit-test target.

## Requirements

- Xcode 15+
- iOS 17.0+
