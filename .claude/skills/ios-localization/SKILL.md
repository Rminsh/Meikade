---
name: ios-localization
description: Inspect and update Meikade's xcstrings catalog, add Farsi translations for new UI strings, and fill missing translations while preserving xcstrings structure, placeholders, and the app's literary voice.
---

# Meikade xcstrings Localizer

Use this skill for localization work in Meikade: adding strings for new UI, checking coverage, or
fixing translations.

## Scope

- App catalog: `App/Resources/Localizable.xcstrings`. Source language `en`, shipping language `fa`.
- The app always runs in Farsi (`MeikadeApp` sets the `fa` locale), so a key without a `fa` value
  shows English to every user.

## Intent

- If the user asks to inspect, scan, review, or diagnose coverage, stay read-only.
- If the user asks to localize, fill, update, or fix, edit the catalog.
- When adding a feature, add a `fa` entry for every new `Text`, `Label`, `Button`, navigation title,
  search prompt and `ContentUnavailableView` string in the same change.

## Finding strings that need entries

String literals passed to `Text`, `Label`, `Button`, `.navigationTitle`, `.help`, `Toggle`,
`ContentUnavailableView` and `searchable(prompt:)` are `LocalizedStringKey`s. Interpolations become
`%@` (strings) or `%lld` (integers) in the key: `Text("No results for “\(text)”")` is the key
`No results for “%@”`. Strings that come from the API (poet names, poem text) are already Farsi and
use `Text(verbatim:)` or a `String` value, so they need no entry.

## Editing

1. Load the catalog as JSON, add or update entries, and write it back with
   `json.dumps(d, ensure_ascii=False, indent=2, separators=(',', ' : '))` to keep Xcode's formatting.
2. New entries use the existing shape:
   `{"localizations": {"fa": {"stringUnit": {"state": "translated", "value": "…"}}}}`.
3. Validate that the file still parses, then build: the catalog is compiled with the app.

## Preservation Rules

- Keep placeholders and format specifiers exactly as-is (`%@`, `%lld`, `%1$@`, `%%`, `\n`).
- Do not overwrite an existing non-empty translation unless asked.
- Remove keys only when the code no longer uses them.

## Voice

Meikade is a library of classical and modern Persian poetry. Translations should read as natural,
literate Farsi, not as translated English:

- Prefer the terms Persian readers use: شعر, غزل, بیت, دفتر (for a book of poems), شاعر, شرح
  (explanation), فال حافظ, تعبیر (a divination reading).
- Keep labels short enough for a tab bar or a toolbar button.
- Use the zero-width non-joiner where Farsi needs it (`بیت‌ها`, `می‌کده`), and Persian quotation
  marks « » inside Farsi text.
- Avoid robotic or overly formal phrasing.

## Review Pass

- Read each changed string as a native Farsi speaker.
- Check placeholders and punctuation survived.
- Check that short labels still fit in their controls on an iPhone SE.
