# Daynote

A native macOS journal for short mood check-ins across the day.

Daynote keeps Today, Review, History, and Settings in one window, with a menu bar extra for a quick check-in without leaving your work.

## Open and run

1. Install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if needed: `brew install xcodegen`
2. Generate the project: `xcodegen generate`
3. Open `Daynote.xcodeproj` and run the Daynote scheme, or:

```bash
xcodegen generate
xcodebuild -scheme Daynote -configuration Debug -destination 'platform=macOS' build
open ~/Library/Developer/Xcode/DerivedData/Daynote-*/Build/Products/Debug/Daynote.app
```

## Shortcuts

- `⌘N` new check-in
- `⌘,` Settings
- `⌘1` Today
- `⌘2` Review
- `⌘3` History
- `⌘K` search History
- `⌘↩` save the open check-in
- `1`–`5` pick a mood while the check-in sheet is open and the text field is not focused
