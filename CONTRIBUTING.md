# Contributing to MacDevIsland

Thanks for considering a contribution to MacDevIsland. This project is a small macOS developer toolbar, so focused pull requests and clear bug reports are especially helpful.

## Ways to Help

- Report bugs with reproduction steps and macOS version details.
- Suggest workflow improvements for local development, builds, services, file drops, or timers.
- Improve documentation, setup steps, and screenshots.
- Fix SwiftUI/AppKit issues or polish the macOS experience.

## Local Setup

Requirements:

- macOS 13 or newer
- Xcode command line tools
- Swift 5.9 or newer

Run the app:

```bash
swift run mdi
```

Build without launching:

```bash
swift build
```

## Development Notes

- Keep changes scoped and easy to review.
- Follow the existing Swift and SwiftUI style in `Sources/MacDevIsland`.
- Avoid adding dependencies unless they clearly simplify the app.
- Keep UI copy short and macOS-native.
- Update `README.md` when user-facing behavior changes.

## Pull Request Checklist

Before opening a pull request:

- Run `swift build`.
- Test the changed behavior locally when possible.
- Include screenshots or a short screen recording for UI changes.
- Link related issues.
- Explain the user-facing change and any tradeoffs.

## Commit Style

Use short, imperative commit messages when possible:

```text
Add service status refresh action
Fix timer reset state
Document custom service ports
```

## License

By contributing, you agree that your contributions will be licensed under the Apache License 2.0.
