# SwKeyboard

Keyboard handling patterns for SwiftUI: reliable tap-outside-to-dismiss, a growing
multiline text editor with correct caret tracking, and app-wide scroll-to-dismiss
defaults.

## Components

<!-- SCREENSHOTS:START -->
| Component | Preview |
| --- | --- |
| `GrowingTextEditor` | ![GrowingTextEditor](Docs/img/growing-text-editor.png) |
| `LinkField` | ![LinkField](Docs/img/link-field.png) |
| `NumericTextField` | ![NumericTextField](Docs/img/numeric-text-field.png) |
<!-- SCREENSHOTS:END -->

## Requirements

- iOS 17+ / macOS 14+
- Swift 5.9+

## Installation

```swift
.package(url: "https://github.com/sphericalwave/SwKeyboard.git", branch: "main")
```

## Overview

- `KeyboardDismissal` — app-wide tap-outside-to-dismiss. Install once: `.onAppear { KeyboardDismissal.installTapOutsideDismissal() }`. Unlike a naive tap recognizer, this ignores touches on text inputs, the edit menu/callout bar, and the keyboard itself, avoiding flicker and broken paste
- `GrowingTextEditor` — **the house multi-line editor** (notes, setup, reflections): grows with its text with no cap (or `maxLines:`), rounded `.secondary` border by default (`border: nil` for bare), Return adds a line on Mac too. Built on `TextField(axis: .vertical)`, so the containing Form/ScrollView scrolls to follow the caret natively (replaces the `TextEditor(...).scrollDisabled(true)` + hidden mirror-`Text` hack, which broke caret tracking after a long paste)
- `.multilineField(text, minLines:maxLines:border:)` — the same behaviour as modifiers on your own `TextField(axis: .vertical)`, for fields that need `.focused`, `.onSubmit` or a draft buffer. Parts: `.growsWithText`, `.returnAddsLine`, `.multilineFieldBorder`. Don't use `TextEditor` or a single-line `TextField` for text that can run long
- `LinkField` — web-link entry that shows the whole URL: wraps instead of scrolling sideways (up to `maxLines:`), placeholder instead of a label in Mac Forms, URL keyboard on iPhone, and an Open button once the text parses as a link. `LinkField(text: $url, prompt: "URL (optional)")`
- `NumericTextField` — decimal-pad field bound to `Double?`. Empty shows a placeholder (last committed value). Typed text is the source of truth, so unlike `TextField(value:format:)` the caret stays after the digit instead of jumping to its left
- `StandardKeyboardBehavior` — app-root `View` extension for scroll-to-dismiss defaults (a container setting that cascades to every descendant ScrollView/List/Form, unlike the per-field `plainKeyboard()` opt-in)
- `PlainKeyboard`, `DoneKeyboardToolbar` — per-field keyboard opt-ins

## Dependencies

None.
