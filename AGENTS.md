# Working on this app

This is an empty SwiftUI starting point, not a prescribed app design. Build features around the app's users and their tasks. Keep each change coherent and leave the app runnable.

## Project facts

- `project.yml` defines the Xcode project. It targets iOS 27, uses Swift 6 with main-actor isolation by default, and treats Swift compiler warnings as errors. Run `xcodegen generate` after changing the spec or adding, moving, or removing source files. Never edit or commit the generated `.xcodeproj`.
- Keep the assigned bundle identifier and signing team when renaming the app. Add Swift packages in `project.yml`; a package added only in Xcode disappears when the project is regenerated.
- `.swiftlint.yml` is shared course configuration. Fix findings in app code rather than changing the rules. Do not add disable directives. If a finding looks incorrect, ask your tutor to check the course policy. `docs/development.md` has setup and troubleshooting steps.

## Build the app

- Work from a useful user action through the UI, state, and data it needs. Do not add screens, layers, models, or dependencies solely because an example has them.
- Keep SwiftUI views focused on presentation and user actions. Put substantial rules, decoding, and I/O in types with clear responsibilities. Extract a child view when it has a meaningful input and behavior, not merely to shorten a file.
- Give mutable data one owner. Use `@State` for view-local values or a view-owned `@Observable` model, and pass data and actions deliberately to child views. Derive values instead of storing copies that can drift apart. Use `.task` for view-scoped async work and handle cancellation.
- Use typed data and explicit error paths. For network work, use async `URLSession`, check HTTP status, decode the response, and give users useful loading, empty, failure, and retry states. Keep secrets out of source and logs.
- Persist information users expect to find after relaunch. Choose storage for the data: `@AppStorage` can suit small preferences, while structured user data needs an appropriate persistent model. Avoid persistence that serves no user need.
- Prefer current iOS 27 APIs and system controls. Use `NavigationStack` or `NavigationSplitView` for navigation and `foregroundStyle` for foreground styling. Consult Apple's documentation when replacing an API; similar-looking calls can have different behavior.
- Check the changed flow in a simulated or physical device. Include realistic previews where they help. Check larger text, VoiceOver labels for controls and images, and light and dark appearance for affected screens.

## Before finishing a change

Run `swiftlint lint --fix --config .swiftlint.yml` if automatic fixes would help, inspect the diff, then run `swiftlint lint --strict --config .swiftlint.yml`. Build and exercise the affected behavior in Xcode. Fix compiler diagnostics in the code rather than weakening the project settings. Update the README when setup, behavior, or design decisions change, and describe what you tested and any limits of that check.
