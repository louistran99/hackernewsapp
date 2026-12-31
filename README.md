# HNReader

A SwiftUI Hacker News reader for iOS 18+, built on the public [Hacker News API](https://github.com/HackerNews/API).

## Prerequisites

- Xcode 26.3 or later (Swift 6.2)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) 2.49+, e.g. `brew install xcodegen`

The `.xcodeproj` is generated from `project.yml` and is not committed. Regenerate it after pulling or after adding,
removing or moving files:

```sh
xcodegen generate
open HNReader.xcodeproj
```

## Build, test and lint

```sh
xcodebuild -scheme HNReader -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build test
swift format lint --strict -r HNReader          # lint (swift-format ships with Xcode)
swift format format --in-place -r HNReader      # auto-format
```

Builds use Swift 6 language mode with complete strict concurrency, and warnings are treated as errors.

## Layout

```
HNReader/
├── App/            App entry point and dependency wiring
├── Core/
│   ├── Networking/ HNClient (protocol + live URLSession implementation), Endpoint, HNError
│   ├── Models/     Item: Codable, every field but `id` optional
│   └── Data/       ItemRepository: actor that caches items in front of HNClient
├── Features/
│   ├── Feed/       Paginated story list (FeedViewModel state machine)
│   └── Comments/   Story header and comment thread
└── Tests/          Swift Testing suites and MockHNClient
```

## Status

This is a scaffold. The remaining work is marked with `TODO` in the source:

- `ItemRepository`: in-flight request dedupe, and concurrent batch fetching
- `FeedViewModel`: `loadNextPage()` and `refresh()`
- `CommentsViewModel`: recursive loading of the comment tree (only top-level comments load today)
- `CommentsView`: rich rendering of comment HTML (links, italics, code)
