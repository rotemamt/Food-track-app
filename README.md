# MassTrack

A Hebrew (right-to-left) iPhone app for tracking nutrition and body weight during a controlled muscle-mass bulk.

Personal project: I defined the features and design, and built it with Claude Code.

> This is a showcase. The full source code is private; I am happy to walk through it.

<p>
<img src="screenshots/today.png" width="30%" alt="Today">
<img src="screenshots/weight.png" width="30%" alt="Weight">
<img src="screenshots/progress.png" width="30%" alt="Progress">
</p>

*Screenshots from the iOS Simulator with demo data.*

## Features
- Glass-style interface drawn with Metal shaders: an orb that fills with the day's calories, and a background that changes with the time of day
- Log a meal from a photo: Gemini names the foods and estimates weights, nutrition values come from food databases
- Food search across my own foods, the Israeli Ministry of Health table, USDA and Open Food Facts
- Barcode lookup
- Chat advisor powered by Gemini
- Retry and fallback handling when an AI model is busy or over quota

## Tech
SwiftUI, SwiftData (local storage only), Metal shaders, Gemini API, USDA and Open Food Facts APIs

## Code samples
- [AI retry and fallback](samples/AIFallback.swift)
- [API key in the Keychain](samples/KeychainStore.swift)
- [Weight trend](samples/WeightTrend.swift)

<div dir="rtl">

## בעברית
אפליקציית iPhone למעקב תזונה ומשקל בתקופת מסה, כולל רישום ארוחה מתמונה. זהו ריפו תצוגה; הקוד המלא פרטי.

</div>

© 2026 rotemamt. All rights reserved.
