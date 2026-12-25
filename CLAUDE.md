# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Code Comments: Don't

**Do not write comments.** No doc comments, no inline comments, no rationale blocks. The default is
zero comments on everything you write or touch. The Xcode file header at the top of each file stays.

The only exception is code that is genuinely unreadable without help: a non-obvious algorithm, or a
parameter whose meaning cannot be inferred. If a change feels like it needs a paragraph, put that
paragraph in the chat reply or the commit message, never in the source. When editing existing code,
strip the legacy prose comments on the lines you touch rather than extending them.

## Project Overview

Meikade is a SwiftUI client for the Persian poetry library at https://app.meikade.com, for iOS,
iPadOS, macOS, visionOS and watchOS, with a home-screen widget of random Hafez verses. The whole UI
is Farsi and right-to-left: `MeikadeApp` forces the `fa` locale and `.rightToLeft` layout.

## Build Commands

Build and test through Xcode's MCP server (`mcp__xcode__*`) when it is available; the Xcode plugin is
enabled in `.claude/settings.json`. Otherwise use `xcodebuild` with a derived data path outside the
repo:

- **Schemes**: `Meikade` (the app; it also builds the widget and the watch app), `Watch App`,
  `WidgetExtension`, `MeikadeTests`.
- **Tests** (Swift Testing, run on macOS, fast):
  `xcodebuild -project Meikade.xcodeproj -scheme Meikade -destination 'platform=macOS,arch=arm64' CODE_SIGNING_ALLOWED=NO test`
- **Every platform** compiles different `#if os(...)` branches, so build each one you touched:
  `-destination 'generic/platform=iOS Simulator'`, `'generic/platform=watchOS Simulator'`
  (scheme `Watch App`), `'generic/platform=visionOS Simulator'`, `'platform=macOS'`.
- **Drive the simulator with the AXe CLI**: `axe describe-ui`, `axe tap`, `axe swipe`, all with
  `--udid`. AXe cannot type Persian; tap the on-screen Persian keyboard keys instead. Rows whose
  label is shared by another element need a tap by coordinates from `describe-ui`.
- `Config.xcconfig` holds the bundle ID and team. Do not commit personal values to it.

## Architecture

- `Networking/` is the API layer and is compiled into the app, the widget and the watch app.
  - `Base/`: the `Endpoint` protocol and `HTTPClient.sendRequest`, a generic async decode.
  - `Endpoints/MeikadeEndpoint.swift`: every route, all on `/api/v4`.
  - `Models/V4.swift`: raw v4 payloads (`V4User`, `V4Book`, `V4Content`, `V4Verse`). Each maps
    itself into an app model; views never see a `V4*` type.
  - `Models/Poet.swift`, `Book.swift`, `Poem.swift`, `Verse.swift`: the app models.
    `Explore.swift`: the home feed (`ExploreSection`, `ExploreFeed`).
  - `Services/MeikadeService.swift`: the only place that talks to the network.
- `App/Navigation/`: `Panel` lists the top-level sections. `MainView` shows one `TabView` with
  `.sidebarAdaptable` on iOS and visionOS, and a `NavigationSplitView` on macOS and watchOS.
  `Router` turns app links into screens.
- Views own their state with `@State` and call `MeikadeService()` directly. There are no view models.

## The API

The old `/api/main/*` routes are legacy; use only `/api/v4`. In v4 a poet is a **user**
(`/user/{id}`, `/user/search` with `sort_by_name=true`, filtered to `type == "poet"`), a book is a
**book** (`/book/{id}` returns both sub-books and poems), and a poem is a **content**
(`/content/{id}`). `/content/{id}` carries only the first few verses: load the rest from
`/content/{id}/verses`, which pages 20 at a time unless given `limit`. `ai_analize.ganjoor_analysis`
on a content or a verse is its explanation. `next_content_id` and `previous_content_id` step through
a book. `/content/search` ranks poems by popularity and also matches titles;
`/content/search/verses` returns the matching lines, falls back to loosely related ones when nothing
matches, and is ordered by ID. A burst of requests gets HTTP 429 (`limit_reached`). Avatars are
relative paths; resolve them with `MeikadeMedia.url(for:)`. They are rate limited and sent without
cache headers, so load them with `RemoteImage`, never `AsyncImage`.

App links keep the original Meikade format: `page:/poet?id=P`, `page:/poet?id=P&catId=B` for a
book, `page:/poet?id=P&poemId=C` for a poem. Book `10001` is Hafez's divination and routes to
`HafezFaalView`, whose random ghazal IDs (2130 to 2624) are v4 content IDs.

A screen gets its title from the row that opened it (`initialTitle`, `initialName`), so the toolbar
is complete before the request returns. Pass them at every new call site.

## Right-to-left and Farsi

- Use `chevron.forward` and `chevron.backward`, never `left` or `right`: the next poem is on the left.
- A horizontal `ScrollView` in RTL can open at the wrong offset when its items change (placeholders
  to data). Rails use `.defaultScrollAnchor(.leading)` and `.id` on their item IDs.
- System-provided strings such as `ContentUnavailableView.search` stay in English. Use
  `NoSearchResultsView` and our own catalog strings.
- Navigation titles and tab labels get Vazirmatn from `UIKitAppearance`, which runs in the app
  delegate. Tab labels need `UITabBarAppearance`; iOS 27 ignores `UITabBarItem.appearance()`.
  Calling UIKit from `MeikadeApp.init` instead of the delegate resets the accent color to blue.
- On iOS 27 a `.searchable` field is not inside a `UISearchBar`, so it needs
  `.font(.customFont(style: .body))` right after `.searchable`. `ContentUnavailableView` ignores an
  outer `.font`: set it on the title and description texts.

## Layout: iPhone SE, iPad and iPhone Duo

- Read the proposed size and size classes, never `UIScreen.main.bounds` or a device check.
- A remote image drawn with `.fill` reports its own size and inflates whatever holds it.
  `ExploreRemoteImage` draws the image as a clipped overlay on `Color.clear`; keep it that way, and
  give cards in a horizontal rail an explicit width and height, since a rail cannot resolve an
  `aspectRatio` child.
- On iOS 27 the iPhone shows a vertical bar on a hardware side. `.bottomBar` toolbar items do not
  appear inside the `TabView`; put actions in the content or in the primary toolbar.
- The iPhone Duo simulator has two displays: screenshot with `--display=1` (outer) or `--display=3`
  (inner). `simctl` cannot fold it; RocketSim (`rocketsim duo pose closed|book|open`) can. Without
  it, check the outer display on the Duo and regular width on an iPad simulator, and say which poses
  were not checked.
- Check the iPhone SE (375 x 667 pt) before merging a screen change.

- Titles use `navigationTitle` and, on iOS 26+, `navigationSubtitle`. A custom `.principal` view
  disappears during the push and pops back in afterwards.
- `softScrollEdges()` at the app root covers every page. A sheet needs its own.
- In a compact width `PoemView` keeps a single toolbar button so the title stays centred: the system
  `ToolbarOverflowMenu` on iOS 27, a `Menu` before it. Add new poem actions to `menuActions`.
  `ShareLink` does nothing inside `ToolbarOverflowMenu` (seen on iOS 27.3), so it uses `ShareSheet`.
- Minimums are iOS 18, macOS 15, visionOS 2 and watchOS 10, so only the watch still needs a fallback
  for iOS 18 era APIs. Zoom transitions go through `zoomSource` and `zoomDestination`.

## Accessibility

- Every custom font goes through `Font.customFont(name:style:weight:)`, which scales with Dynamic
  Type through `relativeTo:`. Never use a bare `.custom(_, size:)`.
- `minimumScaleFactor` is not Larger Text support; reflow instead.
- Label every icon-only control and hide decorative images.

## User-facing strings

Every string a user can read goes through `App/Resources/Localizable.xcstrings` with a Farsi
translation. See the `ios-localization` skill for the edit rules.

## Apple developer documentation

developer.apple.com pages are rendered with JavaScript, so fetch them as Markdown instead. For
`/documentation` pages, add `.md` to the URL
(https://developer.apple.com/documentation/swiftui/view.md). For `/design` and `/tutorials` pages,
also insert `/tutorials/data` before the path
(https://developer.apple.com/tutorials/data/design/human-interface-guidelines/buttons.md).
