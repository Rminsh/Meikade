<p align="center">
    <img src="Previews/app_icon.png" alt="Meikade logo" width="128" />
</p>
<h1 align="center">Meikade</h1>

[![iOS 18.0+](https://img.shields.io/badge/iOS-18.0+-27ae60.svg)](https://developer.apple.com/ios/)
[![macOS 15.0+](https://img.shields.io/badge/macOS-15.0+-2980b9.svg)](https://developer.apple.com/macos/)
[![visionOS 2.0+](https://img.shields.io/badge/visionOS-2.0+-8e44ad.svg)](https://developer.apple.com/visionos/)
[![watchOS 10.0+](https://img.shields.io/badge/watchOS-10.0+-e67e22.svg)](https://developer.apple.com/watchos/)
![License](https://img.shields.io/github/license/rminsh/meikade)

Meikade is a collection of Persian poetry. ([Original project](https://github.com/Aseman-Land/Meikade))
This project is based on the original Meikade but built in SwiftUI, making it fast, lightweight, and at home on iPhone, iPad, Mac, Apple Vision Pro and Apple Watch. The interface is in Farsi and right-to-left.

## ✨ Features

- **Explore** featured poems, poets and collections
- **Browse** poets, their books and their poems
- **Search** poems and individual verses
- **Read** with a choice of Persian typefaces, and explanations for the poems that have them
- **Hafez divination** (فال حافظ)
- **Random poems**, related poems and sharing
- **Widgets** with random verses of Hafez, for the Home Screen, the iPhone Lock Screen and the Mac desktop



## 🖼️ Previews
### 📱 iOS
<p align="center">
    <img alt="iOS Preview" src="Previews/ios_1.PNG" width="48%"/>
    <img alt="iOS Preview" src="Previews/ios_2.PNG" width="48%"/>
</p>
<p align="center">
    <img alt="iOS Preview" src="Previews/ios_5.PNG" width="48%"/>
    <img alt="iOS Preview" src="Previews/ios_6.PNG" width="48%"/>
</p>
<p align="center">
    <img alt="Widget Preview" src="Previews/ios_3.PNG" width="48%"/>
    <img alt="Widget Preview" src="Previews/ios_4.PNG" width="48%"/>
</p>

### 📱 iPadOS
<p align="center">
    <img alt="iPadOS Preview" src="Previews/ipad_1.png" width="48%"/>
    <img alt="iPadOS Preview" src="Previews/ipad_2.png" width="48%"/>
</p>

### 🖥️ macOS
<p align="center">
    <img alt="macOS Preview" src="Previews/mac_1.png"/>
    <img alt="macOS Preview" src="Previews/mac_2.png"/>
</p>

### 🥽 visionOS
<p align="center">
    <img alt="visionOS Preview" src="Previews/vision_1.png"/>
    <img alt="visionOS Preview" src="Previews/vision_2.png"/>
</p>

### ⌚ watchOS
<p align="center">
    <img alt="watchOS Preview" src="Previews/watch_1.png" width="30%"/>
    <img alt="watchOS Preview" src="Previews/watch_2.png" width="30%"/>
</p>

## ⚒️ Building the project

You need Xcode 27 or later.

1. Clone the project.
2. Open **`Config.xcconfig`** in any editor except **Xcode**, then set **`CONFIG_BUNDLE_ID`** to your own bundle identifier and **`CONFIG_DEV_TEAM`** to your Apple team ID. Please don't commit these values.
3. Open **`Meikade.xcodeproj`** in Xcode. To run the watch app or the tests, also choose your team for the **`Watch App`** and **`MeikadeTests`** targets in **`Signing & Capabilities`**.
4. Choose the **`Meikade`** scheme, then build and run. For the watch app on its own, use the **`Watch App`** scheme.

To run the tests on your Mac:

```sh
xcodebuild -project Meikade.xcodeproj -scheme Meikade -destination 'platform=macOS,arch=arm64' CODE_SIGNING_ALLOWED=NO test
```



## 🧩 Contribute 

Want to contribute? I would really appreciate a hand with the development to add more features in this app.
Feel free to Fork, edit, then pull!



## ✌🏻 Donation

<a href="https://www.buymeacoffee.com/shalchian" target="_blank">
    <img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="48" width="173">
</a>



## 📝 Copyright Notice

Copyright (C) 2026 Aseman
Licensed under the [GNU Version 3](https://www.gnu.org/licenses/gpl-3.0.en.html) license (see the LICENSE file).
