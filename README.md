# Drift

A daily self-reflection ritual: one thoughtful question a day, a short written answer, and a follow-up that keeps the conversation going.

## Features

- Curated daily question pool across 8 categories (reflection, gratitude, challenge, relationships, growth, future, senses, meaning)
- Short-form compose flow designed for 30-second answers
- Offline AI-style follow-up engine (stub provider, no network required)
- Past entries browser for rereading your history
- Calm, letter-like design with no streaks or scores

## Tech Stack

SwiftUI · Swift 6 · iOS 17+ · XcodeGen

## Getting Started

```bash
xcodegen generate
xcodebuild -project Drift.xcodeproj -scheme Drift \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

Run tests:

```bash
xcodebuild -project Drift.xcodeproj -scheme Drift \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```
